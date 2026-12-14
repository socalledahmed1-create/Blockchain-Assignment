// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @notice Chhota ERC-20 base.
abstract contract SimpleERC20 {
    string public name;
    string public symbol;
    uint8 public decimals = 18;
    uint256 public totalSupply;
    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    event Transfer(address indexed from, address indexed to, uint256 amount);
    event Approval(address indexed owner, address indexed spender, uint256 amount);

    error InsufficientBalance();
    error InsufficientAllowance();

    constructor(string memory name_, string memory symbol_) {
        name = name_;
        symbol = symbol_;
    }

    function transfer(address to, uint256 amount) external returns (bool) {
        _move(msg.sender, to, amount);
        return true;
    }

    function approve(address spender, uint256 amount) external returns (bool) {
        allowance[msg.sender][spender] = amount;
        emit Approval(msg.sender, spender, amount);
        return true;
    }

    function transferFrom(address from, address to, uint256 amount) external returns (bool) {
        if (allowance[from][msg.sender] < amount) revert InsufficientAllowance();
        allowance[from][msg.sender] -= amount;
        _move(from, to, amount);
        return true;
    }

    function _move(address from, address to, uint256 amount) internal {
        if (balanceOf[from] < amount) revert InsufficientBalance();
        balanceOf[from] -= amount;
        balanceOf[to] += amount;
        emit Transfer(from, to, amount);
    }

    function _mint(address to, uint256 amount) internal {
        totalSupply += amount;
        balanceOf[to] += amount;
        emit Transfer(address(0), to, amount);
    }

    function _burn(address from, uint256 amount) internal {
        if (balanceOf[from] < amount) revert InsufficientBalance();
        totalSupply -= amount;
        balanceOf[from] -= amount;
        emit Transfer(from, address(0), amount);
    }
}

/// @notice Mock collateral, faucet ke saath.
contract MockCollateral is SimpleERC20 {
    constructor() SimpleERC20("Mock Wrapped Ether", "mWETH") {}

    function faucet(uint256 amount) external {
        _mint(msg.sender, amount);
    }
}

/// @notice Mock price feed, 8 decimals (Chainlink style).
contract MockPriceFeed {
    address public owner;
    int256 public price;

    event PriceUpdated(int256 newPrice);

    error NotOwner();
    error InvalidPrice();

    constructor(int256 initialPrice) {
        owner = msg.sender;
        price = initialPrice;
    }

    function setPrice(int256 newPrice) external {
        if (msg.sender != owner) revert NotOwner();
        if (newPrice <= 0) revert InvalidPrice();
        price = newPrice;
        emit PriceUpdated(newPrice);
    }

    function latestAnswer() external view returns (int256) {
        return price;
    }
}

/// @notice Stablecoin token. Sirf engine (proxy address) mint kar sakta hai,
///         is liye upgrade ke baad bhi minter wahi rehta hai.
contract AhmedUSD is SimpleERC20 {
    address public engine;

    event EngineSet(address indexed engine);

    error NotEngine();

    constructor() SimpleERC20("Ahmed USD", "aUSD") {}

    function setEngine(address engine_) external {
        require(engine_ != address(0), "engine zero address");
        require(engine == address(0), "engine already set");
        engine = engine_;
        emit EngineSet(engine_);
    }

    function mint(address to, uint256 amount) external {
        if (msg.sender != engine) revert NotEngine();
        _mint(to, amount);
    }
}

