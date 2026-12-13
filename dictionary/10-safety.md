# 10 — Safety (XgoAISafety)

- **Contract:** `XgoAISafety`
- **File:** `contracts/10-XgoAISafety.sol`
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real use. No deployment made.

## Purpose in plain English

The safety net for AI models. The owner sets a **risk level** per model and
authorises **checkers** who record safety-check results (by hash — the check
report itself stays off-chain). Anyone can report a safety **incident** (by
hash, with a severity). A failed check or a reported incident moves the model
to UnderReview. The owner can then suspend the model (temporary), ban it
(permanent record), or clear it back to normal. A ban or suspension is a
recorded on-chain status that other contracts and off-chain services are
expected to check — this contract alone cannot stop an off-chain model from
running.

## Key terms defined

- **Risk level** — how risky a model is rated: Low, Medium, High or Critical. Set by the owner.
- **Safety check** — one recorded check of a model: check hash, passed or failed, checker, timestamp. A failed check moves the model to UnderReview.
- **Checker** — an address authorised by the owner to record safety checks.
- **Incident** — a reported safety problem: incident id, model id, incident hash, severity (0–255), reporter, resolved flag. Anyone may report; reporting moves the model to UnderReview.
- **Safety statuses** — Clear (normal), UnderReview (a failed check or open incident), Suspended (temporarily stopped by the owner), Banned (permanently stopped by the owner; only `clearModel` lifts it, as a deliberate owner decision).

## Key functions

| Function | What it does |
|---|---|
| `setRiskLevel(modelId, level)` | Set a model's risk level. Owner only. |
| `setChecker(checker, allowed)` | Authorise or remove a safety checker. Owner only. |
| `recordSafetyCheck(modelId, checkHash, passed)` | Record a safety check result. Checkers (or the owner) only. A failed check moves the model to UnderReview. |
| `reportIncident(incidentId, modelId, incidentHash, severity)` | Report a safety incident. Anyone may report. Moves the model to UnderReview. |
| `resolveIncident(incidentId)` | Mark an incident resolved. Owner only. |
| `suspendModel(modelId, reason)` | Suspend a model (temporary). Owner only. |
| `banModel(modelId, reason)` | Ban a model (permanent record). Owner only. |
| `clearModel(modelId, note)` | Clear a model back to Clear. Owner only. |
| `pause()` / `unpause()` | Owner only. Pauses new checks and incident reports. |
| `transferOwnership(newOwner)` | Owner only. Transfers contract ownership. |
| `isModelClear(modelId)` (view) | True when a model is Clear. |
| `getSafetyCheck(modelId, index)` (view) | One safety check for a model, by index. |
| `getIncident(incidentId)` (view) | Returns an incident's full record. |

## Key events

- `RiskLevelSet(modelId, level)`
- `CheckerSet(checker, isChecker)`
- `SafetyCheckRecorded(modelId, checkHash, passed, checker)`
- `IncidentReported(incidentId, modelId, incidentHash, severity, reporter)`
- `IncidentResolved(incidentId, modelId)`
- `ModelSuspended(modelId, reason)`
- `ModelBanned(modelId, reason)`
- `ModelCleared(modelId, note)`
- `Paused(by)` / `Unpaused(by)` / `OwnershipTransferred(previousOwner, newOwner)`

## Key errors

`NotOwner`, `NotChecker`, `PausedContract`, `IncidentAlreadyExists`, `IncidentNotFound`, `IncidentAlreadyResolved`, `ModelBannedAlready`, `EmptyId`

## Inputs / outputs

- **In:** model id, risk level, check hash, incident hash, severity.
- **Out:** the stored check / incident / status records; no funds move in this contract.

## Links to other contracts

- **01 — Model Registry (`XgoAIModelRegistry`)** — the `modelId` whose safety is tracked here is registered there.
- **06 — Audit (`XgoAIAudit`)** — a flagged audit decision can lead to an incident report or a suspension here.
- **07 — Marketplace (`XgoAIMarketplace`)** — a banned or suspended model should not be listed; buyers and sellers are expected to check `isModelClear()` before trading.
- **09 — Governance (`XgoAIGovernance`)** — safety policy (risk thresholds, who may check) can be changed by a proposal there.
