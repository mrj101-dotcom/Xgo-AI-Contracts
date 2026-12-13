// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// XgoAICompute — compute jobs for AI work: job id, provider, resources hash,
// status, completion proof hash. Demo prices only; testnet first.
// Original Xgo code. UNAUDITED / EDUCATIONAL ONLY.
// Test on a testnet before any real use. No security or audit claims.
// No deployment has been made. No real personal data on-chain (hashes/IDs only);
// the compute itself runs off-chain — this contract only tracks the job.
pragma solidity ^0.8.20;

/// @title XgoAICompute
/// @notice Post, accept, complete, cancel and dispute off-chain AI compute jobs.
/// @dev Resources are described by a hash of an off-chain spec (GPU type,
/// memory, duration). Completion is proven by a hash of the off-chain result,
/// not by re-running the job on-chain.
contract XgoAICompute {
    address public owner;
    bool public paused;

    enum JobStatus {
        Open,
        Accepted,
        Completed,
        Cancelled,
        Disputed
    }

    struct Job {
        address requester;
        address provider;
        bytes32 resourcesHash;
        uint256 price;
        JobStatus status;
        bytes32 completionProofHash;
        uint256 createdAt;
        uint256 updatedAt;
    }

    mapping(bytes32 => Job) public jobs;
    mapping(bytes32 => bool) public jobExists;

    event JobSubmitted(
        bytes32 indexed jobId,
        address indexed requester,
        bytes32 resourcesHash,
        uint256 price
    );
    event JobAccepted(bytes32 indexed jobId, address indexed provider);
    event JobCompleted(bytes32 indexed jobId, address indexed provider, bytes32 completionProofHash);
    event JobCancelled(bytes32 indexed jobId, address indexed cancelledBy, string reason);
    event JobDisputed(bytes32 indexed jobId, address indexed disputedBy, string reason);
    event DisputeResolved(bytes32 indexed jobId, bool completed, string note);
    event Paused(address indexed by);
    event Unpaused(address indexed by);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    error NotOwner();
    error NotRequester();
    error NotProvider();
    error PausedContract();
    error JobAlreadyExists();
    error JobNotFound();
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

    /// @notice Post a compute job. Caller is the requester.
    function submitJob(
        bytes32 jobId,
        bytes32 resourcesHash,
        uint256 price
    ) external whenNotPaused {
        if (jobId == bytes32(0)) revert EmptyId();
        if (jobExists[jobId]) revert JobAlreadyExists();
        jobs[jobId] = Job({
            requester: msg.sender,
            provider: address(0),
            resourcesHash: resourcesHash,
            price: price,
            status: JobStatus.Open,
            completionProofHash: bytes32(0),
            createdAt: block.timestamp,
            updatedAt: block.timestamp
        });
        jobExists[jobId] = true;
        emit JobSubmitted(jobId, msg.sender, resourcesHash, price);
    }

    /// @notice Accept an open job. Caller becomes the provider.
    function acceptJob(bytes32 jobId) external whenNotPaused {
        if (!jobExists[jobId]) revert JobNotFound();
        Job storage j = jobs[jobId];
        if (j.status != JobStatus.Open) revert InvalidStatus();
        j.provider = msg.sender;
        j.status = JobStatus.Accepted;
        j.updatedAt = block.timestamp;
        emit JobAccepted(jobId, msg.sender);
    }

    /// @notice Mark an accepted job complete with a proof hash. Provider only.
    function completeJob(bytes32 jobId, bytes32 completionProofHash) external {
        if (!jobExists[jobId]) revert JobNotFound();
        Job storage j = jobs[jobId];
        if (msg.sender != j.provider) revert NotProvider();
        if (j.status != JobStatus.Accepted) revert InvalidStatus();
        j.completionProofHash = completionProofHash;
        j.status = JobStatus.Completed;
        j.updatedAt = block.timestamp;
        emit JobCompleted(jobId, msg.sender, completionProofHash);
    }

    /// @notice Cancel an open job (requester) or an accepted job (requester or provider).
    function cancelJob(bytes32 jobId, string calldata reason) external {
        if (!jobExists[jobId]) revert JobNotFound();
        Job storage j = jobs[jobId];
        if (j.status == JobStatus.Open) {
            if (msg.sender != j.requester) revert NotRequester();
        } else if (j.status == JobStatus.Accepted) {
            if (msg.sender != j.requester && msg.sender != j.provider) revert NotRequester();
        } else {
            revert InvalidStatus();
        }
        j.status = JobStatus.Cancelled;
        j.updatedAt = block.timestamp;
        emit JobCancelled(jobId, msg.sender, reason);
    }

    /// @notice Dispute an accepted or completed job. Requester or provider only.
    function disputeJob(bytes32 jobId, string calldata reason) external {
        if (!jobExists[jobId]) revert JobNotFound();
        Job storage j = jobs[jobId];
        if (msg.sender != j.requester && msg.sender != j.provider) revert NotRequester();
        if (j.status != JobStatus.Accepted && j.status != JobStatus.Completed) {
            revert InvalidStatus();
        }
        j.status = JobStatus.Disputed;
        j.updatedAt = block.timestamp;
        emit JobDisputed(jobId, msg.sender, reason);
    }

    /// @notice Resolve a dispute. Owner only; completed = job stands, else cancelled.
    function resolveDispute(bytes32 jobId, bool completed, string calldata note) external onlyOwner {
        if (!jobExists[jobId]) revert JobNotFound();
        Job storage j = jobs[jobId];
        if (j.status != JobStatus.Disputed) revert InvalidStatus();
        j.status = completed ? JobStatus.Completed : JobStatus.Cancelled;
        j.updatedAt = block.timestamp;
        emit DisputeResolved(jobId, completed, note);
    }

    /// @notice Pause new jobs and acceptances.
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

    /// @notice Read a job's full record.
    function getJob(bytes32 jobId) external view returns (Job memory) {
        if (!jobExists[jobId]) revert JobNotFound();
        return jobs[jobId];
    }
}
