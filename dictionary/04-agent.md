# 04 — Agent (XgoAIAgent)

- **Contract:** `XgoAIAgent`
- **File:** `contracts/04-XgoAIAgent.sol`
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real use. No deployment made.

## Purpose in plain English

A registry of AI agents — the programs that act on a user's behalf. Each
agent is registered with an id, an owner, a hash of its off-chain
capabilities list, and a **permission bitmask** saying what it is allowed to
do. Agents can be suspended (temporary), reactivated, or retired
(permanently). Other contracts and off-chain services can check an agent's
status and permissions before letting it act.

## Key terms defined

- **Agent id** — a bytes32 identifier for an agent.
- **Agent owner** — the address that registered the agent (or received its ownership). Only the agent owner (or the contract owner) may change it.
- **Capabilities hash** — the hash of an off-chain list describing what the agent can do. The list itself is never stored on-chain.
- **Permissions (bitmask)** — a number whose bits switch permissions on and off: bit 0 = read (`PERM_READ`, 1), bit 1 = write (`PERM_WRITE`, 2), bit 2 = spend (`PERM_SPEND`, 4), bit 3 = call external contracts (`PERM_EXTERNAL_CALL`, 8), bit 4 = manage other agents (`PERM_MANAGE_AGENTS`, 16). An agent with permissions `3` can read and write, but not spend.
- **Suspended** — temporarily stopped; a suspended agent can be reactivated.
- **Retired** — permanently stopped; a retired agent cannot be reactivated.

## Key functions

| Function | What it does |
|---|---|
| `registerAgent(agentId, capabilitiesHash, permissions)` | Register a new agent. The caller becomes the agent owner. |
| `setCapabilities(agentId, capabilitiesHash)` | Update an Active agent's capabilities hash. Agent owner or contract owner only. |
| `setPermissions(agentId, permissions)` | Update an Active agent's permission bitmask. Agent owner or contract owner only. |
| `suspendAgent(agentId, reason)` | Suspend an Active agent. Agent owner or contract owner only. |
| `reactivateAgent(agentId)` | Reactivate a Suspended agent. Agent owner or contract owner only. |
| `retireAgent(agentId, reason)` | Retire an agent permanently. Agent owner or contract owner only. |
| `transferAgentOwner(agentId, newOwner)` | Transfer an agent's ownership. Agent owner only. |
| `pause()` / `unpause()` | Owner only. Pauses new registrations and updates. |
| `transferOwnership(newOwner)` | Owner only. Transfers contract ownership. |
| `getAgent(agentId)` (view) | Returns the agent's full record. |
| `hasPermission(agentId, permission)` (view) | True when the agent exists, is Active, and holds that permission bit. |
| `agentCount()` (view) | Number of agents ever registered. |

## Key events

- `AgentRegistered(agentId, agentOwner, capabilitiesHash, permissions)`
- `AgentCapabilitiesUpdated(agentId, capabilitiesHash)`
- `AgentPermissionsUpdated(agentId, permissions)`
- `AgentSuspended(agentId, reason)`
- `AgentReactivated(agentId)`
- `AgentRetired(agentId, reason)`
- `AgentOwnerTransferred(agentId, previousOwner, newOwner)`
- `Paused(by)` / `Unpaused(by)` / `OwnershipTransferred(previousOwner, newOwner)`

## Key errors

`NotOwner`, `NotAgentOwner`, `PausedContract`, `AgentAlreadyExists`, `AgentNotFound`, `AgentNotActive`, `EmptyId`

## Inputs / outputs

- **In:** agent id, capabilities hash, permission bitmask.
- **Out:** the stored agent record; no funds move in this contract.

## Links to other contracts

- **03 — Inference (`XgoAIInference`)** — the inference calls an agent makes are logged there.
- **08 — Compute (`XgoAICompute`)** — an agent that needs compute can be the requester of a job there.
- **10 — Safety (`XgoAISafety`)** — a misbehaving agent's models can be suspended or banned there; the agent itself is suspended or retired here.
