# 02 — Data Licence (XgoAIDataLicence)

- **Contract:** `XgoAIDataLicence`
- **File:** `contracts/02-XgoAIDataLicence.sol`
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real use. No deployment made.

## Purpose in plain English

A licence to use a dataset for AI training. The licensor (the data owner)
creates a licence offer naming the dataset by its hash and the licence terms
by their hash, with a price and an expiry. A licensee accepts by paying the
demo price, which goes to the licensor. The licensor can revoke the licence
or extend its expiry. The dataset itself is never stored on-chain.

## Key terms defined

- **Licensor** — the address that created the licence (the data owner).
- **Licensee** — the address that accepted the licence by paying.
- **Data hash** — the hash of the off-chain dataset. It identifies the data without revealing it.
- **Terms hash** — the hash of the off-chain licence terms (what the data may be used for, for how long, and under what conditions).
- **Price** — a demo/testnet amount, paid in ETH when the licence is accepted. Overpayment is refunded.
- **Expiry** — the timestamp after which the licence is no longer valid. Set at creation as now + duration, and extendable by the licensor.
- **Revoked** — cancelled by the licensor. A revoked licence can never be used again, even before its expiry.

## Key functions

| Function | What it does |
|---|---|
| `createLicence(licenceId, dataHash, termsHash, price, duration)` | Create a licence offer. The caller becomes the licensor. Expiry is now + duration. |
| `acceptLicence(licenceId)` (payable) | Accept a licence by paying at least the price. Pays the licensor, refunds any overpayment, records the caller as licensee. Reverts if revoked, expired or already accepted. |
| `revokeLicence(licenceId, reason)` | Revoke a licence. Licensor only. |
| `extendLicence(licenceId, extraDuration)` | Extend a licence's expiry. Licensor only, before revocation. |
| `pause()` / `unpause()` | Owner only. Pauses licence creation and acceptance. |
| `transferOwnership(newOwner)` | Owner only. Transfers contract ownership. |
| `getLicence(licenceId)` (view) | Returns the licence's full record. |
| `isLicenceValid(licenceId)` (view) | True when the licence is accepted, unrevoked and unexpired. |

## Key events

- `LicenceCreated(licenceId, licensor, dataHash, termsHash, price, expiry)`
- `LicenceAccepted(licenceId, licensee, price)`
- `LicenceRevoked(licenceId, licensor, reason)`
- `LicenceExtended(licenceId, newExpiry)`
- `Paused(by)` / `Unpaused(by)` / `OwnershipTransferred(previousOwner, newOwner)`

## Key errors

`NotOwner`, `NotLicensor`, `PausedContract`, `LicenceAlreadyExists`, `LicenceNotFound`, `LicenceAlreadyRevoked`, `LicenceExpired`, `LicenceAlreadyAccepted`, `LicenceNotAccepted`, `InsufficientPayment`, `EmptyId`

## Inputs / outputs

- **In:** licence id, data hash, terms hash, price, duration; ETH sent with `acceptLicence()`.
- **Out:** the demo price paid to the licensor on acceptance; any overpayment refunded to the licensee.

## Links to other contracts

- **01 — Model Registry (`XgoAIModelRegistry`)** records the licence terms hash of each registered model; a model's training data licence lives here.
- **05 — Royalty (`XgoAIRoyalty`)** can pay data creators a share of a model's income — the licensor here is a natural royalty recipient there.
- **07 — Marketplace (`XgoAIMarketplace`)** sells access to models; a buyer of a model trained on licensed data may need a licence from this contract too.
