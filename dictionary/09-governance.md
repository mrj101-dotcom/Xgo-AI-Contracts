# 09 — Governance (XgoAIGovernance)

- **Contract:** `XgoAIGovernance`
- **File:** `contracts/09-XgoAIGovernance.sol`
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real use. No deployment made.

## Purpose in plain English

Member governance for AI policy. Members propose changes, vote on them, and
the owner tallies and executes the ones that pass. Three kinds of proposal
are supported: changing a parameter, updating a policy, and approving a
model. Policy text and parameter details live off-chain and are referenced
here by hash or id — the contract records the decision, not the document.

## Key terms defined

- **Member** — an address allowed to propose and vote. The deployer is the first member; the owner adds and removes members.
- **Proposal** — a suggested change: title, kind, parameter hash, new value, target model id, proposer, votes, deadline, status.
- **Proposal kind** — `ParameterChange` (change a number, such as a fee or a limit), `PolicyUpdate` (change a policy, referenced by its hash), `ModelApproval` (approve a model, referenced by its `modelId`).
- **Voting period** — how long a proposal stays open for votes. Default: **3 days**.
- **Quorum** — the minimum total votes for a tally to count. Default: **3**.
- **Tally** — after the deadline, the owner counts the votes: a proposal passes when quorum is met and votes for outnumber votes against.
- **Statuses** — Open → Passed / Rejected → Executed (passed proposals only).

## Key functions

| Function | What it does |
|---|---|
| `addMember(member)` / `removeMember(member)` | Add or remove a governance member. Owner only. |
| `propose(title, kind, parameterHash, newValue, targetModelId)` | Create a proposal. Members only. Returns the proposal id. |
| `vote(proposalId, support)` | Vote on an Open proposal. Members only, one vote each, before the deadline. |
| `tally(proposalId)` | Tally a proposal after its voting period. Owner only. |
| `execute(proposalId)` | Mark a Passed proposal executed. Owner only. Execution only records the outcome on-chain; applying the change is an off-chain / owner action. |
| `pause()` / `unpause()` | Owner only. Pauses new proposals and votes. |
| `transferOwnership(newOwner)` | Owner only. Transfers contract ownership. |
| `getProposal(proposalId)` (view) | Returns the proposal's full record. |

## Key events

- `MemberAdded(member)` / `MemberRemoved(member)`
- `ProposalCreated(proposalId, proposer, kind, title, targetModelId)`
- `VoteCast(proposalId, voter, support)`
- `ProposalTallied(proposalId, passed, votesFor, votesAgainst)`
- `ProposalExecuted(proposalId, executedBy)`
- `Paused(by)` / `Unpaused(by)` / `OwnershipTransferred(previousOwner, newOwner)`

## Key errors

`NotOwner`, `NotMember`, `PausedContract`, `ProposalNotFound`, `AlreadyVoted`, `VotingClosed`, `VotingOpen`, `InvalidStatus`

## Inputs / outputs

- **In:** proposal title, kind, parameter hash, new value, target model id; votes.
- **Out:** the stored proposal record; no funds move in this contract.

## Links to other contracts

- **01 — Model Registry (`XgoAIModelRegistry`)** — a `ModelApproval` proposal here approves a model registered there.
- **06 — Audit (`XgoAIAudit`)** — audit findings can drive a policy-update proposal here.
- **10 — Safety (`XgoAISafety`)** — safety policy (risk thresholds, who may check) can be changed by a proposal here.
