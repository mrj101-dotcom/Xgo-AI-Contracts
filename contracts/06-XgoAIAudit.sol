// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// XgoAIAudit — AI audit log: decisions, input/output hashes, human review, appeals.
// Original Xgo code. UNAUDITED / EDUCATIONAL ONLY.
// Test on a testnet before any real use. No security or audit claims.
// No deployment has been made. No real personal data on-chain (hashes/IDs only);
// decision contents are stored off-chain, only their hashes here.
pragma solidity ^0.8.20;

/// @title XgoAIAudit
/// @notice Append-only audit log for AI decisions, with human review and appeals.
/// @dev A decision is logged with hashes of its inputs and outputs. A human
/// reviewer can approve or flag it, and the affected party can appeal; the
/// contract owner resolves appeals. Nothing here re-runs the AI decision.
contract XgoAIAudit {
    address public owner;
    bool public paused;

    enum AuditStatus {
        Logged,
        UnderReview,
        Approved,
        Flagged,
        Appealed,
        Resolved
    }

    struct Decision {
        bytes32 modelId;
        bytes32 inputHash;
        bytes32 outputHash;
        bytes32 decisionHash;
        address submittedBy;
        address reviewer;
        AuditStatus status;
        string reviewNote;
        uint256 loggedAt;
        uint256 updatedAt;
    }

    mapping(bytes32 => Decision) public decisions;
    mapping(bytes32 => bool) public decisionExists;
    mapping(address => bool) public isReviewer;

    event DecisionLogged(
        bytes32 indexed decisionId,
        bytes32 indexed modelId,
        bytes32 inputHash,
        bytes32 outputHash,
        bytes32 decisionHash,
        address indexed submittedBy
    );
    event ReviewerSet(address indexed reviewer, bool isReviewer);
    event ReviewRequested(bytes32 indexed decisionId, address indexed requestedBy);
    event ReviewSubmitted(
        bytes32 indexed decisionId,
        address indexed reviewer,
        bool approved,
        string note
    );
    event AppealFiled(bytes32 indexed decisionId, address indexed appealedBy, string reason);
    event AppealResolved(bytes32 indexed decisionId, bool upheld, string note);
    event Paused(address indexed by);
    event Unpaused(address indexed by);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    error NotOwner();
    error NotReviewer();
    error PausedContract();
    error DecisionAlreadyExists();
    error DecisionNotFound();
    error InvalidStatus();
    error EmptyId();

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    modifier whenNotPaused() {
        if (paused) revert PausedContract();
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    /// @notice Log one AI decision (hashes only). Anyone may log.
    function logDecision(
        bytes32 decisionId,
        bytes32 modelId,
        bytes32 inputHash,
        bytes32 outputHash,
        bytes32 decisionHash
    ) external whenNotPaused {
        if (decisionId == bytes32(0)) revert EmptyId();
        if (decisionExists[decisionId]) revert DecisionAlreadyExists();
        decisions[decisionId] = Decision({
            modelId: modelId,
            inputHash: inputHash,
            outputHash: outputHash,
            decisionHash: decisionHash,
            submittedBy: msg.sender,
            reviewer: address(0),
            status: AuditStatus.Logged,
            reviewNote: "",
            loggedAt: block.timestamp,
            updatedAt: block.timestamp
        });
        decisionExists[decisionId] = true;
        emit DecisionLogged(decisionId, modelId, inputHash, outputHash, decisionHash, msg.sender);
    }

    /// @notice Authorise or remove a human reviewer. Owner only.
    function setReviewer(address reviewer, bool allowed) external onlyOwner {
        isReviewer[reviewer] = allowed;
        emit ReviewerSet(reviewer, allowed);
    }

    /// @notice Move a logged decision into human review.
    function requestReview(bytes32 decisionId) external whenNotPaused {
        if (!decisionExists[decisionId]) revert DecisionNotFound();
        Decision storage d = decisions[decisionId];
        if (d.status != AuditStatus.Logged) revert InvalidStatus();
        d.status = AuditStatus.UnderReview;
        d.updatedAt = block.timestamp;
        emit ReviewRequested(decisionId, msg.sender);
    }

    /// @notice Submit a human review of a decision under review. Reviewers only.
    function submitReview(bytes32 decisionId, bool approved, string calldata note) external {
        if (!isReviewer[msg.sender]) revert NotReviewer();
        if (!decisionExists[decisionId]) revert DecisionNotFound();
        Decision storage d = decisions[decisionId];
        if (d.status != AuditStatus.UnderReview) revert InvalidStatus();
        d.reviewer = msg.sender;
        d.reviewNote = note;
        d.status = approved ? AuditStatus.Approved : AuditStatus.Flagged;
        d.updatedAt = block.timestamp;
        emit ReviewSubmitted(decisionId, msg.sender, approved, note);
    }

    /// @notice Appeal a flagged (or approved) decision. The original submitter only.
    function appealDecision(bytes32 decisionId, string calldata reason) external {
        if (!decisionExists[decisionId]) revert DecisionNotFound();
        Decision storage d = decisions[decisionId];
        if (msg.sender != d.submittedBy) revert NotOwner();
        if (d.status != AuditStatus.Flagged && d.status != AuditStatus.Approved) {
            revert InvalidStatus();
        }
        d.status = AuditStatus.Appealed;
        d.updatedAt = block.timestamp;
        emit AppealFiled(decisionId, msg.sender, reason);
    }

    /// @notice Resolve an appeal. Owner only; upheld = review stands, else decision is flagged.
    function resolveAppeal(bytes32 decisionId, bool upheld, string calldata note) external onlyOwner {
        if (!decisionExists[decisionId]) revert DecisionNotFound();
        Decision storage d = decisions[decisionId];
        if (d.status != AuditStatus.Appealed) revert InvalidStatus();
        d.reviewNote = note;
        d.status = upheld ? AuditStatus.Approved : AuditStatus.Flagged;
        d.updatedAt = block.timestamp;
        emit AppealResolved(decisionId, upheld, note);
    }

    /// @notice Pause new logs and review requests.
    function pause() external onlyOwner {
        paused = true;
        emit Paused(msg.sender);
    }

    /// @notice Unpause the contract.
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

    /// @notice Read a decision's full record.
    function getDecision(bytes32 decisionId) external view returns (Decision memory) {
        if (!decisionExists[decisionId]) revert DecisionNotFound();
        return decisions[decisionId];
    }
}
