// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/AccessControl.sol";

/**
 * @title ExplorerPassSBT
 * @notice Non-transferable Soulbound Token (SBT) representing verified museum visitors,
 *         educators, and field Explorers. Designed for ERC-4337 Passkey wallets and
 *         Auth0-bridged institutional credentials with zero secondary market utility.
 */
contract ExplorerPassSBT is ERC721, ERC721URIStorage, AccessControl {
    bytes32 public constant ISSUER_ROLE = keccak256("ISSUER_ROLE");

    uint256 private _nextTokenId;

    // Maps tokenId to human-readable subdomain handle (e.g., "alex.explorer-demo")
    mapping(uint256 => string) public credentialHandle;
    // Prevents duplicate handle registration
    mapping(bytes32 => bool) private _handleTaken;
    // Tracks one active pass per passkey wallet address
    mapping(address => uint256) public holderPassId;

    event PassIssued(
        address indexed recipient,
        uint256 indexed tokenId,
        string handle
    );
    event PassRevoked(uint256 indexed tokenId, string handle);

    error SoulboundTransferDisabled();
    error HandleAlreadyTaken(string handle);
    error RecipientAlreadyHasPass(address recipient);
    error EmptyHandle();

    constructor(address admin, address gaslessIssuer)
        ERC721("Explorer Impact Pass", "EXPASS")
    {
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
        _grantRole(ISSUER_ROLE, gaslessIssuer);
    }

    /**
     * @notice Mints a non-transferable credential to a Passkey / ERC-4337 smart wallet.
     * @param to The visitor or Explorer smart wallet address.
     * @param handle Human-readable identifier (e.g., "visitor-1042.explorer-demo").
     * @param metadataURI Off-chain/IPFS metadata URI describing exhibit stamps or role.
     */
    function issuePass(
        address to,
        string calldata handle,
        string calldata metadataURI
    ) external onlyRole(ISSUER_ROLE) returns (uint256) {
        if (bytes(handle).length == 0) revert EmptyHandle();
        if (balanceOf(to) > 0) revert RecipientAlreadyHasPass(to);

        bytes32 handleHash = keccak256(abi.encodePacked(handle));
        if (_handleTaken[handleHash]) revert HandleAlreadyTaken(handle);

        uint256 tokenId = ++_nextTokenId;

        _handleTaken[handleHash] = true;
        credentialHandle[tokenId] = handle;
        holderPassId[to] = tokenId;

        _safeMint(to, tokenId);
        _setTokenURI(tokenId, metadataURI);

        emit PassIssued(to, tokenId, handle);
        return tokenId;
    }

    /**
     * @notice Allows institutional admins to revoke compromised or test credentials.
     */
    function revokePass(uint256 tokenId) external onlyRole(DEFAULT_ADMIN_ROLE) {
        address owner = ownerOf(tokenId);
        string memory handle = credentialHandle[tokenId];

        delete _handleTaken[keccak256(abi.encodePacked(handle))];
        delete credentialHandle[tokenId];
        delete holderPassId[owner];

        _burn(tokenId);
        emit PassRevoked(tokenId, handle);
    }

    /**
     * @dev Enforces Soulbound behavior: allows minting (from == 0) and burning (to == 0),
     *      but reverts on any peer-to-peer or marketplace transfer.
     */
    function _update(
        address to,
        uint256 tokenId,
        address auth
    ) internal override(ERC721) returns (address) {
        address from = _ownerOf(tokenId);
        if (from != address(0) && to != address(0)) {
            revert SoulboundTransferDisabled();
        }
        return super._update(to, tokenId, auth);
    }

    // Required OpenZeppelin v5 overrides
    function tokenURI(uint256 tokenId)
        public
        view
        override(ERC721, ERC721URIStorage)
        returns (string memory)
    {
        return super.tokenURI(tokenId);
    }

    function supportsInterface(bytes4 interfaceId)
        public
        view
        override(ERC721, ERC721URIStorage, AccessControl)
        returns (bool)
    {
        return super.supportsInterface(interfaceId);
    }
}
