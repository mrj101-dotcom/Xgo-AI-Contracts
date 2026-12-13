# 01 — Model Registry (XgoAIModelRegistry)

- **Contract:** `XgoAIModelRegistry`
- **File:** `contracts/01-XgoAIModelRegistry.sol`
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real use. No deployment made.

## Purpose in plain English

The directory of AI models. Each model is registered once with a name, a
version, a **content hash** (a fingerprint of the model files, kept off-chain)
and a licence-terms hash, plus who owns it and whether it is Active,
Deprecated or Withdrawn. Model weights and personal data are never stored
on-chain — only hashes and ids.

## Key terms defined

- **Model id** — a bytes32 identifier for a model (for example the keccak256 hash of its name). Every other contract in this suite refers to a model by this id.
- **Model hash** — the hash of the model's off-chain files. If the files change, the hash changes, so a new version can be proven to match (or not match) what was registered.
- **Licence terms hash** — the hash of the off-chain licence terms the model is released under.
- **Model owner** — the address that registered the model (or the address ownership was transferred to). Only the model owner (or the contract owner) may update, deprecate or withdraw it.
- **Deprecated** — still readable in the registry, but no longer recommended for use.
- **Withdrawn** — removed from active use entirely; the record stays readable for history.

## Key functions

| Function | What it does |
|---|---|
| `registerModel(modelId, name, version, modelHash, licenceTermsHash)` | Register a new model. The caller becomes the model owner. Reverts if the id is empty or already registered. |
| `updateModel(modelId, version, modelHash)` | Update the version and hash of an Active model. Model owner or contract owner only. |
| `deprecateModel(modelId, reason)` | Mark an Active model Deprecated. Model owner or contract owner only. |
| `withdrawModel(modelId, reason)` | Mark a model Withdrawn. Model owner or contract owner only. |
| `transferModelOwner(modelId, newOwner)` | Transfer a model's ownership. Model owner only. |
| `pause()` / `unpause()` | Owner only. Pauses new registrations and updates. |
| `transferOwnership(newOwner)` | Owner only. Transfers contract ownership. |
| `getModel(modelId)` (view) | Returns the model's full record. |
| `isActiveModel(modelId)` (view) | True when the model exists and is Active. |
| `modelCount()` (view) | Number of models ever registered. |

## Key events

- `ModelRegistered(modelId, name, version, modelHash, modelOwner)`
- `ModelUpdated(modelId, version, modelHash)`
- `ModelDeprecated(modelId, reason)`
- `ModelWithdrawn(modelId, reason)`
- `ModelOwnerTransferred(modelId, previousOwner, newOwner)`
- `Paused(by)` / `Unpaused(by)` / `OwnershipTransferred(previousOwner, newOwner)`

## Key errors

`NotOwner`, `NotModelOwner`, `PausedContract`, `ModelAlreadyExists`, `ModelNotFound`, `ModelNotActive`, `EmptyId`

## Inputs / outputs

- **In:** model id, name, version string, model hash, licence terms hash.
- **Out:** the stored model record; no funds move in this contract.

## Links to other contracts

- **03 — Inference (`XgoAIInference`)** logs inference calls against a `modelId` from this registry.
- **07 — Marketplace (`XgoAIMarketplace`)** lists models by `modelId` for sale.
- **09 — Governance (`XgoAIGovernance`)** can approve a model (`ModelApproval` proposals) by its `modelId`.
- **10 — Safety (`XgoAISafety`)** sets risk levels and bans/suspensions by `modelId`.
