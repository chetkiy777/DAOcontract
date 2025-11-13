// SPDX-License-Identifier: Nolicense
pragma solidity ^0.8.30;

import {Ownable} from "../lib/openzeppelin-contracts/contracts/access/Ownable.sol";
import {IERC20} from "../lib/openzeppelin-contracts/contracts/interfaces/IERC20.sol";

contract DAOcontract is Ownable {



    struct Proposal {
        uint id;
        string description;
        bool executed;
        uint voteCounterFor;
        uint voteCounterAgainst;
        uint dedline;
    }

    uint public constant QUORUM_PRECENTAGE = 50;


    IERC20 public governanceToken;
    uint public proposalCount;
    uint public minTokenToCreateProposal; // 100 tokens
    uint public votingPeriod = 3 days; // 3 days
    mapping(uint => Proposal) public proposals;

    event ProposalCreated(uint id, address creator, string description);
    event ProposalExecuted(uint id, address executor);
    event Voted(uint id, address voter, bool support, uint amount);

    constructor(address _governanceToken, uint _minTokenToCreateProposal, uint _votingPeriod) Ownable(msg.sender) {
        require(_governanceToken != address(0), "Governance token address is not set");
        require(votingPeriod > 0, "Voting period must be greater than zero");

        governanceToken = IERC20(_governanceToken);
        votingPeriod = _votingPeriod;
        minTokenToCreateProposal = _minTokenToCreateProposal;
    }



    function createProposal(string memory _description) public onlyOwner() {
        require(bytes(_description).length > 0, "Description cannot be empty");
        require(governanceToken.balanceOf(msg.sender) >= minTokenToCreateProposal, "Not enough tokens to create proposal");
        proposalCount++;
        uint currentId = proposalCount;

        proposals[proposalCount] = Proposal({
            id: currentId,
            description: _description,
            executed: false,
            voteCounterFor: 0,
            voteCounterAgainst: 0,
            dedline: block.timestamp + votingPeriod
        });
        emit ProposalCreated(proposalCount, msg.sender, _description);
    }


    function vote(uint _proposalId, bool _support, uint _amount) public {
        Proposal storage proposal = proposals[_proposalId];

        require(_proposalId > 0 && _proposalId <= proposalCount, "Proposal does not exist");
        require(block.timestamp < proposal.dedline, "Voting period has ended");
        require(_amount > 0, "Amount must be greater than zero");
        require(governanceToken.balanceOf(msg.sender) >= _amount, "Not enough tokens to vote");

        if (_support) {
            proposal.voteCounterFor += _amount;
        } else {
            proposal.voteCounterAgainst += _amount;
        }

        emit Voted(_proposalId, msg.sender, _support, _amount);

    }


    function executeProposal(uint _proposalId) external  {
        Proposal storage proposal = proposals[_proposalId];

        require(_proposalId > 0 && _proposalId <= proposalCount, "Proposal does not exist");
        require(!proposal.executed, "Proposal has already been executed");
        require(block.timestamp >= proposal.dedline, "Voting period is still ongoing");

        uint totalVotes = proposal.voteCounterFor + proposal.voteCounterAgainst;
        require(totalVotes > 0, "No votes cast for this proposal");

        uint quporumVotes = (totalVotes * QUORUM_PRECENTAGE) / 100;
        require(proposal.voteCounterFor > quporumVotes, "Proposal did not reach quorum");

        proposal.executed = true;

        emit ProposalExecuted(_proposalId, msg.sender);
    }


    function getProposal(uint id) public view returns(Proposal memory) {
        return proposals[id];
    }
}