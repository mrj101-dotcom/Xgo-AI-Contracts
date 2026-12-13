© 2026 Joel Garland / Xgo — All rights reserved. Do not copy, redistribute or use commercially without permission.

# Xgo AI Contracts — Index

Created 14 Dec 2026. Original Xgo code, Solidity ^0.8.20, unaudited /
educational only, no deployment. Full suite completed 14 Dec 2026:
10 contracts, 1,811 lines total. Compile: 10/10 PASS with solc 0.8.26,
0 errors, 0 warnings — see COMPILE-REPORT.md. Dictionary in `dictionary/`.

## Contracts

1. **01-XgoAIModelRegistry.sol** — `XgoAIModelRegistry`
   - Register AI models: version, content hash, owner, status, deprecation.
   - `registerModel(modelId, name, version, modelHash, licenceTermsHash)`, `updateModel(modelId, version, modelHash)` (model owner or contract owner), `deprecateModel(modelId, reason)`, `withdrawModel(modelId, reason)`, `transferModelOwner(modelId, newOwner)`, `pause()` / `unpause()`, `transferOwnership(newOwner)`, `getModel(modelId)`, `isActiveModel(modelId)`, `modelCount()`.

2. **02-XgoAIDataLicence.sol** — `XgoAIDataLicence`
   - Data licences for AI training: licensor, terms hash, price, expiry, revocation.
   - `createLicence(licenceId, dataHash, termsHash, price, duration)`, `acceptLicence(licenceId)` (payable demo price, paid to licensor, overpayment refunded), `revokeLicence(licenceId, reason)` (licensor), `extendLicence(licenceId, extraDuration)` (licensor), `pause()` / `unpause()`, `transferOwnership(newOwner)`, `getLicence(licenceId)`, `isLicenceValid(licenceId)`.

3. **03-XgoAIInference.sol** — `XgoAIInference`
   - Inference records: model, input hash, output hash, cost, timestamp, verifiable log. Inference is recorded, never executed on-chain.
   - `recordInference(modelId, inputHash, outputHash, cost)` (returns inference id), `pause()` / `unpause()`, `transferOwnership(newOwner)`, `getInference(inferenceId)`, `getInferencesByModel(modelId)`, `totalCostForModel(modelId)`, `inferenceCount`.

4. **04-XgoAIAgent.sol** — `XgoAIAgent`
   - AI agent registry: agent id, owner, capabilities hash, permissions bitmask, status.
   - `registerAgent(agentId, capabilitiesHash, permissions)`, `setCapabilities(agentId, capabilitiesHash)`, `setPermissions(agentId, permissions)`, `suspendAgent(agentId, reason)`, `reactivateAgent(agentId)`, `retireAgent(agentId, reason)`, `transferAgentOwner(agentId, newOwner)`, `pause()` / `unpause()`, `transferOwnership(newOwner)`, `getAgent(agentId)`, `hasPermission(agentId, permission)`, `agentCount()`. Permission bits: `PERM_READ` (1), `PERM_WRITE` (2), `PERM_SPEND` (4), `PERM_EXTERNAL_CALL` (8), `PERM_MANAGE_AGENTS` (16).

5. **05-XgoAIRoyalty.sol** — `XgoAIRoyalty`
   - Royalties for model/data creators: splits, payments recorded, claims.
   - `registerSplit(modelId, recipient, basisPoints)` (owner, total ≤ 10,000), `removeSplit(modelId, recipient)` (owner), `recordPayment(modelId)` (payable, accrues each recipient's share), `claim()` (withdraws caller's accrued balance), `pause()` / `unpause()` (claims still work while paused), `transferOwnership(newOwner)`, `splitCount(modelId)`, `totalSplitBasisPoints(modelId)`, `totalReceived(modelId)`, `accrued(recipient)`, `claimed(recipient)`.

6. **06-XgoAIAudit.sol** — `XgoAIAudit`
   - AI audit log: decisions, input/output hashes, human review, appeals.
   - `logDecision(decisionId, modelId, inputHash, outputHash, decisionHash)`, `setReviewer(reviewer, allowed)` (owner), `requestReview(decisionId)`, `submitReview(decisionId, approved, note)` (reviewers), `appealDecision(decisionId, reason)` (original submitter), `resolveAppeal(decisionId, upheld, note)` (owner), `pause()` / `unpause()`, `transferOwnership(newOwner)`, `getDecision(decisionId)`. Statuses: Logged → UnderReview → Approved / Flagged → Appealed → Resolved (Approved / Flagged).

7. **07-XgoAIMarketplace.sol** — `XgoAIMarketplace`
   - AI model/service marketplace: listings, purchase, access grant (demo prices).
   - `createListing(listingId, modelId, price, accessTermsHash)`, `purchaseListing(listingId)` (payable demo price to seller, grants access, overpayment refunded), `grantAccess(listingId, buyer)` (seller), `revokeAccess(listingId, buyer)` (seller), `closeListing(listingId)` (seller), `pause()` / `unpause()`, `transferOwnership(newOwner)`, `getListing(listingId)`, `hasAccess(listingId, buyer)`, `purchaseCount(listingId)`.

8. **08-XgoAICompute.sol** — `XgoAICompute`
   - Compute jobs: job id, provider, resources, status, completion proof hash.
   - `submitJob(jobId, resourcesHash, price)`, `acceptJob(jobId)` (provider), `completeJob(jobId, completionProofHash)` (provider), `cancelJob(jobId, reason)` (requester, or provider once accepted), `disputeJob(jobId, reason)` (requester or provider), `resolveDispute(jobId, completed, note)` (owner), `pause()` / `unpause()`, `transferOwnership(newOwner)`, `getJob(jobId)`. Statuses: Open → Accepted → Completed / Cancelled, or Disputed → Completed / Cancelled.

9. **09-XgoAIGovernance.sol** — `XgoAIGovernance`
   - AI governance: proposals, voting, policy updates, model approval.
   - `addMember(member)` / `removeMember(member)` (owner; deployer is the first member), `propose(title, kind, parameterHash, newValue, targetModelId)` (members, returns proposal id), `vote(proposalId, support)` (members, one vote each, 3-day window), `tally(proposalId)` (owner, after deadline, quorum 3, majority wins), `execute(proposalId)` (owner, passed proposals only), `pause()` / `unpause()`, `transferOwnership(newOwner)`, `getProposal(proposalId)`. Kinds: ParameterChange, PolicyUpdate, ModelApproval. Statuses: Open → Passed / Rejected → Executed.

10. **10-XgoAISafety.sol** — `XgoAISafety`
    - Safety: model risk levels, safety checks, incident reports, bans/suspensions.
    - `setRiskLevel(modelId, level)` (owner), `setChecker(checker, allowed)` (owner), `recordSafetyCheck(modelId, checkHash, passed)` (checkers or owner; a failed check moves the model to UnderReview), `reportIncident(incidentId, modelId, incidentHash, severity)` (anyone; moves the model to UnderReview), `resolveIncident(incidentId)` (owner), `suspendModel(modelId, reason)` / `banModel(modelId, reason)` / `clearModel(modelId, note)` (owner), `pause()` / `unpause()`, `transferOwnership(newOwner)`, `isModelClear(modelId)`, `getSafetyCheck(modelId, index)`, `getIncident(incidentId)`. Risk levels: Low, Medium, High, Critical. Safety statuses: Clear, UnderReview, Suspended, Banned.
