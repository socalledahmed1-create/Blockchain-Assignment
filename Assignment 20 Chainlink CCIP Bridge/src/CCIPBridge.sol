// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @notice Test token jo bridge mint/burn kar sakta hai (har chain par
///         iski apni copy hoti hai, asal CCIP mein bhi aisa hi hota hai).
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

    /// @notice Test tokens lene ke liye faucet (sirf demo).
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

/// @notice Destination bridge ko message milne par ye function call hota hai,
///         bilkul asal CCIP ke ccipReceive ki tarah.
interface ICCIPReceiver {
    function ccipReceive(bytes32 messageId, address recipient, uint256 amount) external;
}

/// @title MockCCIPRouter (Assignment 20) - Ahmed Raza
/// @notice Asal Chainlink CCIP router ki nakal, local test ke liye: message
///         leta hai, message ID deta hai, aur deliver() par destination
///         bridge ko message pahuncha deta hai. Asal network par ye kaam
///         Chainlink ke nodes karte hain, dono chains par alag router hota hai.
contract MockCCIPRouter {
    struct Message {
        uint64 destinationChainSelector;
        address receiver;
        address recipient;
        uint256 amount;
        bool delivered;
    }

    uint256 public nonce;
    mapping(bytes32 => Message) public messages;

    event MessageSent(bytes32 indexed messageId, uint64 destinationChainSelector, address recipient, uint256 amount);
    event MessageDelivered(bytes32 indexed messageId);

    error UnknownMessage();
    error AlreadyDelivered();

    function sendMessage(uint64 destinationChainSelector, address receiver, address recipient, uint256 amount)
        external
        returns (bytes32 messageId)
    {
        nonce += 1;
        messageId = keccak256(abi.encode(block.chainid, msg.sender, nonce, recipient, amount));
        messages[messageId] = Message(destinationChainSelector, receiver, recipient, amount, false);
        emit MessageSent(messageId, destinationChainSelector, recipient, amount);
    }

    /// @notice Asal CCIP mein ye delivery Chainlink network khud karta hai;
    ///         local demo mein hum khud call kar ke dikhate hain.
    function deliver(bytes32 messageId) external {
        Message storage message = messages[messageId];
        if (message.receiver == address(0)) revert UnknownMessage();
        if (message.delivered) revert AlreadyDelivered();
        message.delivered = true;
        emit MessageDelivered(messageId);
        ICCIPReceiver(message.receiver).ccipReceive(messageId, message.recipient, message.amount);
    }
}

/// @notice Source chain side: tokens burn kar ke CCIP message bhejta hai.
contract SourceBridge {
    BridgeToken public token;
    MockCCIPRouter public router;

    event TokensSent(bytes32 indexed messageId, address indexed sender, address recipient, uint256 amount);

    error ZeroAmount();

    constructor(address token_, address router_) {
        token = BridgeToken(token_);
        router = MockCCIPRouter(router_);
    }

    function sendTokens(uint64 destinationChainSelector, address destinationBridge, address recipient, uint256 amount)
        external
        returns (bytes32 messageId)
    {
        if (amount == 0) revert ZeroAmount();
        // Pehle tokens bridge ke paas lao, phir burn karo.
        require(token.transferFrom(msg.sender, address(this), amount), "transfer failed");
        token.burn(address(this), amount);
        messageId = router.sendMessage(destinationChainSelector, destinationBridge, recipient, amount);
        // Message ID router se milta hai, is liye event is ke baad hi nikal sakta hai.
        // forge-lint: disable-next-line(reentrancy-events)
        emit TokensSent(messageId, msg.sender, recipient, amount);
    }
}

/// @notice Destination chain side: sirf router ka message qabool kar ke
///         recipient ko utne hi tokens mint kar deta hai.
contract DestinationBridge is ICCIPReceiver {
    BridgeToken public token;
    address public router;
    mapping(bytes32 => bool) public processedMessages;

    event TokensReceived(bytes32 indexed messageId, address indexed recipient, uint256 amount);

    error NotRouter();
    error AlreadyProcessed();

    constructor(address token_, address router_) {
        require(router_ != address(0), "router zero address");
        token = BridgeToken(token_);
        router = router_;
    }

    function ccipReceive(bytes32 messageId, address recipient, uint256 amount) external override {
        if (msg.sender != router) revert NotRouter();
        if (processedMessages[messageId]) revert AlreadyProcessed();
        processedMessages[messageId] = true;
        emit TokensReceived(messageId, recipient, amount);
        token.mint(recipient, amount);
    }
}
