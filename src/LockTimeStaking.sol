// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./GovToken.sol";

/**
 * @title LockTimeStaking
 * @dev Members lock GovTokens for a period to gain boosted voting power.
 */
contract LockTimeStaking {
    GovToken public govToken;

    struct Stake {
        uint256 amount;
        uint256 unlockTime;
    }

    mapping(address => Stake) public stakes;

    event TokensStaked(address indexed user, uint256 amount, uint256 lockPeriod);
    event TokensWithdrawn(address indexed user, uint256 amount);

    constructor(address _govToken) {
        govToken = GovToken(_govToken);
    }

    /**
     * @dev Stake tokens with a lock period.
     * @param amount Number of GovTokens to lock.
     * @param lockPeriod Time in seconds to lock (e.g., 30 days).
     */
    function stake(uint256 amount, uint256 lockPeriod) external {
        require(amount > 0, "Cannot stake 0");
        require(lockPeriod >= 1 weeks, "Minimum lock is 1 week");

        govToken.transferFrom(msg.sender, address(this), amount);

        // Add to stake
        stakes[msg.sender].amount += amount;
        stakes[msg.sender].unlockTime = block.timestamp + lockPeriod;

        emit TokensStaked(msg.sender, amount, lockPeriod);
    }

    /**
     * @dev Withdraw staked tokens after lock expires.
     */
    function withdraw() external {
        Stake storage stakeData = stakes[msg.sender];
        require(block.timestamp >= stakeData.unlockTime, "Still locked");
        require(stakeData.amount > 0, "No tokens staked");

        uint256 amount = stakeData.amount;
        stakeData.amount = 0;

        govToken.transfer(msg.sender, amount);

        emit TokensWithdrawn(msg.sender, amount);
    }

    /**
     * @dev Get voting power of a user (base amount + time boost).
     *      - Longer lock = more voting weight.
     */
    function votingPower(address user) external view returns (uint256) {
        Stake memory stakeData = stakes[user];
        if (stakeData.amount == 0) return 0;

        // Boost: +1% per week locked (capped at +100%)
        uint256 weeksLocked = (stakeData.unlockTime - block.timestamp) / 1 weeks;
        if (block.timestamp >= stakeData.unlockTime) {
            weeksLocked = 0; // expired lock has no boost
        }
        uint256 boost = (stakeData.amount * weeksLocked) / 100; // 1% per week
        if (boost > stakeData.amount) boost = stakeData.amount; // cap at 100%

        return stakeData.amount + boost;
    }
}
