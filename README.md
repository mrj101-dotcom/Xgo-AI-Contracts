© 2026 Joel Garland / Xgo — All rights reserved. Do not copy, redistribute or use commercially without permission.

# Xgo AI Contracts — Separate Set

A complete, separate set of **10 original Xgo AI smart contracts**, covering the
full lifecycle of AI models, data, agents, inference, royalties, audits,
marketplaces, compute, governance and safety — all in one suite, kept apart
from the plasma, government, banking and mega-data suites.

**Original Xgo code only. UNAUDITED / EDUCATIONAL ONLY.**
Test on a testnet before any real use. No security or audit claims. No
deployment has been made. No AI inference is executed on-chain — inference is
recorded/logged, not run, by these contracts.

## Contracts

| # | File | Contract | What it does |
|---|------|----------|--------------|
| 1 | `contracts/01-XgoAIModelRegistry.sol` | `XgoAIModelRegistry` | Register AI models — version, content hash, owner, status, deprecation |
| 2 | `contracts/02-XgoAIDataLicence.sol` | `XgoAIDataLicence` | Data licences for AI training — licensor, terms hash, price, expiry, revocation |
| 3 | `contracts/03-XgoAIInference.sol` | `XgoAIInference` | Inference records — model, input hash, output hash, cost, timestamp, verifiable log |
| 4 | `contracts/04-XgoAIAgent.sol` | `XgoAIAgent` | AI agent registry — agent id, owner, capabilities, permissions, status |
| 5 | `contracts/05-XgoAIRoyalty.sol` | `XgoAIRoyalty` | Royalties for model/data creators — splits, payments recorded, claims |
| 6 | `contracts/06-XgoAIAudit.sol` | `XgoAIAudit` | AI audit log — decisions, input/output hashes, human review, appeals |
| 7 | `contracts/07-XgoAIMarketplace.sol` | `XgoAIMarketplace` | AI model/service marketplace — listings, purchase, access grant (demo prices) |
| 8 | `contracts/08-XgoAICompute.sol` | `XgoAICompute` | Compute jobs — job id, provider, resources, status, completion proof hash |
| 9 | `contracts/09-XgoAIGovernance.sol` | `XgoAIGovernance` | AI governance — proposals, voting, policy updates, model approval |
| 10 | `contracts/10-XgoAISafety.sol` | `XgoAISafety` | Safety — model risk levels, safety checks, incident reports, bans/suspensions |

## How they fit together

- `XgoAIModelRegistry` is the directory of models — every other contract
  refers to a model by its `modelId` (a bytes32 id) and its content hash.
- `XgoAIDataLicence` licences the datasets a model trains on; a licence is
  identified by its data hash and terms hash, never by the data itself.
- `XgoAIInference` is the verifiable log: each inference call is recorded as
  input hash → output hash, with cost and timestamp, so anyone can re-derive
  the hashes off-chain and check the log. No model runs on-chain.
- `XgoAIAgent` registers the agents that call models, with a capabilities hash
  and a permission bitmask (read / write / spend / external call / manage agents).
- `XgoAIRoyalty` splits demo payments for a model between its creators in
  basis points (10,000 = 100%) and lets each recipient claim what they accrued.
- `XgoAIAudit` logs AI decisions (hashes only) and runs them through human
  review, with appeals resolved by the contract owner.
- `XgoAIMarketplace` sells access to models/services: buy a listing (demo
  price) and the purchase is recorded as an access grant the seller's
  off-chain service can check.
- `XgoAICompute` tracks off-chain compute jobs — requester posts a job with a
  resources hash, a provider accepts, completes it with a proof hash, or the
  job is cancelled / disputed and resolved by the owner.
- `XgoAIGovernance` lets members propose parameter changes, policy updates and
  model approvals, vote for 3 days, and tally (quorum 3, majority wins) before
  the owner executes a passed proposal.
- `XgoAISafety` is the safety net: risk levels per model, recorded safety
  checks by authorised checkers, incident reports from anyone, and suspension
  or ban of a model that fails safety requirements. A ban is a recorded status
  other contracts and off-chain services are expected to check — it cannot by
  itself stop an off-chain model from running.

## Rules every contract follows

- Solidity `^0.8.20`, compiled with solc 0.8.26 (see `COMPILE-REPORT.md`).
- NatSpec on every contract and function.
- An event for every state change.
- Access control on every state-changing function that needs it (owner,
  model/agent licensor/seller, reviewer, checker, member, or the record's owner).
- Pausable where sensible (all ten contracts can pause new work; claims and
  dispute resolution keep working where noted in the code).
- **No real personal data on-chain** — hashes and ids only. Prompts, outputs,
  datasets, model weights, policy text and incident details all live off-chain.
- **No real funds** — payments in the licence, marketplace and royalty
  contracts are demo/testnet amounts only, with overpayment refunded.
- **No claims of real AI inference on-chain** — inference is recorded/logged,
  not executed on-chain.

## Limits

- Educational sample contracts only — not audited, not production AI infrastructure.
- Nothing here is deployed, and nothing here moves real funds.
- Use on a testnet first, get an independent audit before any real use.
- Not published to GitHub or Gumroad in this run.

## Contribute

Want to help add to this project? See [CONTRIBUTING.md](CONTRIBUTING.md). Contributions are welcome via pull request and are licensed to Joel Garland / Xgo — see CONTRIBUTING.md for details.
