// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// XgoAIAgent — registry of AI agents: agent id, owner, capabilities hash,
// permissions bitmask, status.
// Original Xgo code. UNAUDITED / EDUCATIONAL ONLY.
// Test on a testnet before any real use. No security or audit claims.
// No deployment has been made. No real personal data on-chain (hashes/IDs only).
pragma solidity ^0.8.20;

/// @title XgoAIAgent
/// @notice Register and manage AI agents, their capabilities and permissions.
/// @dev Capabilities are stored as a hash of an off-chain capability list.
/// Permissions are a bitmask: bit 0 = read, bit 1 = write, bit 2 = spend,
/// bit 3 = call external contracts, bit 4 = manage other agents.
contract XgoAIAgent {
    address public owner;
    bool public paused;

    uint256 public constant PERM_READ = 1 << 0;
    uint256 public constant PERM_WRITE = 1 << 1;
    uint256 public constant PERM_SPEND = 1 << 2;
    uint256 public constant PERM_EXTERNAL_CALL = 1 << 3;
    uint256 public constant PERM_MANAGE_AGENTS = 1 << 4;

    enum AgentStatus {
        Active,
        Suspended,
        Retired
    }

    struct Agent {
        address agentOwner;
        bytes32 capabilitiesHash;
        uint256 permissions;
        AgentStatus status;
        uint256 registeredAt;
        uint256 updatedAt;
    }

    mapping(bytes32 => Agent) public agents;
    mapping(bytes32 => bool) public agentExists;
    bytes32[] public agentIds;

    event AgentRegistered(
        bytes32 indexed agentId,
        address indexed agentOwner,
        bytes32 capabilitiesHash,
        uint256 permissions
    );
    event AgentCapabilitiesUpdated(bytes32 indexed agentId, bytes32 capabilitiesHash);
    event AgentPermissionsUpdated(bytes32 indexed agentId, uint256 permissions);
    event AgentSuspended(bytes32 indexed agentId, string reason);
    event AgentReactivated(bytes32 indexed agentId);
    event AgentRetired(bytes32 indexed agentId, string reason);
    event AgentOwnerTransferred(
        bytes32 indexed agentId,
        address indexed previousOwner,
        address indexed newOwner
    );
    event Paused(address indexed by);
    event Unpaused(address indexed by);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    error NotOwner();
    error NotAgentOwner();
    error PausedContract();
    error AgentAlreadyExists();
    error AgentNotFound();
    error AgentNotActive();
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

    /// @notice Register a new agent. Caller becomes the agent owner.
    function registerAgent(
        bytes32 agentId,
        bytes32 capabilitiesHash,
        uint256 permissions
    ) external whenNotPaused {
        if (agentId == bytes32(0)) revert EmptyId();
        if (agentExists[agentId]) revert AgentAlreadyExists();
        agents[agentId] = Agent({
            agentOwner: msg.sender,
            capabilitiesHash: capabilitiesHash,
            permissions: permissions,
            status: AgentStatus.Active,
            registeredAt: block.timestamp,
            updatedAt: block.timestamp
        });
        agentExists[agentId] = true;
        agentIds.push(agentId);
        emit AgentRegistered(agentId, msg.sender, capabilitiesHash, permissions);
    }

    /// @notice Update an agent's capabilities hash. Agent owner or contract owner only.
    function setCapabilities(bytes32 agentId, bytes32 capabilitiesHash) external whenNotPaused {
        if (!agentExists[agentId]) revert AgentNotFound();
        Agent storage a = agents[agentId];
        if (msg.sender != a.agentOwner && msg.sender != owner) revert NotAgentOwner();
        if (a.status != AgentStatus.Active) revert AgentNotActive();
        a.capabilitiesHash = capabilitiesHash;
        a.updatedAt = block.timestamp;
        emit AgentCapabilitiesUpdated(agentId, capabilitiesHash);
    }

    /// @notice Update an agent's permission bitmask. Agent owner or contract owner only.
    function setPermissions(bytes32 agentId, uint256 permissions) external whenNotPaused {
        if (!agentExists[agentId]) revert AgentNotFound();
        Agent storage a = agents[agentId];
        if (msg.sender != a.agentOwner && msg.sender != owner) revert NotAgentOwner();
        if (a.status != AgentStatus.Active) revert AgentNotActive();
        a.permissions = permissions;
        a.updatedAt = block.timestamp;
        emit AgentPermissionsUpdated(agentId, permissions);
    }

    /// @notice Suspend an agent (temporary). Agent owner or contract owner only.
    function suspendAgent(bytes32 agentId, string calldata reason) external {
        if (!agentExists[agentId]) revert AgentNotFound();
        Agent storage a = agents[agentId];
        if (msg.sender != a.agentOwner && msg.sender != owner) revert NotAgentOwner();
        if (a.status != AgentStatus.Active) revert AgentNotActive();
        a.status = AgentStatus.Suspended;
        a.updatedAt = block.timestamp;
        emit AgentSuspended(agentId, reason);
    }

    /// @notice Reactivate a suspended agent.
    function reactivateAgent(bytes32 agentId) external {
        if (!agentExists[agentId]) revert AgentNotFound();
        Agent storage a = agents[agentId];
        if (msg.sender != a.agentOwner && msg.sender != owner) revert NotAgentOwner();
        if (a.status != AgentStatus.Suspended) revert AgentNotActive();
        a.status = AgentStatus.Active;
        a.updatedAt = block.timestamp;
        emit AgentReactivated(agentId);
    }

    /// @notice Retire an agent permanently. Agent owner or contract owner only.
    function retireAgent(bytes32 agentId, string calldata reason) external {
        if (!agentExists[agentId]) revert AgentNotFound();
        Agent storage a = agents[agentId];
        if (msg.sender != a.agentOwner && msg.sender != owner) revert NotAgentOwner();
        a.status = AgentStatus.Retired;
        a.updatedAt = block.timestamp;
        emit AgentRetired(agentId, reason);
    }

    /// @notice Transfer ownership of an agent.
    function transferAgentOwner(bytes32 agentId, address newOwner) external {
        if (!agentExists[agentId]) revert AgentNotFound();
        Agent storage a = agents[agentId];
        if (msg.sender != a.agentOwner) revert NotAgentOwner();
        address previousOwner = a.agentOwner;
        a.agentOwner = newOwner;
        a.updatedAt = block.timestamp;
        emit AgentOwnerTransferred(agentId, previousOwner, newOwner);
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

    /// @notice Read an agent's full record.
    function getAgent(bytes32 agentId) external view returns (Agent memory) {
        if (!agentExists[agentId]) revert AgentNotFound();
        return agents[agentId];
    }

    /// @notice True when an agent exists, is Active, and holds a permission bit.
    function hasPermission(bytes32 agentId, uint256 permission) external view returns (bool) {
        if (!agentExists[agentId]) return false;
        Agent storage a = agents[agentId];
        return a.status == AgentStatus.Active && (a.permissions & permission) == permission;
    }

    /// @notice Number of agents ever registered.
    function agentCount() external view returns (uint256) {
        return agentIds.length;
    }
}
