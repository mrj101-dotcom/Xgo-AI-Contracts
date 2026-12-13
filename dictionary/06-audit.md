# 06 — Audit (XgoAIAudit)

- **Contract:** `XgoAIAudit`
- **File:** `contracts/06-XgoAIAudit.sol`
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real use. No deployment made.

## Purpose in plain English

An audit log for AI decisions, with human review and appeals. A decision is
logged with the hashes of its inputs, outputs and the decision itself — the
contents stay off-chain. A human reviewer can then approve or flag it, and
the person who logged it can appeal a review they disagree with; the contract
owner resolves the appeal. The contract never re-runs the AI decision — it
only records the paper trail.

## Key terms defined

- **Decision** — one AI output that is being audited, identified by a decision id and its decision hash.
- **Decision hash** — the hash of the off-chain decision record.
- **Reviewer** — a human authorised by the owner to review decisions.
- **Review note** — a short text note attached to a review or an appeal resolution.
- **Appeal** — a challenge to a review, filed by the original submitter. An appeal is resolved by the owner: upheld means the review stands, not upheld means the decision is flagged.
- **Statuses** — Logged → UnderReview → Approved / Flagged → Appealed → Resolved (Approved if the appeal is upheld, Flagged if it is not).

## Key functions

| Function | What it does |
|---|---|
| `logDecision(decisionId, modelId, inputHash, outputHash, decisionHash)` | Log one AI decision (hashes only). Anyone may log. |
| `setReviewer(reviewer, allowed)` | Authorise or remove a human reviewer. Owner only. |
| `requestReview(decisionId)` | Move a Logged decision into UnderReview. |
| `submitReview(decisionId, approved, note)` | Submit a human review. Reviewers only; only for decisions UnderReview. Approved → Approved, not approved → Flagged. |
| `appealDecision(decisionId, reason)` | Appeal a Flagged or Approved decision. The original submitter only. |
| `resolveAppeal(decisionId, upheld, note)` | Resolve an appeal. Owner only; upheld → Approved, not upheld → Flagged. |
| `pause()` / `unpause()` | Owner only. Pauses new logs and review requests. |
| `transferOwnership(newOwner)` | Owner only. Transfers contract ownership. |
| `getDecision(decisionId)` (view) | Returns the decision's full record. |

## Key events

- `DecisionLogged(decisionId, modelId, inputHash, outputHash, decisionHash, submittedBy)`
- `ReviewerSet(reviewer, isReviewer)`
- `ReviewRequested(decisionId, requestedBy)`
- `ReviewSubmitted(decisionId, reviewer, approved, note)`
- `AppealFiled(decisionId, appealedBy, reason)`
- `AppealResolved(decisionId, upheld, note)`
- `Paused(by)` / `Unpaused(by)` / `OwnershipTransferred(previousOwner, newOwner)`

## Key errors

`NotOwner`, `NotReviewer`, `PausedContract`, `DecisionAlreadyExists`, `DecisionNotFound`, `InvalidStatus`, `EmptyId`

## Inputs / outputs

- **In:** decision id, model id, input/output/decision hashes, review notes.
- **Out:** the stored decision record; no funds move in this contract.

## Links to other contracts

- **03 — Inference (`XgoAIInference`)** — an inference record there (same input/output hashes) is the natural subject of an audit decision here.
- **09 — Governance (`XgoAIGovernance`)** — audit findings can drive a policy-update proposal there.
- **10 — Safety (`XgoAISafety`)** — a flagged audit decision can lead to an incident report or a suspension there.
