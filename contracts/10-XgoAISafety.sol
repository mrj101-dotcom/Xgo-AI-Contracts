// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// XgoAISafety — safety for AI models: risk levels, safety checks, incident
// reports, bans and suspensions.
// Original Xgo code. UNAUDITED / EDUCATIONAL ONLY.
// Test on a testnet before any real use. No security or audit claims.
// No deployment has been made. No real personal data on-chain (hashes/IDs only);
// incident details live off-chain, referenced here by hash.
pragma solidity ^0.8.20;

/// @title XgoAISafety
/// @notice Track model risk levels, record safety checks, log incidents, and
/// suspend or ban models that fail safety requirements.
/// @dev A ban or suspension is a recorded on-chain status. Other contracts
/// and off-chain services are expected to check it before serving a model;
/// this contract alone cannot stop an off-chain model from running.
contract XgoAISafety {
    address public owner;
    bool public paused;

    enum RiskLevel {
        Low,
        Medium,
        High,
        Critical
    }

    enum ModelSafetyStatus {
        Clear,
        UnderReview,
        Suspended,
        Banned
    }

    struct SafetyCheck {
        bytes32 modelId;
        bytes32 checkHash;
        bool passed;
        address checker;
        uint256 timestamp;
    }

    struct Incident {
        bytes32 modelId;
        bytes32 incidentHash;
        uint8 severity;
        address reporter;
        bool resolved;
        uint256 reportedAt;
    }

    mapping(bytes32 => RiskLevel) public riskLevel;
    mapping(bytes32 => bool) public riskLevelSet;
    mapping(bytes32 => ModelSafetyStatus) public safetyStatus;
    mapping(bytes32 => uint256) public checkCount;
    mapping(bytes32 => mapping(uint256 => SafetyCheck)) public safetyChecks;
    mapping(bytes32 => Incident) public incidents;
    mapping(bytes32 => bool) public incidentExists;
    mapping(address => bool) public isChecker;

    event RiskLevelSet(bytes32 indexed modelId, RiskLevel level);
    event CheckerSet(address indexed checker, bool isChecker);
    event SafetyCheckRecorded(
        bytes32 indexed modelId,
        bytes32 checkHash,
        bool passed,
        address indexed checker
    );
    event IncidentReported(
        bytes32 indexed incidentId,
        bytes32 indexed modelId,
        bytes32 incidentHash,
        uint8 severity,
        address indexed reporter
    );
    event IncidentResolved(bytes32 indexed incidentId, bytes32 indexed modelId);
    event ModelSuspended(bytes32 indexed modelId, string reason);
    event ModelBanned(bytes32 indexed modelId, string reason);
    event ModelCleared(bytes32 indexed modelId, string note);
    event Paused(address indexed by);
    event Unpaused(address indexed by);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    error NotOwner();
    error NotChecker();
    error PausedContract();
    error IncidentAlreadyExists();
    error IncidentNotFound();
    error IncidentAlreadyResolved();
    error ModelBannedAlready();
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

    /// @notice Set a model's risk level. Owner only.
    function setRiskLevel(bytes32 modelId, RiskLevel level) external onlyOwner {
        if (modelId == bytes32(0)) revert EmptyId();
        riskLevel[modelId] = level;
        riskLevelSet[modelId] = true;
        emit RiskLevelSet(modelId, level);
    }

    /// @notice Authorise or remove a safety checker. Owner only.
    function setChecker(address checker, bool allowed) external onlyOwner {
        isChecker[checker] = allowed;
        emit CheckerSet(checker, allowed);
    }

    /// @notice Record a safety check result for a model. Checkers (or owner) only.
    function recordSafetyCheck(
        bytes32 modelId,
        bytes32 checkHash,
        bool passed
    ) external whenNotPaused {
        if (!isChecker[msg.sender] && msg.sender != owner) revert NotChecker();
        if (modelId == bytes32(0)) revert EmptyId();
        uint256 index = checkCount[modelId];
        safetyChecks[modelId][index] = SafetyCheck({
            modelId: modelId,
            checkHash: checkHash,
            passed: passed,
            checker: msg.sender,
            timestamp: block.timestamp
        });
        checkCount[modelId] = index + 1;
        if (!passed) {
            safetyStatus[modelId] = ModelSafetyStatus.UnderReview;
        }
        emit SafetyCheckRecorded(modelId, checkHash, passed, msg.sender);
    }

    /// @notice Report a safety incident for a model. Anyone may report.
    function reportIncident(
        bytes32 incidentId,
        bytes32 modelId,
        bytes32 incidentHash,
        uint8 severity
    ) external whenNotPaused {
        if (incidentId == bytes32(0)) revert EmptyId();
        if (incidentExists[incidentId]) revert IncidentAlreadyExists();
        incidents[incidentId] = Incident({
            modelId: modelId,
            incidentHash: incidentHash,
            severity: severity,
            reporter: msg.sender,
            resolved: false,
            reportedAt: block.timestamp
        });
        incidentExists[incidentId] = true;
        safetyStatus[modelId] = ModelSafetyStatus.UnderReview;
        emit IncidentReported(incidentId, modelId, incidentHash, severity, msg.sender);
    }

    /// @notice Mark an incident resolved. Owner only.
    function resolveIncident(bytes32 incidentId) external onlyOwner {
        if (!incidentExists[incidentId]) revert IncidentNotFound();
        Incident storage incident = incidents[incidentId];
        if (incident.resolved) revert IncidentAlreadyResolved();
        incident.resolved = true;
        emit IncidentResolved(incidentId, incident.modelId);
    }

    /// @notice Suspend a model (temporary). Owner only.
    function suspendModel(bytes32 modelId, string calldata reason) external onlyOwner {
        if (modelId == bytes32(0)) revert EmptyId();
        if (safetyStatus[modelId] == ModelSafetyStatus.Banned) revert ModelBannedAlready();
        safetyStatus[modelId] = ModelSafetyStatus.Suspended;
        emit ModelSuspended(modelId, reason);
    }

    /// @notice Ban a model (permanent record; a ban can only be lifted by clearing). Owner only.
    function banModel(bytes32 modelId, string calldata reason) external onlyOwner {
        if (modelId == bytes32(0)) revert EmptyId();
        safetyStatus[modelId] = ModelSafetyStatus.Banned;
        emit ModelBanned(modelId, reason);
    }

    /// @notice Clear a suspended or under-review model back to Clear. Owner only.
    function clearModel(bytes32 modelId, string calldata note) external onlyOwner {
        if (modelId == bytes32(0)) revert EmptyId();
        safetyStatus[modelId] = ModelSafetyStatus.Clear;
        emit ModelCleared(modelId, note);
    }

    /// @notice Pause new checks and incident reports.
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

    /// @notice True when a model is Clear (not suspended, banned or under review).
    function isModelClear(bytes32 modelId) external view returns (bool) {
        return safetyStatus[modelId] == ModelSafetyStatus.Clear;
    }

    /// @notice Read one safety check for a model by index.
    function getSafetyCheck(bytes32 modelId, uint256 index) external view returns (SafetyCheck memory) {
        return safetyChecks[modelId][index];
    }

    /// @notice Read an incident's full record.
    function getIncident(bytes32 incidentId) external view returns (Incident memory) {
        if (!incidentExists[incidentId]) revert IncidentNotFound();
        return incidents[incidentId];
    }
}