/// @title StablecoinEngineV1 (Assignment 19) - Ahmed Raza
/// @notice UUPS upgradeable stablecoin engine. V1 mein minting bilkul free
///         hai. Proxy ke peeche chalta hai, is liye constructor ki jagah
///         initialize() hai aur upgrade function implementation ke andar hai.
contract StablecoinEngineV1 {
    bytes32 internal constant IMPLEMENTATION_SLOT =
        0x360894a13ba1a3210667c828492db98dca3e2076cc3735a920a3ca505d382bbc;

    // Storage layout: V2 mein bhi bilkul yahi order rahega.
    address public owner;
    bool public initialized;
    MockCollateral public collateral;
    MockPriceFeed public priceFeed;
    AhmedUSD public stablecoin;
    address public treasury;
    mapping(address => uint256) public collateralDeposited;
    mapping(address => uint256) public debtMinted;

    uint256 public constant LIQUIDATION_THRESHOLD = 50;
    uint256 public constant MIN_HEALTH_FACTOR = 1e18;

    event Initialized(address indexed owner, address indexed treasury);
    event CollateralDeposited(address indexed user, uint256 amount);
    event StablecoinMinted(address indexed user, uint256 amount, uint256 fee);
    event Upgraded(address indexed newImplementation);

    error AlreadyInitialized();
    error NotOwner();
    error NotProxy();
    error InvalidImplementation();
    error ZeroAmount();
    error AmountTooSmallForFee();
    error BreaksHealthFactor(uint256 healthFactor);

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    function initialize(
        address owner_,
        address collateral_,
        address priceFeed_,
        address stablecoin_,
        address treasury_
    ) external {
        if (initialized) revert AlreadyInitialized();
        require(owner_ != address(0) && treasury_ != address(0), "zero address");
        require(collateral_ != address(0) && priceFeed_ != address(0), "zero address");
        require(stablecoin_ != address(0), "zero address");
        initialized = true;
        owner = owner_;
        collateral = MockCollateral(collateral_);
        priceFeed = MockPriceFeed(priceFeed_);
        stablecoin = AhmedUSD(stablecoin_);
        treasury = treasury_;
        emit Initialized(owner_, treasury_);
    }

    /// @notice Minting fee: V1 mein zero. V2 isay override kar ke $1 karega.
    function mintingFee() public pure virtual returns (uint256) {
        return 0;
    }

    function version() public pure virtual returns (uint256) {
        return 1;
    }

    function depositCollateral(uint256 amount) external {
        if (amount == 0) revert ZeroAmount();
        collateralDeposited[msg.sender] += amount;
        emit CollateralDeposited(msg.sender, amount);
        require(collateral.transferFrom(msg.sender, address(this), amount), "transfer failed");
    }

    /// @notice Mint karo: debt poori amount ka banta hai, fee (agar ho)
    ///         treasury ko jati hai aur baqi user ko milta hai.
    function mintStablecoin(uint256 amount) external {
        if (amount == 0) revert ZeroAmount();
        uint256 fee = mintingFee();
        if (amount <= fee) revert AmountTooSmallForFee();
        debtMinted[msg.sender] += amount;
        uint256 hf = healthFactor(msg.sender);
        if (hf < MIN_HEALTH_FACTOR) revert BreaksHealthFactor(hf);
        emit StablecoinMinted(msg.sender, amount, fee);
        stablecoin.mint(msg.sender, amount - fee);
        if (fee > 0) {
            stablecoin.mint(treasury, fee);
        }
    }

    function collateralValueUsd(address user) public view returns (uint256) {
        int256 answer = priceFeed.latestAnswer();
        require(answer > 0, "invalid price");
        // forge-lint: disable-next-line(unsafe-typecast)
        uint256 price = uint256(answer);
        return (collateralDeposited[user] * price) / 1e8;
    }

    function healthFactor(address user) public view returns (uint256) {
        uint256 debt = debtMinted[user];
        if (debt == 0) return type(uint256).max;
        uint256 adjusted = (collateralValueUsd(user) * LIQUIDATION_THRESHOLD) / 100;
        // 18-decimal values mein precision ka nuqsan na ke barabar hai.
        // forge-lint: disable-next-line(divide-before-multiply)
        return (adjusted * 1e18) / debt;
    }

    function proxiableUUID() external pure returns (bytes32) {
        return IMPLEMENTATION_SLOT;
    }

    function upgradeTo(address newImplementation) external onlyOwner {
        address current;
        assembly {
            current := sload(IMPLEMENTATION_SLOT)
        }
        if (current == address(0)) revert NotProxy();
        if (newImplementation == address(0)) revert InvalidImplementation();
        if (StablecoinEngineV1(newImplementation).proxiableUUID() != IMPLEMENTATION_SLOT) {
            revert InvalidImplementation();
        }
        assembly {
            sstore(IMPLEMENTATION_SLOT, newImplementation)
        }
        emit Upgraded(newImplementation);
    }
}

/// @title StablecoinEngineV2 (Assignment 19) - Ahmed Raza
/// @notice V2 sirf ek cheez badalta hai: har successful mint par flat $1
///         (1 aUSD) fee treasury ko jati hai. Storage layout V1 wali hi hai,
///         is liye collateral aur debt upgrade par mehfooz rehte hain.
contract StablecoinEngineV2 is StablecoinEngineV1 {
    function mintingFee() public pure override returns (uint256) {
        return 1 ether; // flat $1 = 1 aUSD (18 decimals)
    }

    function version() public pure override returns (uint256) {
        return 2;
    }
}
