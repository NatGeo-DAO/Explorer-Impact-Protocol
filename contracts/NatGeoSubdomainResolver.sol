// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/access/AccessControl.sol";

/**
 * @title NatGeoSubdomainResolver
 * @notice Modular L2 subdomain registry mapping human-readable sandbox handles
 *         (e.g., "okavango.natgeo" or "alex.explorer-demo") to smart-contract
 *         escrows, verified Explorer addresses, and content provenance hashes.
 */
contract NatGeoSubdomainResolver is AccessControl {
    bytes32 public constant REGISTRAR_ROLE = keccak256("REGISTRAR_ROLE");

    struct Record {
        address resolvedAddress;
        string metadataURI;
        bool active;
    }

    string public rootNamespace;
    mapping(bytes32 => Record) private _records;
    mapping(bytes32 => string) public labelByNode;

    event SubdomainRegistered(
        bytes32 indexed node,
        string label,
        address indexed resolvedAddress
    );
    event SubdomainUpdated(
        bytes32 indexed node,
        address indexed newAddress,
        string metadataURI
    );
    event SubdomainRevoked(bytes32 indexed node);

    error EmptyLabel();
    error ZeroAddress();
    error SubdomainNotFound(string label);

    constructor(string memory _rootNamespace, address admin, address registrar) {
        rootNamespace = _rootNamespace;
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
        _grantRole(REGISTRAR_ROLE, registrar);
    }

    function computeNode(string calldata label) public pure returns (bytes32) {
        return keccak256(abi.encodePacked(label));
    }

    function registerSubdomain(
        string calldata label,
        address resolvedAddress,
        string calldata metadataURI
    ) external onlyRole(REGISTRAR_ROLE) returns (bytes32) {
        if (bytes(label).length == 0) revert EmptyLabel();
        if (resolvedAddress == address(0)) revert ZeroAddress();

        bytes32 node = computeNode(label);
        _records[node] = Record({
            resolvedAddress: resolvedAddress,
            metadataURI: metadataURI,
            active: true
        });
        labelByNode[node] = label;

        emit SubdomainRegistered(node, label, resolvedAddress);
        return node;
    }

    function resolve(string calldata label)
        external
        view
        returns (address resolvedAddress, string memory metadataURI, bool active)
    {
        bytes32 node = computeNode(label);
        Record memory rec = _records[node];
        if (!rec.active) revert SubdomainNotFound(label);
        return (rec.resolvedAddress, rec.metadataURI, rec.active);
    }

    function revokeSubdomain(string calldata label)
        external
        onlyRole(DEFAULT_ADMIN_ROLE)
    {
        bytes32 node = computeNode(label);
        if (!_records[node].active) revert SubdomainNotFound(label);
        delete _records[node];
        emit SubdomainRevoked(node);
    }
}
