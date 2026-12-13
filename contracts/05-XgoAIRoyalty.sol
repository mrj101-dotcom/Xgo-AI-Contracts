// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// XgoAIRoyalty — royalties for AI model and data creators: payment splits in
// basis points, payments recorded per model, claims by recipients.
// Demo amounts only; testnet first.
// Original Xgo code. UNAUDITED / EDUCATIONAL ONLY.
// Test on a testnet before any real use. No security or audit claims.
// No deployment has been made. No real personal data on-chain (hashes/IDs only).
pragma solidity ^0.8.20;

/// @title XgoAIRoyalty
/// @notice Split incoming demo payments between model/data creators and let
/// each recipient claim what they are owed.
/// @dev Splits are measured in basis points (10,000 = 100%). Total splits for
/// one model must never exceed 10,000. Payments are recorded per model id.
contract XgoAIRoyalty {
    address public owner;
    bool public paused;

    uint256 public constant MAX_BASIS_POINTS = 10_000;

    struct Split {
        address recipient;
        uint16 basisPoints;
        bool active;
    }

    mapping(bytes32 => Split[]) public modelSplits;
    mapping(bytes32 => uint256) public totalReceived;
    mapping(address => uint256) public accrued;
    mapping(address => uint256) public claimed;

    event SplitRegistered(bytes32 indexed modelId, address indexed recipient, uint16 basisPoints);
    event SplitRemoved(bytes32 indexed modelId, address indexed recipient);
    event PaymentRecorded(bytes32 indexed modelId, address indexed payer, uint256 amount);
    event RoyaltyClaimed(address indexed recipient, uint256 amount);
    event Paused(address indexed by);
    event Unpaused(address indexed by);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    error NotOwner();
    error PausedContract();
    error InvalidBasisPoints();
    error TotalSplitsExceeded();
    error SplitNotFound();
    error SplitAlreadyExists();
    error NoRoyaltiesToClaim();
    error EmptyModelId();

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    modifier whenNotPaused() {
        if (paused) revert PausedContract();
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    /// @notice Register a royalty split for a model. Owner only.
    function registerSplit(bytes32 modelId, address recipient, uint16 basisPoints) external onlyOwner {
        if (modelId == bytes32(0)) revert EmptyModelId();
        if (basisPoints == 0 || basisPoints > MAX_BASIS_POINTS) revert InvalidBasisPoints();
        Split[] storage splits = modelSplits[modelId];
        uint256 total = basisPoints;
        for (uint256 i = 0; i < splits.length; i++) {
            if (splits[i].active && splits[i].recipient == recipient) revert SplitAlreadyExists();
            if (splits[i].active) total += splits[i].basisPoints;
        }
        if (total > MAX_BASIS_POINTS) revert TotalSplitsExceeded();
        splits.push(Split({recipient: recipient, basisPoints: basisPoints, active: true}));
        emit SplitRegistered(modelId, recipient, basisPoints);
    }

    /// @notice Remove (deactivate) a royalty split for a model. Owner only.
    function removeSplit(bytes32 modelId, address recipient) external onlyOwner {
        Split[] storage splits = modelSplits[modelId];
        bool found = false;
        for (uint256 i = 0; i < splits.length; i++) {
            if (splits[i].active && splits[i].recipient == recipient) {
                splits[i].active = false;
                found = true;
            }
        }
        if (!found) revert SplitNotFound();
        emit SplitRemoved(modelId, recipient);
    }

    /// @notice Record a demo payment for a model and accrue each recipient's share.
    function recordPayment(bytes32 modelId) external payable whenNotPaused {
        if (modelId == bytes32(0)) revert EmptyModelId();
        Split[] storage splits = modelSplits[modelId];
        totalReceived[modelId] += msg.value;
        for (uint256 i = 0; i < splits.length; i++) {
            if (splits[i].active) {
                accrued[splits[i].recipient] += (msg.value * splits[i].basisPoints) / MAX_BASIS_POINTS;
            }
        }
        emit PaymentRecorded(modelId, msg.sender, msg.value);
    }

    /// @notice Claim accrued royalties. Sends the caller's full accrued balance.
    function claim() external {
        uint256 amount = accrued[msg.sender];
        if (amount == 0) revert NoRoyaltiesToClaim();
        accrued[msg.sender] = 0;
        claimed[msg.sender] += amount;
        (bool ok, ) = msg.sender.call{value: amount}("");
        require(ok, "Royalty: transfer failed");
        emit RoyaltyClaimed(msg.sender, amount);
    }

    /// @notice Pause new splits and payments (claims still work).
    function pause() external onlyOwner {
        paused = true;
        emit Paused(msg.sender);
    }

    /// @notice Unpause the contract.
    function unpause() external onlyOwner {
        paused = false;
        emit Unpaused(msg.sender);
    }

    /// @notice Transfer contract ownership.
    function transferOwnership(address newOwner) external onlyOwner {
        address previousOwner = owner;
        owner = newOwner;
        emit OwnershipTransferred(previousOwner, newOwner);
    }

    /// @notice Number of splits registered for a model (including inactive).
    function splitCount(bytes32 modelId) external view returns (uint256) {
        return modelSplits[modelId].length;
    }

    /// @notice Total active basis points for a model.
    function totalSplitBasisPoints(bytes32 modelId) external view returns (uint256 total) {
        Split[] storage splits = modelSplits[modelId];
        for (uint256 i = 0; i < splits.length; i++) {
            if (splits[i].active) total += splits[i].basisPoints;
        }
    }
}
