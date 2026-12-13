# 07 — Marketplace (XgoAIMarketplace)

- **Contract:** `XgoAIMarketplace`
- **File:** `contracts/07-XgoAIMarketplace.sol`
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real use. No deployment made.

## Purpose in plain English

A marketplace for AI models and services. A seller lists a model by its id
with a demo price and an access-terms hash. A buyer purchases the listing by
paying the price, which goes to the seller, and the purchase is recorded as
an **access grant** the seller's off-chain service can check before serving
the buyer. The seller can also grant access for free (for example a trial)
or revoke a buyer's access, and can close a listing so it can no longer be
bought. The model or service itself is delivered off-chain — it is not
executed by this contract.

## Key terms defined

- **Listing** — one model/service for sale: listing id, model id, seller, price, access-terms hash, active flag.
- **Access terms hash** — the hash of the off-chain terms of access (what the buyer may use, for how long, and under what conditions).
- **Access grant** — the on-chain record (`hasAccess`) that a buyer may use a listing. Buying grants it automatically; the seller can also grant or revoke it directly.
- **Purchase count** — how many times a listing has been bought.
- **Price** — a demo/testnet amount. Overpayment on purchase is refunded.

## Key functions

| Function | What it does |
|---|---|
| `createListing(listingId, modelId, price, accessTermsHash)` | Create a listing. The caller becomes the seller. |
| `purchaseListing(listingId)` (payable) | Buy a listing: pays the demo price to the seller, refunds any overpayment, grants the buyer access and counts the purchase. |
| `grantAccess(listingId, buyer)` | Grant access without a purchase (for example a free trial). Seller only, listing must be active. |
| `revokeAccess(listingId, buyer)` | Revoke a buyer's access. Seller only. |
| `closeListing(listingId)` | Close a listing so it can no longer be bought. Seller only. Existing access grants are not removed by closing. |
| `pause()` / `unpause()` | Owner only. Pauses new listings and purchases. |
| `transferOwnership(newOwner)` | Owner only. Transfers contract ownership. |
| `getListing(listingId)` (view) | Returns the listing's full record. |

## Key events

- `ListingCreated(listingId, modelId, seller, price, accessTermsHash)`
- `ListingPurchased(listingId, buyer, price)`
- `AccessGranted(listingId, buyer, grantedBy)`
- `AccessRevoked(listingId, buyer, revokedBy)`
- `ListingClosed(listingId, seller)`
- `Paused(by)` / `Unpaused(by)` / `OwnershipTransferred(previousOwner, newOwner)`

## Key errors

`NotOwner`, `NotSeller`, `PausedContract`, `ListingAlreadyExists`, `ListingNotFound`, `ListingNotActive`, `InsufficientPayment`, `NoAccess`, `EmptyId`

## Inputs / outputs

- **In:** listing id, model id, price, access-terms hash; ETH sent with `purchaseListing()`.
- **Out:** the demo price paid to the seller on purchase; any overpayment refunded to the buyer.

## Links to other contracts

- **01 — Model Registry (`XgoAIModelRegistry`)** — the `modelId` in a listing comes from the registry.
- **02 — Data Licence (`XgoAIDataLicence`)** — a model sold here may have been trained on data licensed there.
- **05 — Royalty (`XgoAIRoyalty`)** — a marketplace sale can be routed through `recordPayment()` so creators get their royalty share.
- **10 — Safety (`XgoAISafety`)** — a banned or suspended model should not be listed; sellers and buyers are expected to check its safety status.
