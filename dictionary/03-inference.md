# 03 — Inference (XgoAIInference)

- **Contract:** `XgoAIInference`
- **File:** `contracts/03-XgoAIInference.sol`
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real use. No deployment made.

## Purpose in plain English

A verifiable, append-only log of AI inference calls. When a model is used,
the caller records the model's id, the hash of the input (prompt), the hash
of the output, the cost, and who asked — with a timestamp. Anyone can later
re-derive the hashes off-chain and check them against the log. **No AI
inference is executed on-chain** — the model runs off-chain; this contract
only proves that a call happened, when, and what its hashes were.

## Key terms defined

- **Inference** — one call to an AI model: an input goes in, an output comes out.
- **Input hash / output hash** — hashes of the off-chain prompt and the off-chain result. The actual text is never stored on-chain, so no personal data leaks into the log.
- **Cost** — the recorded cost of the call (a demo/testnet figure, in whatever unit the caller uses off-chain).
- **Requester** — the address that recorded the inference.
- **Inference id** — a running number (0, 1, 2, …) assigned to each record in the order it was logged.

## Key functions

| Function | What it does |
|---|---|
| `recordInference(modelId, inputHash, outputHash, cost)` | Log one inference call. Returns the new inference id. Reverts if the model id is empty. |
| `pause()` / `unpause()` | Owner only. Pauses new inference records. |
| `transferOwnership(newOwner)` | Owner only. Transfers contract ownership. |
| `getInference(inferenceId)` (view) | Returns one inference record. |
| `getInferencesByModel(modelId)` (view) | All inference ids recorded for one model. |
| `totalCostForModel(modelId)` (view) | Total recorded cost across all inferences for one model. |
| `inferenceCount` (view) | Total number of inferences logged. |

## Key events

- `InferenceRecorded(inferenceId, modelId, inputHash, outputHash, cost, requester)`
- `Paused(by)` / `Unpaused(by)` / `OwnershipTransferred(previousOwner, newOwner)`

## Key errors

`NotOwner`, `PausedContract`, `InferenceNotFound`, `EmptyModelId`

## Inputs / outputs

- **In:** model id, input hash, output hash, cost.
- **Out:** the stored inference record; no funds move in this contract.

## Links to other contracts

- **01 — Model Registry (`XgoAIModelRegistry`)** is where the `modelId` in each record comes from.
- **04 — Agent (`XgoAIAgent`)** — the agents that make inference calls are registered there; their calls are logged here.
- **05 — Royalty (`XgoAIRoyalty`)** — inference costs logged here are the kind of usage that royalty payments there are based on.
- **06 — Audit (`XgoAIAudit`)** — an inference record here can be the subject of an audit decision there (same input/output hashes).
