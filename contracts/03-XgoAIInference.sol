// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// XgoAIInference — verifiable log of AI inference calls: model, input hash,
// output hash, cost, timestamp. Inference is RECORDED here, never executed
// on-chain — no AI model runs inside this contract.
// Original Xgo code. UNAUDITED / EDUCATIONAL ONLY.
// Test on a testnet before any real use. No security or audit claims.
// No deployment has been made. No real personal data on-chain (hashes/IDs only);
// prompts and outputs are stored off-chain, only their hashes here.
pragma solidity ^0.8.20;

/// @title XgoAIInference
/// @notice Append-only, verifiable log of AI inference calls.
/// @dev Each record proves that a given model produced a given output hash
/// from a given input hash at a given time, for a recorded cost. Anyone can
/// re-derive the hashes off-chain and compare them with the log.
contract XgoAIInference {
    address public owner;
    bool public paused;
    uint256 public inferenceCount;

    struct InferenceRecord {
        bytes32 modelId;
        bytes32 inputHash;
        bytes32 outputHash;
        uint256 cost;
        address requester;
        uint256 timestamp;
    }

    mapping(uint256 => InferenceRecord) public inferences;
    mapping(bytes32 => uint256[]) public inferencesByModel;

    event InferenceRecorded(
        uint256 indexed inferenceId,
        bytes32 indexed modelId,
        bytes32 inputHash,
        bytes32 outputHash,
        uint256 cost,
        address indexed requester
    );
    event Paused(address indexed by);
    event Unpaused(address indexed by);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    error NotOwner();
    error PausedContract();
    error InferenceNotFound();
    error EmptyModelId();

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

    /// @notice Record one inference call in the log. Returns the record id.
    /// @dev This only logs hashes; no inference is performed on-chain.
    function recordInference(
        bytes32 modelId,
        bytes32 inputHash,
        bytes32 outputHash,
        uint256 cost
    ) external whenNotPaused returns (uint256 inferenceId) {
        if (modelId == bytes32(0)) revert EmptyModelId();
        inferenceId = inferenceCount;
        inferences[inferenceId] = InferenceRecord({
            modelId: modelId,
            inputHash: inputHash,
            outputHash: outputHash,
            cost: cost,
            requester: msg.sender,
            timestamp: block.timestamp
        });
        inferencesByModel[modelId].push(inferenceId);
        inferenceCount += 1;
        emit InferenceRecorded(inferenceId, modelId, inputHash, outputHash, cost, msg.sender);
    }

    /// @notice Pause new inference records.
    function pause() external onlyOwner {
        paused = true;
        emit Paused(msg.sender);
    }

    /// @notice Unpause the log.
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

    /// @notice Read one inference record by id.
    function getInference(uint256 inferenceId) external view returns (InferenceRecord memory) {
        if (inferenceId >= inferenceCount) revert InferenceNotFound();
        return inferences[inferenceId];
    }

    /// @notice All inference ids recorded for one model.
    function getInferencesByModel(bytes32 modelId) external view returns (uint256[] memory) {
        return inferencesByModel[modelId];
    }

    /// @notice Total cost recorded across all inferences for one model.
    function totalCostForModel(bytes32 modelId) external view returns (uint256 total) {
        uint256[] storage ids = inferencesByModel[modelId];
        for (uint256 i = 0; i < ids.length; i++) {
            total += inferences[ids[i]].cost;
        }
    }
}
