// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./InvestmentTreasury.sol";
import "./GovToken.sol";

/**
 * @title GovernorDAO
 * @dev Basic governance contract for the Investment DAO.
 *      - Members can create proposals (to invest treasury funds).
 *      - Members vote with governance tokens.
 *      - If a proposal passes quorum & deadline, it can be executed.
 */
contract GovernorDAO {
    struct Proposal {
        uint256 id;
        string description;
        address payable recipient;
        uint256 amount;
        uint256 yesVotes;
        uint256 noVotes;
        uint256 deadline;
        bool executed;
    }

    InvestmentTreasury public treasury;
    GovToken public govToken;

    uint256 public proposalCount;
    uint256 public quorum; // minimum number of votes required
    uint256 public votingPeriod; // duration for proposals (in seconds)

    mapping(uint256 => Proposal) public proposals;
    mapping(uint256 => mapping(address => bool)) public hasVoted;

    event ProposalCreated(uint256 indexed id, string description, uint256 amount, address recipient);
    event Voted(uint256 indexed id, address voter, bool support, uint256 weight);
    event ProposalExecuted(uint256 indexed id, bool success);

    constructor(address _treasury, address _govToken, uint256 _quorum, uint256 _votingPeriod) {
        treasury = InvestmentTreasury(_treasury);
        govToken = GovToken(_govToken);
        quorum = _quorum;
        votingPeriod = _votingPeriod;
    }

    /**
     * @dev Create a new proposal.
     * @param _description Proposal details.
     * @param _recipient Address to send funds to if approved.
     * @param _amount ETH amount requested from treasury.
     */
    function createProposal(string memory _description, address payable _recipient, uint256 _amount) external {
        require(govToken.balanceOf(msg.sender) > 0, "Only token holders can propose");

        proposalCount++;
        proposals[proposalCount] = Proposal({
            id: proposalCount,
            description: _description,
            recipient: _recipient,
            amount: _amount,
            yesVotes: 0,
            noVotes: 0,
            deadline: block.timestamp + votingPeriod,
            executed: false
        });

        emit ProposalCreated(proposalCount, _description, _amount, _recipient);
    }

    /**
     * @dev Vote on a proposal.
     * @param _proposalId The ID of the proposal.
     * @param support True = Yes, False = No.
     */
    function vote(uint256 _proposalId, bool support) external {
        Proposal storage proposal = proposals[_proposalId];
        require(block.timestamp <= proposal.deadline, "Voting has ended");
        require(!hasVoted[_proposalId][msg.sender], "Already voted");

        uint256 weight = govToken.balanceOf(msg.sender);
        require(weight > 0, "No voting power");

        if (support) {
            proposal.yesVotes += weight;
        } else {
            proposal.noVotes += weight;
        }

        hasVoted[_proposalId][msg.sender] = true;

        emit Voted(_proposalId, msg.sender, support, weight);
    }

    /**
     * @dev Execute an approved proposal.
     * @param _proposalId The ID of the proposal.
     */
    function executeProposal(uint256 _proposalId) external {
        Proposal storage proposal = proposals[_proposalId];
        require(block.timestamp > proposal.deadline, "Voting not ended yet");
        require(!proposal.executed, "Already executed");
        require(proposal.yesVotes + proposal.noVotes >= quorum, "Quorum not reached");
        require(proposal.yesVotes > proposal.noVotes, "Proposal did not pass");

        proposal.executed = true;

        // Call treasury to send funds
        treasury.executeInvestment(proposal.recipient, proposal.amount);

        emit ProposalExecuted(_proposalId, true);
    }
}
