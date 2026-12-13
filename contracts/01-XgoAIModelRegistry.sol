// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// XgoAIModelRegistry — registry of AI models: version, content hash, owner, status.
// Original Xgo code. UNAUDITED / EDUCATIONAL ONLY.
// Test on a testnet before any real use. No security or audit claims.
// No deployment has been made. No real personal data on-chain (hashes/IDs only).
// No AI inference is executed on-chain; this contract only records model metadata.
pragma solidity ^0.8.20;

/// @title XgoAIModelRegistry
/// @notice Register and track AI models by id, version and content hash.
/// @dev A model id is an off-chain identifier (e.g. keccak256 of a name);
/// only hashes and ids are stored on-chain, never model weights or personal data.
contract XgoAIModelRegistry {
    address public owner;
    bool public paused;

    enum ModelStatus {
        Active,
        Deprecated,
        Withdrawn
    }

    struct Model {
        string name;
        string version;
        bytes32 modelHash;
        bytes32 licenceTermsHash;
        address modelOwner;
        ModelStatus status;
        uint256 registeredAt;
        uint256 updatedAt;
    }

    mapping(bytes32 => Model) public models;
    mapping(bytes32 => bool) public modelExists;
    bytes32[] public modelIds;

    event ModelRegistered(
        bytes32 indexed modelId,
        string name,
        string version,
        bytes32 modelHash,
        address indexed modelOwner
    );
    event ModelUpdated(bytes32 indexed modelId, string version, bytes32 modelHash);
    event ModelDeprecated(bytes32 indexed modelId, string reason);
    event ModelWithdrawn(bytes32 indexed modelId, string reason);
    event ModelOwnerTransferred(
        bytes32 indexed modelId,
        address indexed previousOwner,
        address indexed newOwner
    );
    event Paused(address indexed by);
    event Unpaused(address indexed by);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    error NotOwner();
    error NotModelOwner();
    error PausedContract();
    error ModelAlreadyExists();
    error ModelNotFound();
    error ModelNotActive();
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

    /// @notice Register a new model. The caller becomes the model owner.
    function registerModel(
        bytes32 modelId,
        string calldata name,
        string calldata version,
        bytes32 modelHash,
        bytes32 licenceTermsHash
    ) external whenNotPaused {
        if (modelId == bytes32(0)) revert EmptyId();
        if (modelExists[modelId]) revert ModelAlreadyExists();
        models[modelId] = Model({
            name: name,
            version: version,
            modelHash: modelHash,
            licenceTermsHash: licenceTermsHash,
            modelOwner: msg.sender,
            status: ModelStatus.Active,
            registeredAt: block.timestamp,
            updatedAt: block.timestamp
        });
        modelExists[modelId] = true;
        modelIds.push(modelId);
        emit ModelRegistered(modelId, name, version, modelHash, msg.sender);
    }

    /// @notice Update the version / hash of a model. Model owner or contract owner only.
    function updateModel(
        bytes32 modelId,
        string calldata version,
        bytes32 modelHash
    ) external whenNotPaused {
        if (!modelExists[modelId]) revert ModelNotFound();
        Model storage m = models[modelId];
        if (msg.sender != m.modelOwner && msg.sender != owner) revert NotModelOwner();
        if (m.status != ModelStatus.Active) revert ModelNotActive();
        m.version = version;
        m.modelHash = modelHash;
        m.updatedAt = block.timestamp;
        emit ModelUpdated(modelId, version, modelHash);
    }

    /// @notice Mark a model deprecated (still readable, no longer recommended).
    function deprecateModel(bytes32 modelId, string calldata reason) external whenNotPaused {
        if (!modelExists[modelId]) revert ModelNotFound();
        Model storage m = models[modelId];
        if (msg.sender != m.modelOwner && msg.sender != owner) revert NotModelOwner();
        if (m.status != ModelStatus.Active) revert ModelNotActive();
        m.status = ModelStatus.Deprecated;
        m.updatedAt = block.timestamp;
        emit ModelDeprecated(modelId, reason);
    }

    /// @notice Withdraw a model from the registry entirely.
    function withdrawModel(bytes32 modelId, string calldata reason) external whenNotPaused {
        if (!modelExists[modelId]) revert ModelNotFound();
        Model storage m = models[modelId];
        if (msg.sender != m.modelOwner && msg.sender != owner) revert NotModelOwner();
        m.status = ModelStatus.Withdrawn;
        m.updatedAt = block.timestamp;
        emit ModelWithdrawn(modelId, reason);
    }

    /// @notice Transfer ownership of a model to a new owner.
    function transferModelOwner(bytes32 modelId, address newOwner) external {
        if (!modelExists[modelId]) revert ModelNotFound();
        Model storage m = models[modelId];
        if (msg.sender != m.modelOwner) revert NotModelOwner();
        address previousOwner = m.modelOwner;
        m.modelOwner = newOwner;
        m.updatedAt = block.timestamp;
        emit ModelOwnerTransferred(modelId, previousOwner, newOwner);
    }

    /// @notice Pause new registrations and updates.
    function pause() external onlyOwner {
        paused = true;
        emit Paused(msg.sender);
    }

    /// @notice Unpause the registry.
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

    /// @notice Read a model's full record.
    function getModel(bytes32 modelId) external view returns (Model memory) {
        if (!modelExists[modelId]) revert ModelNotFound();
        return models[modelId];
    }

    /// @notice True when a model exists and is Active.
    function isActiveModel(bytes32 modelId) external view returns (bool) {
        return modelExists[modelId] && models[modelId].status == ModelStatus.Active;
    }

    /// @notice Number of models ever registered.
    function modelCount() external view returns (uint256) {
        return modelIds.length;
    }
}
