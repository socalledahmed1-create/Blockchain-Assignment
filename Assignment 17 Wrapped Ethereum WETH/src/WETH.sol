// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title WETH - Wrapped Ethereum (Assignment 17) - Ahmed Raza
/// @notice ETH ko ERC-20 token mein lapetna (wrap karna): jitna ETH deposit,
///         utna hi WETH mint. Unwrap par WETH burn aur utna hi ETH wapas.
///         Is se ETH bhi un contracts mein istemal ho sakta hai jo sirf
///         ERC-20 tokens samajhte hain.
contract WETH {
    string public name = "Wrapped Ether";
    string public symbol = "WETH";
    uint8 public decimals = 18;
    uint256 public totalSupply;

    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    event Deposit(address indexed user, uint256 amount);
    event Withdrawal(address indexed user, uint256 amount);
    event Transfer(address indexed from, address indexed to, uint256 amount);
    event Approval(address indexed owner, address indexed spender, uint256 amount);

    error ZeroAmount();
    error InsufficientBalance();
    error InsufficientAllowance();
    error EthTransferFailed();

    /// @notice ETH bhejo, barabar WETH lo. 1 ETH = 1 WETH, hamesha.
    function deposit() public payable {
        if (msg.value == 0) revert ZeroAmount();
        balanceOf[msg.sender] += msg.value;
        totalSupply += msg.value;
        emit Deposit(msg.sender, msg.value);
        emit Transfer(address(0), msg.sender, msg.value);
    }

    /// @notice Seedha ETH bhejne par bhi deposit ho jata hai.
    receive() external payable {
        deposit();
    }

    /// @notice WETH burn karo, barabar ETH wapas lo (unwrap).
    function withdraw(uint256 amount) external {
        if (amount == 0) revert ZeroAmount();
        if (balanceOf[msg.sender] < amount) revert InsufficientBalance();
        balanceOf[msg.sender] -= amount;
        totalSupply -= amount;
        emit Withdrawal(msg.sender, amount);
        emit Transfer(msg.sender, address(0), amount);
        (bool success,) = msg.sender.call{value: amount}("");
        if (!success) revert EthTransferFailed();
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
        if (balanceOf[from] < amount) revert InsufficientBalance();
        if (allowance[from][msg.sender] < amount) revert InsufficientAllowance();
        allowance[from][msg.sender] -= amount;
        balanceOf[from] -= amount;
        balanceOf[to] += amount;
        emit Transfer(from, to, amount);
        return true;
    }
}
