# AI Contracts Glossary A–Z

Plain-English definitions for beginners. Every term here is used in the Xgo
AI contracts (see the per-contract files in this folder). All contracts are
original Xgo code, **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before
any real use.

## A

- **Access grant** — the on-chain record (`hasAccess`) that a buyer may use a marketplace listing (07 — Marketplace). Buying grants it automatically; the seller can also grant or revoke it directly.
- **Access terms hash** — the hash of the off-chain terms of access for a marketplace listing (07 — Marketplace).
- **Accrued** — the royalties a recipient has earned but not yet claimed (05 — Royalty).
- **Agent** — an AI program that acts on a user's behalf, registered with an id, an owner, a capabilities hash and a permission bitmask (04 — Agent).
- **Agent id** — a bytes32 identifier for an agent (04 — Agent).
- **Agent owner** — the address that registered an agent (04 — Agent).
- **Appeal** — a challenge to an audit review, filed by the original submitter (06 — Audit). The owner resolves it: upheld means the review stands, not upheld means the decision is flagged.
- **Audit** — the human review of a logged AI decision, with appeals (06 — Audit).

## B

- **Ban** — a permanent recorded safety status for a model (10 — Safety). Only the owner can lift it, by clearing the model.
- **Basis points** — how royalty shares are measured: 10,000 basis points = 100%. So 2,500 basis points = 25% (05 — Royalty). The total of all active splits for one model must never exceed 10,000.
- **Bitmask** — a number whose bits switch permissions on and off (04 — Agent). See **Permissions**.

## C

- **Capabilities hash** — the hash of an off-chain list describing what an AI agent can do (04 — Agent). The list itself is never stored on-chain.
- **Checker** — an address authorised by the owner to record safety checks (10 — Safety).
- **Claim** — a royalty recipient withdrawing their accrued balance (05 — Royalty). Each claim pays out the caller's full accrued amount.
- **Completion proof hash** — the hash of an off-chain compute result, recorded when a provider finishes a job (08 — Compute). Anyone with the result can re-derive the hash and check it.
- **Compute job** — one unit of off-chain AI compute work: job id, requester, provider, resources hash, price, status, completion proof hash (08 — Compute).
- **Cost** — the recorded cost of one inference call (03 — Inference).

## D

- **Data hash** — the hash of an off-chain dataset (02 — Data Licence). It identifies the data without revealing it.
- **Data licence** — permission to use a dataset for AI training, with a licensor, terms hash, price, expiry and revocation (02 — Data Licence).
- **Decision** — one AI output being audited, identified by a decision id and its decision hash (06 — Audit).
- **Decision hash** — the hash of the off-chain decision record (06 — Audit).
- **Deprecated** — a model still readable in the registry, but no longer recommended for use (01 — Model Registry).
- **Dispute** — a formal objection to a compute job, raised by the requester or provider and resolved by the owner (08 — Compute).

## E

- **Expiry** — the timestamp after which a data licence is no longer valid (02 — Data Licence). Set at creation as now + duration, and extendable by the licensor.

## F

- **Failed check** — a safety check whose result was "not passed" (10 — Safety). A failed check moves the model to UnderReview.

## G

- **Governance** — member voting on AI policy: proposals, votes, tally, execution (09 — Governance).

## H

- **Hash** — a short fingerprint of off-chain content (a model, a dataset, a prompt, a policy). The content stays off-chain; only its hash is stored on-chain, so nothing personal or bulky is recorded.

## I

- **Incident** — a reported safety problem for a model: incident id, model id, incident hash, severity, reporter, resolved flag (10 — Safety). Anyone may report.
- **Inference** — one call to an AI model: an input goes in, an output comes out (03 — Inference). Inference is recorded/logged on-chain, never executed on-chain.
- **Inference id** — a running number (0, 1, 2, …) assigned to each logged inference call in order (03 — Inference).
- **Input hash / output hash** — hashes of the off-chain prompt and the off-chain result of an inference call (03 — Inference).

## J

- **Job** — see **Compute job**.

## L

- **Licence** — see **Data licence**.
- **Licensee** — the address that accepted a data licence by paying (02 — Data Licence).
- **Licensor** — the address that created a data licence (the data owner) (02 — Data Licence).
- **Listing** — one AI model/service for sale on the marketplace: listing id, model id, seller, price, access-terms hash, active flag (07 — Marketplace).

## M

