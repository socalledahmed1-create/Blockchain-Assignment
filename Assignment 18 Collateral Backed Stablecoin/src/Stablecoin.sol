// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @notice Chhota ERC-20 base, dono tokens ke liye.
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

/// @notice Mock collateral (WETH jaisa). Faucet se test tokens milte hain.
contract MockCollateral is SimpleERC20 {
    constructor() SimpleERC20("Mock Wrapped Ether", "mWETH") {}

    function faucet(uint256 amount) external {
        _mint(msg.sender, amount);
    }
}

/// @notice Mock price feed: asal Chainlink feed ki jagah, price set kar sakte
///         ho taake price girne ka asar test ho. Price 8 decimals mein hai
///         (masalan $2000 = 2000e8), bilkul Chainlink ki tarah.
contract MockPriceFeed {
    address public owner;
    int256 public price;
    uint8 public decimals = 8;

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

/// @notice Dollar-targeting stablecoin. Sirf engine mint/burn kar sakta hai.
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

    function burn(address from, uint256 amount) external {
        if (msg.sender != engine) revert NotEngine();
        _burn(from, amount);
    }
}

/// @title StablecoinEngine (Assignment 18) - Ahmed Raza
/// @notice Patrick Collins style collateral-backed stablecoin, simplified:
///         collateral deposit karo, price feed se uski dollar value nikalo,
///         uske against aUSD mint karo. Health factor 1 se neeche gaya to
///         koi bhi liquidate kar sakta hai.
///         Rule: debt, collateral value ke 50% se zyada nahi ho sakta
///         (matlab 200% over-collateralized rehna lazmi hai).
contract StablecoinEngine {
    MockCollateral public collateral;
    MockPriceFeed public priceFeed;
    AhmedUSD public stablecoin;

    uint256 public constant LIQUIDATION_THRESHOLD = 50; // 50%
    uint256 public constant LIQUIDATION_BONUS = 10; // liquidator ko 10% bonus
    uint256 public constant MIN_HEALTH_FACTOR = 1e18;

    mapping(address => uint256) public collateralDeposited;
    mapping(address => uint256) public debtMinted;

    event CollateralDeposited(address indexed user, uint256 amount);
    event StablecoinMinted(address indexed user, uint256 amount);
    event CollateralRedeemed(address indexed user, uint256 amount);
    event Liquidated(address indexed user, address indexed liquidator, uint256 debtCovered, uint256 collateralSeized);

    error ZeroAmount();
    error BreaksHealthFactor(uint256 healthFactor);
    error HealthFactorOk();
    error InsufficientCollateral();

    constructor(address collateral_, address priceFeed_, address stablecoin_) {
        collateral = MockCollateral(collateral_);
        priceFeed = MockPriceFeed(priceFeed_);
        stablecoin = AhmedUSD(stablecoin_);
    }

    function depositCollateral(uint256 amount) external {
        if (amount == 0) revert ZeroAmount();
        collateralDeposited[msg.sender] += amount;
        emit CollateralDeposited(msg.sender, amount);
        require(collateral.transferFrom(msg.sender, address(this), amount), "transfer failed");
    }

    function mintStablecoin(uint256 amount) external {
        if (amount == 0) revert ZeroAmount();
        debtMinted[msg.sender] += amount;
        uint256 hf = healthFactor(msg.sender);
        if (hf < MIN_HEALTH_FACTOR) revert BreaksHealthFactor(hf);
        emit StablecoinMinted(msg.sender, amount);
        stablecoin.mint(msg.sender, amount);
    }

    function redeemCollateral(uint256 amount) external {
        if (amount == 0) revert ZeroAmount();
        if (collateralDeposited[msg.sender] < amount) revert InsufficientCollateral();
        collateralDeposited[msg.sender] -= amount;
        uint256 hf = healthFactor(msg.sender);
        if (hf < MIN_HEALTH_FACTOR) revert BreaksHealthFactor(hf);
        emit CollateralRedeemed(msg.sender, amount);
        require(collateral.transfer(msg.sender, amount), "transfer failed");
    }

    /// @notice Jab health factor 1 se neeche ho, liquidator user ka debt
    ///         aUSD mein ada karta hai aur badle mein collateral + 10% bonus
    ///         le jata hai. Isi lalach se system mehfooz rehta hai.
    function liquidate(address user, uint256 debtToCover) external {
        if (debtToCover == 0) revert ZeroAmount();
        if (healthFactor(user) >= MIN_HEALTH_FACTOR) revert HealthFactorOk();
        // Debt ke barabar collateral + bonus
        uint256 collateralForDebt = usdToCollateral(debtToCover);
        uint256 bonus = (collateralForDebt * LIQUIDATION_BONUS) / 100;
        uint256 totalSeized = collateralForDebt + bonus;
        if (collateralDeposited[user] < totalSeized) revert InsufficientCollateral();

        collateralDeposited[user] -= totalSeized;
        debtMinted[user] -= debtToCover;
        emit Liquidated(user, msg.sender, debtToCover, totalSeized);
        stablecoin.burn(msg.sender, debtToCover);
        require(collateral.transfer(msg.sender, totalSeized), "transfer failed");
    }

    /// @notice Collateral ki dollar value (18 decimals).
    function collateralValueUsd(address user) public view returns (uint256) {
        int256 answer = priceFeed.latestAnswer(); // 8 decimals
        require(answer > 0, "invalid price");
        // forge-lint: disable-next-line(unsafe-typecast)
        uint256 price = uint256(answer);
        return (collateralDeposited[user] * price) / 1e8;
    }

    function usdToCollateral(uint256 usdAmount) public view returns (uint256) {
        int256 answer = priceFeed.latestAnswer();
        require(answer > 0, "invalid price");
        // forge-lint: disable-next-line(unsafe-typecast)
        uint256 price = uint256(answer);
        return (usdAmount * 1e8) / price;
    }

    /// @notice Health factor: 1e18 = bilkul kinare par, zyada = mehfooz,
    ///         kam = liquidation ke qareeb. Debt na ho to sab se zyada value.
    function healthFactor(address user) public view returns (uint256) {
        uint256 debt = debtMinted[user];
        if (debt == 0) return type(uint256).max;
        uint256 adjusted = (collateralValueUsd(user) * LIQUIDATION_THRESHOLD) / 100;
        // 18-decimal values mein precision ka nuqsan na ke barabar hai.
        // forge-lint: disable-next-line(divide-before-multiply)
        return (adjusted * 1e18) / debt;
    }

    function getAccountInfo(address user)
        external
        view
        returns (uint256 collateralAmount, uint256 debt, uint256 collateralUsd, uint256 hf)
    {
        return (collateralDeposited[user], debtMinted[user], collateralValueUsd(user), healthFactor(user));
    }
}
