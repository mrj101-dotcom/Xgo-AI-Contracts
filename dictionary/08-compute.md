# 08 — Compute (XgoAICompute)

- **Contract:** `XgoAICompute`
- **File:** `contracts/08-XgoAICompute.sol`
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real use. No deployment made.

## Purpose in plain English

A job board for off-chain AI compute. A requester posts a job with a
resources hash (a fingerprint of the off-chain spec: GPU type, memory,
duration) and a price. A provider accepts the job, runs it off-chain, and
completes it by recording a **completion proof hash** — a hash of the
off-chain result, not the result itself. Jobs can be cancelled, disputed by
either side, and the owner resolves disputes. The compute itself never runs
on-chain.

## Key terms defined

- **Job** — one unit of compute work: job id, requester, provider, resources hash, price, status, completion proof hash.
- **Resources hash** — the hash of the off-chain compute spec (what hardware and how much time the job needs).
- **Completion proof hash** — the hash of the off-chain result, recorded when the provider finishes. Anyone with the result can re-derive the hash and check it.
- **Provider** — the address that accepted the job and runs it.
- **Statuses** — Open → Accepted → Completed / Cancelled, or Disputed → Completed / Cancelled (after the owner resolves the dispute).

## Key functions

| Function | What it does |
|---|---|
| `submitJob(jobId, resourcesHash, price)` | Post a compute job. The caller becomes the requester. |
| `acceptJob(jobId)` | Accept an Open job. The caller becomes the provider. |
| `completeJob(jobId, completionProofHash)` | Mark an Accepted job complete with a proof hash. Provider only. |
| `cancelJob(jobId, reason)` | Cancel an Open job (requester) or an Accepted job (requester or provider). |
| `disputeJob(jobId, reason)` | Dispute an Accepted or Completed job. Requester or provider only. |
| `resolveDispute(jobId, completed, note)` | Resolve a dispute. Owner only; completed = the job stands as Completed, otherwise it is Cancelled. |
| `pause()` / `unpause()` | Owner only. Pauses new jobs and acceptances. |
| `transferOwnership(newOwner)` | Owner only. Transfers contract ownership. |
| `getJob(jobId)` (view) | Returns the job's full record. |

## Key events

- `JobSubmitted(jobId, requester, resourcesHash, price)`
- `JobAccepted(jobId, provider)`
- `JobCompleted(jobId, provider, completionProofHash)`
- `JobCancelled(jobId, cancelledBy, reason)`
- `JobDisputed(jobId, disputedBy, reason)`
- `DisputeResolved(jobId, completed, note)`
- `Paused(by)` / `Unpaused(by)` / `OwnershipTransferred(previousOwner, newOwner)`

## Key errors

`NotOwner`, `NotRequester`, `NotProvider`, `PausedContract`, `JobAlreadyExists`, `JobNotFound`, `InvalidStatus`, `EmptyId`

## Inputs / outputs

- **In:** job id, resources hash, price, completion proof hash.
- **Out:** the stored job record; no funds move in this contract (the price is a recorded demo figure, not an escrow).

## Links to other contracts

- **03 — Inference (`XgoAIInference`)** — inference work done on a completed compute job is logged there.
- **04 — Agent (`XgoAIAgent`)** — an agent that needs compute can be the requester of a job here.
- **06 — Audit (`XgoAIAudit`)** — a disputed job's outcome can be audited there.
- **09 — Governance (`XgoAIGovernance`)** — compute pricing or provider policy can be changed by a proposal there.
