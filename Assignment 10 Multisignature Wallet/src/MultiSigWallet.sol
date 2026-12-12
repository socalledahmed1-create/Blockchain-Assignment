// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title Multisignature Wallet (Assignment 10) - Ahmed Raza
/// @notice Teen owners hain aur kisi bhi payment ke liye 2 alag owners ki
///         approval lazmi hai. Ek approval kaafi nahi hoti, aur jo payment
///         ek dafa execute ho jaye wo dobara execute nahi hoti.
contract MultiSigWallet {
    address[] public owners;
    mapping(address => bool) public isOwner;
    uint256 public immutable requiredApprovals;

    struct Transaction {
        address to;
        uint256 value;
        bool executed;
        uint256 numConfirmations;
    }

    Transaction[] public transactions;
    mapping(uint256 => mapping(address => bool)) public isConfirmed;

    event Deposit(address indexed sender, uint256 amount);
    event TransactionSubmitted(uint256 indexed txId, address indexed to, uint256 value);
    event TransactionConfirmed(uint256 indexed txId, address indexed owner);
    event TransactionExecuted(uint256 indexed txId, address indexed to, uint256 value);

    error NotOwner();
    error InvalidOwner();
    error DuplicateOwner();
    error InvalidRequiredApprovals();
    error TxDoesNotExist();
    error TxAlreadyExecuted();
    error TxAlreadyConfirmed();
    error NotEnoughConfirmations();
    error TransferFailed();

    modifier onlyOwner() {
        if (!isOwner[msg.sender]) revert NotOwner();
        _;
    }

    constructor(address[] memory owners_, uint256 requiredApprovals_) {
        if (owners_.length == 0) revert InvalidOwner();
        if (requiredApprovals_ == 0 || requiredApprovals_ > owners_.length) {
            revert InvalidRequiredApprovals();
        }
        for (uint256 i = 0; i < owners_.length; i++) {
            address owner = owners_[i];
            // forge-lint: disable-next-line(require-revert-in-loop)
            if (owner == address(0)) revert InvalidOwner();
            // forge-lint: disable-next-line(require-revert-in-loop)
            if (isOwner[owner]) revert DuplicateOwner();
            isOwner[owner] = true;
            owners.push(owner);
        }
        requiredApprovals = requiredApprovals_;
    }

    receive() external payable {
        emit Deposit(msg.sender, msg.value);
    }

    /// @notice Payment propose karo. Propose karne walay owner ki approval
    ///         khud ba khud gin li jati hai, is liye pehli approval mil jati hai.
    function submitTransaction(address to, uint256 value) external onlyOwner returns (uint256 txId) {
        txId = transactions.length;
        transactions.push(
            Transaction({to: to, value: value, executed: false, numConfirmations: 1})
        );
        isConfirmed[txId][msg.sender] = true;
        emit TransactionSubmitted(txId, to, value);
        emit TransactionConfirmed(txId, msg.sender);
    }

    /// @notice Dusra owner apni approval deta hai. Ek hi owner do dafa
    ///         approval nahi de sakta, is liye approvals hamesha alag hoti hain.
    function confirmTransaction(uint256 txId) external onlyOwner {
        if (txId >= transactions.length) revert TxDoesNotExist();
        Transaction storage transaction = transactions[txId];
        if (transaction.executed) revert TxAlreadyExecuted();
        if (isConfirmed[txId][msg.sender]) revert TxAlreadyConfirmed();
        isConfirmed[txId][msg.sender] = true;
        transaction.numConfirmations += 1;
        emit TransactionConfirmed(txId, msg.sender);
    }

    /// @notice Payment tabhi execute hoti hai jab required approvals mil jayen,
    ///         aur sirf ek dafa.
    function executeTransaction(uint256 txId) external onlyOwner {
        if (txId >= transactions.length) revert TxDoesNotExist();
        Transaction storage transaction = transactions[txId];
        if (transaction.executed) revert TxAlreadyExecuted();
        if (transaction.numConfirmations < requiredApprovals) revert NotEnoughConfirmations();

        transaction.executed = true;
        emit TransactionExecuted(txId, transaction.to, transaction.value);

        // forge-lint: disable-next-line(arbitrary-send-eth)
        (bool ok,) = transaction.to.call{value: transaction.value}("");
        if (!ok) revert TransferFailed();
    }

    function getOwners() external view returns (address[] memory) {
        return owners;
    }

    function getTransactionCount() external view returns (uint256) {
        return transactions.length;
    }

    function getTransaction(uint256 txId)
        external
        view
        returns (address to, uint256 value, bool executed, uint256 numConfirmations)
    {
        Transaction storage transaction = transactions[txId];
        return (transaction.to, transaction.value, transaction.executed, transaction.numConfirmations);
    }
}
