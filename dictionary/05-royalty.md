# 05 — Royalty (XgoAIRoyalty)

- **Contract:** `XgoAIRoyalty`
- **File:** `contracts/05-XgoAIRoyalty.sol`
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real use. No deployment made.

## Purpose in plain English

Royalties for the people who created an AI model or supplied its training
data. For each model, the owner registers **splits** — who gets what share,
in basis points. When a demo payment arrives for that model, each recipient's
share is added to their accrued balance, and any recipient can claim (withdraw)
what they are owed at any time.

## Key terms defined

- **Split** — one recipient's share of a model's payments, as a basis-points figure.
- **Basis points** — how shares are measured: 10,000 basis points = 100%. So 2,500 basis points = 25%. The total of all active splits for one model must never exceed 10,000.
- **Accrued** — the amount a recipient has earned but not yet claimed.
- **Claimed** — the total a recipient has withdrawn so far.
- **Total received** — the total demo payments recorded for one model.

## Key functions

| Function | What it does |
|---|---|
| `registerSplit(modelId, recipient, basisPoints)` | Register a royalty split for a model. Owner only. Reverts if the recipient already has an active split or the total would exceed 10,000 basis points. |
| `removeSplit(modelId, recipient)` | Deactivate a split. Owner only. Accrued amounts already earned are not removed. |
| `recordPayment(modelId)` (payable) | Record a demo payment for a model and accrue each active recipient's share. |
| `claim()` | Withdraw the caller's full accrued balance. Reverts if there is nothing to claim. |
| `pause()` / `unpause()` | Owner only. Pauses new splits and payments; claims still work while paused. |
| `transferOwnership(newOwner)` | Owner only. Transfers contract ownership. |
| `splitCount(modelId)` (view) | Number of splits registered for a model (including inactive). |
| `totalSplitBasisPoints(modelId)` (view) | Total active basis points for a model. |

## Key events

- `SplitRegistered(modelId, recipient, basisPoints)`
- `SplitRemoved(modelId, recipient)`
- `PaymentRecorded(modelId, payer, amount)`
- `RoyaltyClaimed(recipient, amount)`
- `Paused(by)` / `Unpaused(by)` / `OwnershipTransferred(previousOwner, newOwner)`

## Key errors

`NotOwner`, `PausedContract`, `InvalidBasisPoints`, `TotalSplitsExceeded`, `SplitNotFound`, `SplitAlreadyExists`, `NoRoyaltiesToClaim`, `EmptyModelId`

## Inputs / outputs

- **In:** model id, recipient address, basis points; ETH sent with `recordPayment()`.
- **Out:** ETH paid to a recipient on `claim()`.

## Links to other contracts

- **01 — Model Registry (`XgoAIModelRegistry`)** — the `modelId` each split belongs to comes from the registry; the model owner is a natural royalty recipient.
- **02 — Data Licence (`XgoAIDataLicence`)** — data licensors are natural royalty recipients for models trained on their data.
- **03 — Inference (`XgoAIInference`)** — inference usage logged there is what royalty payments here are based on.
- **07 — Marketplace (`XgoAIMarketplace`)** — marketplace sales of a model can be routed through `recordPayment()` so creators get their share.
