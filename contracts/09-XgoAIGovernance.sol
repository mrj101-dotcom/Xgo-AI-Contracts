// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// XgoAIGovernance — AI governance: proposals, voting, policy updates, model approval.
// Original Xgo code. UNAUDITED / EDUCATIONAL ONLY.
// Test on a testnet before any real use. No security or audit claims.
// No deployment has been made. No real personal data on-chain (hashes/IDs only);
// policy text and model details live off-chain, referenced here by hash/id.
pragma solidity ^0.8.20;

/// @title XgoAIGovernance
/// @notice Member governance for AI policy: propose, vote, tally, execute.
/// @dev Proposals cover parameter changes, policy updates and model approvals.
/// A proposal passes after its voting period when quorum is met and the
/// majority voted in favour. Execution only records the outcome on-chain;
/// applying a policy change is an off-chain / owner action.
contract XgoAIGovernance {
    address public owner;
    bool public paused;

    uint256 public constant VOTING_PERIOD = 3 days;
    uint256 public constant QUORUM = 3;

    enum ProposalKind {
        ParameterChange,
        PolicyUpdate,
        ModelApproval
    }

    enum ProposalStatus {
        Open,
        Passed,
        Rejected,
        Executed
    }

    struct Proposal {
        string title;
        ProposalKind kind;
        bytes32 parameterHash;
        uint256 newValue;
        bytes32 targetModelId;
        address proposer;
        uint256 votesFor;
        uint256 votesAgainst;
        uint256 deadline;
        bool executed;
        ProposalStatus status;
    }

    uint256 public proposalCount;
    mapping(uint256 => Proposal) public proposals;
    mapping(uint256 => mapping(address => bool)) public hasVoted;
    mapping(address => bool) public isMember;

    event MemberAdded(address indexed member);
    event MemberRemoved(address indexed member);
    event ProposalCreated(
        uint256 indexed proposalId,
        address indexed proposer,
        ProposalKind kind,
        string title,
        bytes32 targetModelId
    );
    event VoteCast(uint256 indexed proposalId, address indexed voter, bool support);
    event ProposalTallied(uint256 indexed proposalId, bool passed, uint256 votesFor, uint256 votesAgainst);
    event ProposalExecuted(uint256 indexed proposalId, address indexed executedBy);
    event Paused(address indexed by);
    event Unpaused(address indexed by);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    error NotOwner();
    error NotMember();
    error PausedContract();
    error ProposalNotFound();
    error AlreadyVoted();
    error VotingClosed();
    error VotingOpen();
    error InvalidStatus();

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    modifier onlyMember() {
        if (!isMember[msg.sender]) revert NotMember();
        _;
    }

    modifier whenNotPaused() {
        if (paused) revert PausedContract();
        _;
    }

    constructor() {
        owner = msg.sender;
        isMember[msg.sender] = true;
        emit MemberAdded(msg.sender);
    }

    /// @notice Add a governance member. Owner only.
    function addMember(address member) external onlyOwner {
        isMember[member] = true;
        emit MemberAdded(member);
    }

    /// @notice Remove a governance member. Owner only.
    function removeMember(address member) external onlyOwner {
        isMember[member] = false;
        emit MemberRemoved(member);
    }

    /// @notice Create a proposal. Members only. Returns the proposal id.
    function propose(
        string calldata title,
        ProposalKind kind,
        bytes32 parameterHash,
        uint256 newValue,
        bytes32 targetModelId
    ) external onlyMember whenNotPaused returns (uint256 proposalId) {
        proposalId = proposalCount;
        proposals[proposalId] = Proposal({
            title: title,
            kind: kind,
            parameterHash: parameterHash,
            newValue: newValue,
            targetModelId: targetModelId,
            proposer: msg.sender,
            votesFor: 0,
            votesAgainst: 0,
            deadline: block.timestamp + VOTING_PERIOD,
            executed: false,
            status: ProposalStatus.Open
        });
        proposalCount += 1;
        emit ProposalCreated(proposalId, msg.sender, kind, title, targetModelId);
    }

    /// @notice Vote on an open proposal. One vote per member per proposal.
    function vote(uint256 proposalId, bool support) external onlyMember whenNotPaused {
        if (proposalId >= proposalCount) revert ProposalNotFound();
        Proposal storage p = proposals[proposalId];
        if (p.status != ProposalStatus.Open) revert InvalidStatus();
        if (block.timestamp > p.deadline) revert VotingClosed();
        if (hasVoted[proposalId][msg.sender]) revert AlreadyVoted();
        hasVoted[proposalId][msg.sender] = true;
        if (support) {
            p.votesFor += 1;
        } else {
            p.votesAgainst += 1;
        }
        emit VoteCast(proposalId, msg.sender, support);
    }

    /// @notice Tally a proposal after its voting period. Owner only.
    function tally(uint256 proposalId) external onlyOwner {
        if (proposalId >= proposalCount) revert ProposalNotFound();
        Proposal storage p = proposals[proposalId];
        if (p.status != ProposalStatus.Open) revert InvalidStatus();
        if (block.timestamp <= p.deadline) revert VotingOpen();
        uint256 totalVotes = p.votesFor + p.votesAgainst;
        bool passed = totalVotes >= QUORUM && p.votesFor > p.votesAgainst;
        p.status = passed ? ProposalStatus.Passed : ProposalStatus.Rejected;
        emit ProposalTallied(proposalId, passed, p.votesFor, p.votesAgainst);
    }

    /// @notice Mark a passed proposal executed. Owner only.
    function execute(uint256 proposalId) external onlyOwner {
        if (proposalId >= proposalCount) revert ProposalNotFound();
        Proposal storage p = proposals[proposalId];
        if (p.status != ProposalStatus.Passed) revert InvalidStatus();
        p.executed = true;
        p.status = ProposalStatus.Executed;
        emit ProposalExecuted(proposalId, msg.sender);
    }

    /// @notice Pause new proposals and votes.
    function pause() external onlyOwner {
        paused = true;
        emit Paused(msg.sender);
    }

    /// @notice Unpause governance.
    function unpause() external onlyOwner {
        paused = false;
        emit Unpaused(msg.sender);
    }

    /// @notice Transfer contract ownership.
    function transferOwnership(address newOwner) external onlyOwner {
        address previousOwner = owner;
        owner = newOwner;
        emit OwnershipTransferred(previousOwner, newOwner);
    }

    /// @notice Read a proposal's full record.
    function getProposal(uint256 proposalId) external view returns (Proposal memory) {
        if (proposalId >= proposalCount) revert ProposalNotFound();
        return proposals[proposalId];
    }
}
