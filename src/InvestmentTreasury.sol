// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title InvestmentTreasury
 * @dev Holds DAO funds (ETH) and allows spending only via governance.
 *      - Members deposit ETH into the treasury.
 *      - Governance contract (GovernorDAO) is the only one that can execute investments.
 *      - All balances are tracked for transparency.
 */
contract InvestmentTreasury {
    address public governor; // DAO Governor contract address (set once)
    mapping(address => uint256) public contributions; // track member deposits
    uint256 public totalFunds; // total ETH inside treasury

    event Deposited(address indexed user, uint256 amount);
    event InvestmentExecuted(address indexed to, uint256 amount);

    modifier onlyGovernor() {
        require(msg.sender == governor, "Not authorized: Governor only");
        _;
    }

    constructor(address _governor) {
        require(_governor != address(0), "Governor address required");
        governor = _governor;
    }

    /**
     * @dev Deposit ETH into the treasury.
     */
    function deposit() external payable {
        require(msg.value > 0, "Must deposit ETH");
        contributions[msg.sender] += msg.value;
        totalFunds += msg.value;

        emit Deposited(msg.sender, msg.value);
    }

    /**
     * @dev Get current treasury balance.
     */
    function getBalance() public view returns (uint256) {
        return address(this).balance;
    }

    /**
     * @dev Governor executes an investment (sends ETH).
     * @param to The recipient address.
     * @param amount The ETH amount to send.
     */
    function executeInvestment(address payable to, uint256 amount) external onlyGovernor {
        require(to != address(0), "Invalid recipient");
        require(amount <= address(this).balance, "Insufficient funds");

        totalFunds -= amount;
        (bool success, ) = to.call{value: amount}("");
        require(success, "Transfer failed");

        emit InvestmentExecuted(to, amount);
    }
}
