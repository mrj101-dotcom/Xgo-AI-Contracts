// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// XgoAIMarketplace — marketplace for AI models/services: listings, purchase,
// access grant. Demo prices only; testnet first.
// Original Xgo code. UNAUDITED / EDUCATIONAL ONLY.
// Test on a testnet before any real use. No security or audit claims.
// No deployment has been made. No real personal data on-chain (hashes/IDs only).
// Buying a listing grants recorded access; the model/service itself is delivered
// off-chain and is not executed by this contract.
pragma solidity ^0.8.20;

/// @title XgoAIMarketplace
/// @notice List AI models/services, buy a listing, and record who has access.
/// @dev Prices are demo/testnet amounts. Access is a recorded on-chain flag;
/// the seller (or their off-chain service) checks it before serving the buyer.
contract XgoAIMarketplace {
    address public owner;
    bool public paused;

    struct Listing {
        bytes32 modelId;
        address seller;
        uint256 price;
        bytes32 accessTermsHash;
        bool active;
        uint256 createdAt;
    }

    mapping(bytes32 => Listing) public listings;
    mapping(bytes32 => bool) public listingExists;
    mapping(bytes32 => mapping(address => bool)) public hasAccess;
    mapping(bytes32 => uint256) public purchaseCount;

    event ListingCreated(
        bytes32 indexed listingId,
        bytes32 indexed modelId,
        address indexed seller,
        uint256 price,
        bytes32 accessTermsHash
    );
    event ListingPurchased(
        bytes32 indexed listingId,
        address indexed buyer,
        uint256 price
    );
    event AccessGranted(bytes32 indexed listingId, address indexed buyer, address indexed grantedBy);
    event AccessRevoked(bytes32 indexed listingId, address indexed buyer, address indexed revokedBy);
    event ListingClosed(bytes32 indexed listingId, address indexed seller);
    event Paused(address indexed by);
    event Unpaused(address indexed by);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    error NotOwner();
    error NotSeller();
    error PausedContract();
    error ListingAlreadyExists();
    error ListingNotFound();
    error ListingNotActive();
    error InsufficientPayment();
    error NoAccess();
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

    /// @notice Create a listing for a model/service. Caller is the seller.
    function createListing(
        bytes32 listingId,
        bytes32 modelId,
        uint256 price,
        bytes32 accessTermsHash
    ) external whenNotPaused {
        if (listingId == bytes32(0)) revert EmptyId();
        if (listingExists[listingId]) revert ListingAlreadyExists();
        listings[listingId] = Listing({
            modelId: modelId,
            seller: msg.sender,
            price: price,
            accessTermsHash: accessTermsHash,
            active: true,
            createdAt: block.timestamp
        });
        listingExists[listingId] = true;
        emit ListingCreated(listingId, modelId, msg.sender, price, accessTermsHash);
    }

    /// @notice Buy a listing: pays the demo price to the seller and grants access.
    function purchaseListing(bytes32 listingId) external payable whenNotPaused {
        if (!listingExists[listingId]) revert ListingNotFound();
        Listing storage l = listings[listingId];
        if (!l.active) revert ListingNotActive();
        if (msg.value < l.price) revert InsufficientPayment();
        hasAccess[listingId][msg.sender] = true;
        purchaseCount[listingId] += 1;
        (bool ok, ) = l.seller.call{value: l.price}("");
        require(ok, "Marketplace: payment failed");
        if (msg.value > l.price) {
            (bool refundOk, ) = msg.sender.call{value: msg.value - l.price}("");
            require(refundOk, "Marketplace: refund failed");
        }
        emit ListingPurchased(listingId, msg.sender, l.price);
        emit AccessGranted(listingId, msg.sender, l.seller);
    }

    /// @notice Grant access without a purchase (e.g. a free trial). Seller only.
    function grantAccess(bytes32 listingId, address buyer) external {
        if (!listingExists[listingId]) revert ListingNotFound();
        Listing storage l = listings[listingId];
        if (msg.sender != l.seller) revert NotSeller();
        if (!l.active) revert ListingNotActive();
        hasAccess[listingId][buyer] = true;
        emit AccessGranted(listingId, buyer, msg.sender);
    }

    /// @notice Revoke a buyer's access. Seller only.
    function revokeAccess(bytes32 listingId, address buyer) external {
        if (!listingExists[listingId]) revert ListingNotFound();
        Listing storage l = listings[listingId];
        if (msg.sender != l.seller) revert NotSeller();
        if (!hasAccess[listingId][buyer]) revert NoAccess();
        hasAccess[listingId][buyer] = false;
        emit AccessRevoked(listingId, buyer, msg.sender);
    }

    /// @notice Close a listing so it can no longer be bought. Seller only.
    function closeListing(bytes32 listingId) external {
        if (!listingExists[listingId]) revert ListingNotFound();
        Listing storage l = listings[listingId];
        if (msg.sender != l.seller) revert NotSeller();
        l.active = false;
        emit ListingClosed(listingId, msg.sender);
    }

    /// @notice Pause new listings and purchases.
    function pause() external onlyOwner {
        paused = true;
        emit Paused(msg.sender);
    }

    /// @notice Unpause the marketplace.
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

    /// @notice Read a listing's full record.
    function getListing(bytes32 listingId) external view returns (Listing memory) {
        if (!listingExists[listingId]) revert ListingNotFound();
        return listings[listingId];
    }
}