- **Marketplace** — where AI models and services are listed, bought and granted access (07 — Marketplace). Demo prices only.
- **Member** — an address allowed to propose and vote in governance (09 — Governance). The deployer is the first member.
- **Model** — an AI model, registered with a name, version, content hash, owner and status (01 — Model Registry).
- **Model hash** — the hash of a model's off-chain files (01 — Model Registry). If the files change, the hash changes.
- **Model id** — a bytes32 identifier for a model (01 — Model Registry). Every other contract in this suite refers to a model by this id.
- **Model owner** — the address that registered a model (01 — Model Registry).

## P

- **Paused** — a contract state in which new work (registrations, licences, listings, jobs, proposals) is stopped until the owner unpauses. All ten contracts are pausable.
- **Permissions** — what an agent is allowed to do, as a bitmask (04 — Agent): read (1), write (2), spend (4), call external contracts (8), manage other agents (16).
- **Policy update** — a governance proposal kind that changes an AI policy, referenced by its hash (09 — Governance).
- **Price** — a demo/testnet amount in the data licence (02 — Data Licence) and marketplace (07 — Marketplace) contracts, and a recorded demo figure in compute jobs (08 — Compute). Overpayment on licence acceptance or marketplace purchase is refunded.
- **Proposal** — a suggested governance change: title, kind, parameter hash, new value, target model id, proposer, votes, deadline, status (09 — Governance).
- **Proposal kind** — the type of a governance proposal: ParameterChange, PolicyUpdate or ModelApproval (09 — Governance).
- **Provider** — the address that accepted a compute job and runs it off-chain (08 — Compute).
- **Purchase** — buying a marketplace listing, which pays the seller and grants the buyer access (07 — Marketplace).

## Q

- **Quorum** — the minimum total votes for a governance tally to count. Default: **3** (09 — Governance).

## R

- **Requester** — the address that recorded an inference (03 — Inference), or the address that posted a compute job (08 — Compute).
- **Resources hash** — the hash of the off-chain compute spec for a job: what hardware and how much time it needs (08 — Compute).
- **Retired** — an agent permanently stopped (04 — Agent). A retired agent cannot be reactivated.
- **Review note** — a short text note attached to an audit review or an appeal resolution (06 — Audit).
- **Reviewer** — a human authorised by the owner to review audit decisions (06 — Audit).
- **Revoked** — a data licence cancelled by its licensor (02 — Data Licence), or a marketplace access grant removed by its seller (07 — Marketplace). A revoked licence can never be used again.
- **Risk level** — how risky a model is rated: Low, Medium, High or Critical (10 — Safety). Set by the owner.
- **Royalty** — a share of a model's payments owed to a creator, measured in basis points (05 — Royalty).

## S

- **Safety check** — one recorded check of a model: check hash, passed or failed, checker, timestamp (10 — Safety).
- **Safety status** — a model's safety state (10 — Safety): Clear, UnderReview, Suspended or Banned.
- **Seller** — the address that created a marketplace listing (07 — Marketplace).
- **Severity** — how serious a reported safety incident is, as a number from 0 to 255 (10 — Safety).
- **Split** — one recipient's share of a model's royalty payments, as a basis-points figure (05 — Royalty).
- **Suspended** — temporarily stopped: an agent (04 — Agent) or a model (10 — Safety). Both can be reactivated or cleared by their owner.
- **Status** — the current state of a model (Active / Deprecated / Withdrawn), an agent (Active / Suspended / Retired), a job (Open / Accepted / Completed / Cancelled / Disputed), a proposal (Open / Passed / Rejected / Executed) or an audit decision (Logged / UnderReview / Approved / Flagged / Appealed / Resolved).

## T

- **Tally** — counting the votes on a governance proposal after its voting period (09 — Governance). A proposal passes when quorum is met and votes for outnumber votes against.
- **Terms hash** — the hash of the off-chain licence terms for a dataset (02 — Data Licence) or of a model's licence terms (01 — Model Registry).
- **Total received** — the total demo payments recorded for one model (05 — Royalty).

## U

- **UnderReview** — a safety status (a failed check or open incident) (10 — Safety), or an audit status (a decision awaiting human review) (06 — Audit).

## V

- **Voting period** — how long a governance proposal stays open for votes. Default: **3 days** (09 — Governance).

## W

- **Withdrawn** — a model removed from active use entirely (01 — Model Registry). The record stays readable for history.
