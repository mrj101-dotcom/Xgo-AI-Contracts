// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// XgoAIDataLicence — licences for data used in AI training: licensor, terms hash,
// price, expiry, revocation. Demo prices only; testnet first.
// Original Xgo code. UNAUDITED / EDUCATIONAL ONLY.
// Test on a testnet before any real use. No security or audit claims.
// No deployment has been made. No real personal data on-chain (hashes/IDs only);
// the licensed data itself is never stored on-chain.
pragma solidity ^0.8.20;

/// @title XgoAIDataLicence
/// @notice Issue, accept, extend and revoke licences to use a dataset for AI training.
/// @dev Only hashes identify the data and the licence terms. The price is a
/// demo/testnet amount; no real funds should be sent on a mainnet deployment
/// of this unaudited sample.
contract XgoAIDataLicence {
    address public owner;
    bool public paused;

    struct Licence {
        address licensor;
        address licensee;
        bytes32 dataHash;
        bytes32 termsHash;
        uint256 price;
        uint256 expiry;
        bool accepted;
        bool revoked;
        uint256 createdAt;
    }

    mapping(bytes32 => Licence) public licences;
    mapping(bytes32 => bool) public licenceExists;

    event LicenceCreated(
        bytes32 indexed licenceId,
        address indexed licensor,
        bytes32 dataHash,
        bytes32 termsHash,
        uint256 price,
        uint256 expiry
    );
    event LicenceAccepted(bytes32 indexed licenceId, address indexed licensee, uint256 price);
    event LicenceRevoked(bytes32 indexed licenceId, address indexed licensor, string reason);
    event LicenceExtended(bytes32 indexed licenceId, uint256 newExpiry);
    event Paused(address indexed by);
    event Unpaused(address indexed by);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    error NotOwner();
    error NotLicensor();
    error PausedContract();
    error LicenceAlreadyExists();
    error LicenceNotFound();
    error LicenceAlreadyRevoked();
    error LicenceExpired();
    error LicenceAlreadyAccepted();
    error LicenceNotAccepted();
    error InsufficientPayment();
    error EmptyId();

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

    /// @notice Create a licence offer for a dataset. Caller is the licensor.
    function createLicence(
        bytes32 licenceId,
        bytes32 dataHash,
        bytes32 termsHash,
        uint256 price,
        uint256 duration
    ) external whenNotPaused {
        if (licenceId == bytes32(0)) revert EmptyId();
        if (licenceExists[licenceId]) revert LicenceAlreadyExists();
        uint256 expiry = block.timestamp + duration;
        licences[licenceId] = Licence({
            licensor: msg.sender,
            licensee: address(0),
            dataHash: dataHash,
            termsHash: termsHash,
            price: price,
            expiry: expiry,
            accepted: false,
            revoked: false,
            createdAt: block.timestamp
        });
        licenceExists[licenceId] = true;
        emit LicenceCreated(licenceId, msg.sender, dataHash, termsHash, price, expiry);
    }

    /// @notice Accept a licence by paying the demo price to the licensor.
    function acceptLicence(bytes32 licenceId) external payable whenNotPaused {
        if (!licenceExists[licenceId]) revert LicenceNotFound();
        Licence storage l = licences[licenceId];
        if (l.revoked) revert LicenceAlreadyRevoked();
        if (block.timestamp > l.expiry) revert LicenceExpired();
        if (l.accepted) revert LicenceAlreadyAccepted();
        if (msg.value < l.price) revert InsufficientPayment();
        l.licensee = msg.sender;
        l.accepted = true;
        (bool ok, ) = l.licensor.call{value: l.price}("");
        require(ok, "DataLicence: payment failed");
        if (msg.value > l.price) {
            (bool refundOk, ) = msg.sender.call{value: msg.value - l.price}("");
            require(refundOk, "DataLicence: refund failed");
        }
        emit LicenceAccepted(licenceId, msg.sender, l.price);
    }

    /// @notice Revoke a licence. Licensor only; a revoked licence can never be used.
    function revokeLicence(bytes32 licenceId, string calldata reason) external {
        if (!licenceExists[licenceId]) revert LicenceNotFound();
        Licence storage l = licences[licenceId];
        if (msg.sender != l.licensor) revert NotLicensor();
        if (l.revoked) revert LicenceAlreadyRevoked();
        l.revoked = true;
        emit LicenceRevoked(licenceId, msg.sender, reason);
    }

    /// @notice Extend a licence's expiry. Licensor only, before revocation.
    function extendLicence(bytes32 licenceId, uint256 extraDuration) external {
        if (!licenceExists[licenceId]) revert LicenceNotFound();
        Licence storage l = licences[licenceId];
        if (msg.sender != l.licensor) revert NotLicensor();
        if (l.revoked) revert LicenceAlreadyRevoked();
        l.expiry += extraDuration;
        emit LicenceExtended(licenceId, l.expiry);
    }

    /// @notice Pause licence creation and acceptance.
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

    /// @notice Read a licence's full record.
    function getLicence(bytes32 licenceId) external view returns (Licence memory) {
        if (!licenceExists[licenceId]) revert LicenceNotFound();
        return licences[licenceId];
    }

    /// @notice True when a licence is accepted, unrevoked and unexpired.
    function isLicenceValid(bytes32 licenceId) external view returns (bool) {
        if (!licenceExists[licenceId]) return false;
        Licence storage l = licences[licenceId];
        return l.accepted && !l.revoked && block.timestamp <= l.expiry;
    }
}
