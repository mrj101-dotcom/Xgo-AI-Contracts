# AI Contracts Dictionary — Index

One file per contract, plus one A–Z glossary. All contracts are original Xgo
code, **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real
use. No deployment made.

Contract files live in `~/workspace/ai-contracts-xgo/contracts/`.

## The dictionary

| File | Contract | One-line summary |
|---|---|---|
| [01-model-registry.md](01-model-registry.md) | `XgoAIModelRegistry` | The directory of AI models — version, content hash, owner, status, deprecation. |
| [02-data-licence.md](02-data-licence.md) | `XgoAIDataLicence` | Licences to use a dataset for AI training — licensor, terms hash, price, expiry, revocation. |
| [03-inference.md](03-inference.md) | `XgoAIInference` | Verifiable log of inference calls — model, input hash, output hash, cost, timestamp. Inference is recorded, never executed on-chain. |
| [04-agent.md](04-agent.md) | `XgoAIAgent` | Registry of AI agents — agent id, owner, capabilities hash, permission bitmask, status. |
| [05-royalty.md](05-royalty.md) | `XgoAIRoyalty` | Royalties for model/data creators — basis-point splits, payments recorded, claims. |
| [06-audit.md](06-audit.md) | `XgoAIAudit` | Audit log for AI decisions — input/output hashes, human review, appeals. |
| [07-marketplace.md](07-marketplace.md) | `XgoAIMarketplace` | Marketplace for AI models/services — listings, purchase, access grant (demo prices). |
| [08-compute.md](08-compute.md) | `XgoAICompute` | Compute jobs — job id, provider, resources hash, status, completion proof hash. |
| [09-governance.md](09-governance.md) | `XgoAIGovernance` | Member governance — proposals, voting, policy updates, model approval. |
| [10-safety.md](10-safety.md) | `XgoAISafety` | Safety — model risk levels, safety checks, incident reports, bans/suspensions. |
| [glossary-a-z.md](glossary-a-z.md) | — | Plain-English A–Z definitions for every term used in the contracts. |
