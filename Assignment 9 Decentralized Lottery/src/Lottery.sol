// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IERC20 {
    function transfer(address to, uint256 amount) external returns (bool);
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
}

interface IVRFCoordinator {
    struct RandomWordsRequest {
        bytes32 keyHash;
        uint256 subId;
        uint16 requestConfirmations;
        uint32 callbackGasLimit;
        uint32 numWords;
        bytes extraArgs;
    }

    function requestRandomWords(RandomWordsRequest calldata request) external returns (uint256 requestId);
}

/// @title Decentralized Lottery (Assignment 9) - Ahmed Raza
/// @notice Entry fees are paid in test USDC. Chainlink Automation starts
///         the draw after the entry period, Chainlink VRF v2.5 picks the
///         winner, the winner receives the whole pot, and a new round opens.
contract Lottery {
    enum State {
        OPEN,
        CALCULATING
    }

    IERC20 public immutable usdc;
    IVRFCoordinator public immutable vrfCoordinator;
    bytes32 public immutable keyHash;
    uint256 public immutable subscriptionId;
    uint256 public immutable entryFee; // in USDC smallest units (6 decimals)
    uint256 public immutable interval; // seconds per round

    uint16 public constant REQUEST_CONFIRMATIONS = 3;
    uint32 public constant CALLBACK_GAS_LIMIT = 200_000;
    uint32 public constant NUM_WORDS = 1;

    State public state;
    address[] public players;
    uint256 public lastTimestamp;
    uint256 public round;
    address public recentWinner;
    uint256 public pendingRequestId;

    event PlayerEntered(address indexed player, uint256 indexed round);
    event DrawRequested(uint256 indexed requestId, uint256 indexed round);
    event WinnerPicked(address indexed winner, uint256 amount, uint256 indexed round);

    error LotteryNotOpen();
    error UpkeepNotNeeded();
    error OnlyVRFCoordinator();
    error TransferFailed();

    constructor(
        address usdcAddress,
        address vrfCoordinatorAddress,
        bytes32 keyHash_,
        uint256 subscriptionId_,
        uint256 entryFee_,
        uint256 interval_
    ) {
        usdc = IERC20(usdcAddress);
        vrfCoordinator = IVRFCoordinator(vrfCoordinatorAddress);
        keyHash = keyHash_;
        subscriptionId = subscriptionId_;
        entryFee = entryFee_;
        interval = interval_;
        state = State.OPEN;
        lastTimestamp = block.timestamp;
        round = 1;
    }

    /// @notice Enter the current round. Caller must first approve entryFee USDC.
    function enterLottery() external {
        if (state != State.OPEN) revert LotteryNotOpen();
        bool ok = usdc.transferFrom(msg.sender, address(this), entryFee);
        if (!ok) revert TransferFailed();
        players.push(msg.sender);
        // forge-lint: disable-next-line(reentrancy-events)
        emit PlayerEntered(msg.sender, round);
    }

    /// @notice Chainlink Automation calls this off-chain to ask: draw now?
    function checkUpkeep(bytes calldata) external view returns (bool upkeepNeeded, bytes memory) {
        return (_upkeepNeeded(), "");
    }

    function _upkeepNeeded() internal view returns (bool) {
        // forge-lint: disable-next-line(block-timestamp)
        bool timePassed = (block.timestamp - lastTimestamp) >= interval;
        return timePassed && state == State.OPEN && players.length > 0
            && usdc.balanceOf(address(this)) > 0;
    }

    /// @notice Chainlink Automation calls this on-chain when checkUpkeep is true.
    function performUpkeep(bytes calldata) external {
        if (!_upkeepNeeded()) revert UpkeepNotNeeded();

        state = State.CALCULATING;

        // VRF v2.5 extraArgs: tag + ExtraArgsV1{nativePayment}.
        // nativePayment = true means the subscription pays in Sepolia ETH.
        bytes memory extraArgs = abi.encodeWithSelector(bytes4(0x92fd1338), true);

        pendingRequestId = vrfCoordinator.requestRandomWords(
            IVRFCoordinator.RandomWordsRequest({
                keyHash: keyHash,
                subId: subscriptionId,
                requestConfirmations: REQUEST_CONFIRMATIONS,
                callbackGasLimit: CALLBACK_GAS_LIMIT,
                numWords: NUM_WORDS,
                extraArgs: extraArgs
            })
        );
        // forge-lint: disable-next-line(reentrancy-events)
        emit DrawRequested(pendingRequestId, round);
    }

    /// @notice Only the VRF coordinator may deliver the random word.
    function rawFulfillRandomWords(uint256, uint256[] calldata randomWords) external {
        if (msg.sender != address(vrfCoordinator)) revert OnlyVRFCoordinator();

        uint256 winnerIndex = randomWords[0] % players.length;
        address winner = players[winnerIndex];
        uint256 amount = usdc.balanceOf(address(this));

        recentWinner = winner;
        players = new address[](0);
        state = State.OPEN;
        lastTimestamp = block.timestamp;
        uint256 finishedRound = round;
        round += 1;

        emit WinnerPicked(winner, amount, finishedRound);

        bool ok = usdc.transfer(winner, amount);
        if (!ok) revert TransferFailed();
    }

    function getPlayersCount() external view returns (uint256) {
        return players.length;
    }

    function getPlayer(uint256 index) external view returns (address) {
        return players[index];
    }
}