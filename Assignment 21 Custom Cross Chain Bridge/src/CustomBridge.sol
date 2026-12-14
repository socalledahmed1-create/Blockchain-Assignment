// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @notice Test token jo bridge mint/burn kar sakta hai (har chain par apni copy).
contract BridgeToken {
    string public name = "Ahmed Bridge Token";
    string public symbol = "ABT";
    uint8 public decimals = 18;
    uint256 public totalSupply;
    address public owner;
    address public bridge;

    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    event Transfer(address indexed from, address indexed to, uint256 amount);
    event Approval(address indexed owner_, address indexed spender, uint256 amount);
    event BridgeSet(address indexed bridge);

    error NotOwner();
    error NotBridge();
    error InsufficientBalance();
    error InsufficientAllowance();

    constructor() {
        owner = msg.sender;
    }

    function setBridge(address bridge_) external {
        if (msg.sender != owner) revert NotOwner();
        require(bridge_ != address(0), "bridge zero address");
        bridge = bridge_;
        emit BridgeSet(bridge_);
    }

    function faucet(uint256 amount) external {
        totalSupply += amount;
        balanceOf[msg.sender] += amount;
        emit Transfer(address(0), msg.sender, amount);
    }

    function mint(address to, uint256 amount) external {
        if (msg.sender != bridge) revert NotBridge();
        totalSupply += amount;
        balanceOf[to] += amount;
        emit Transfer(address(0), to, amount);
    }

    function burn(address from, uint256 amount) external {
        if (msg.sender != bridge) revert NotBridge();
        if (balanceOf[from] < amount) revert InsufficientBalance();
        totalSupply -= amount;
        balanceOf[from] -= amount;
        emit Transfer(from, address(0), amount);
    }

    function transfer(address to, uint256 amount) external returns (bool) {
        if (balanceOf[msg.sender] < amount) revert InsufficientBalance();
        balanceOf[msg.sender] -= amount;
        balanceOf[to] += amount;
        emit Transfer(msg.sender, to, amount);
        return true;
    }

    function approve(address spender, uint256 amount) external returns (bool) {
        allowance[msg.sender][spender] = amount;
        emit Approval(msg.sender, spender, amount);
        return true;
    }

    function transferFrom(address from, address to, uint256 amount) external returns (bool) {
        if (allowance[from][msg.sender] < amount) revert InsufficientAllowance();
        if (balanceOf[from] < amount) revert InsufficientBalance();
        allowance[from][msg.sender] -= amount;
        balanceOf[from] -= amount;
        balanceOf[to] += amount;
        emit Transfer(from, to, amount);
        return true;
    }
}

/// @title SourceBridge (Assignment 21) - Ahmed Raza
/// @notice Source chain side: tokens burn karo aur ek unique transfer ID ke
///         saath event nikalo. Backend relayer ye event parh kar destination
///         chain par mint karwata hai. Chainlink yahan bilkul istemal nahi hota.
contract SourceBridge {
    BridgeToken public token;
    uint256 public nonce;
    mapping(bytes32 => bool) public transferInitiated;

    event BridgeTransferInitiated(
        bytes32 indexed transferId,
        address indexed sender,
        address recipient,
        uint256 amount,
        uint256 destinationChainId
    );

    error ZeroAmount();

    constructor(address token_) {
        token = BridgeToken(token_);
    }

    function burnForBridge(uint256 amount, uint256 destinationChainId, address recipient)
        external
        returns (bytes32 transferId)
    {
        if (amount == 0) revert ZeroAmount();
        nonce += 1;
        transferId = keccak256(abi.encode(block.chainid, address(this), nonce, msg.sender, recipient, amount));
        transferInitiated[transferId] = true;
        emit BridgeTransferInitiated(transferId, msg.sender, recipient, amount, destinationChainId);
        require(token.transferFrom(msg.sender, address(this), amount), "transfer failed");
        token.burn(address(this), amount);
    }
}

/// @notice Destination chain side: sirf authorized relayer mint kar sakta
///         hai, aur har transfer ID sirf ek dafa process hota hai
///         (replay par revert), taake ek burn se do mint na ho jayein.
contract DestinationBridge {
    BridgeToken public token;
    address public owner;
    address public relayer;
    mapping(bytes32 => bool) public processedTransfers;

    event RelayerSet(address indexed relayer);
    event BridgeTransferCompleted(bytes32 indexed transferId, address indexed recipient, uint256 amount);

    error NotOwner();
    error NotRelayer();
    error AlreadyProcessed();
    error ZeroAmount();

    constructor(address token_, address relayer_) {
        require(relayer_ != address(0), "relayer zero address");
        token = BridgeToken(token_);
        owner = msg.sender;
        relayer = relayer_;
    }

    function setRelayer(address relayer_) external {
        if (msg.sender != owner) revert NotOwner();
        require(relayer_ != address(0), "relayer zero address");
        relayer = relayer_;
        emit RelayerSet(relayer_);
    }

    /// @notice Relayer source chain par confirmed burn dekh kar ye call karta
    ///         hai: wahi transfer ID, wahi recipient, wahi amount.
    function mintFromBridge(bytes32 transferId, address recipient, uint256 amount) external {
        if (msg.sender != relayer) revert NotRelayer();
        if (amount == 0) revert ZeroAmount();
        if (processedTransfers[transferId]) revert AlreadyProcessed();
        processedTransfers[transferId] = true;
        emit BridgeTransferCompleted(transferId, recipient, amount);
        token.mint(recipient, amount);
    }
}
