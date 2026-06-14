// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {ERC721URIStorage} from "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
//import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";

/// @title AcademicCredentials
/// @notice ERC-721 to issue and verify academic credentials (titulos) on-chain
/// @dev Each tokenId represents a single, unique credential. Metadata (degree
///      name, student name hash, issue date, PDF hash) lives off-chain in IPFS
///      and is referenced by the tokenURI.
contract AcademicCredentials is ERC721URIStorage, AccessControl {

    bytes32 public constant ISSUER_ROLE = keccak256("ISSUER_ROLE");

    struct Credential {
        string degreeName;       // "Licenciatura en Sistemas de Información"
        bytes32 studentNameHash; // keccak256(nombre completo + DNI) — privacidad
        uint256 issueDate;       // timestamp de emisión
        bytes32 documentHash;    // keccak256 del PDF original del título
        bool active;             // false si fue revocado
    }

    mapping(uint256 => Credential) public credentials;

    mapping(uint256 => bool) public tokenIssueds;

    mapping(address => uint256[]) private studentCertificates;
    
    // ==========================================================================
    // EVENTS
    // ==========================================================================

    /// @notice Emitted when the issuer mints a new credential
    /// @param student     wallet address of the student that receives the title
    /// @param tokenId     unique credential id (assigned by the issuer)
    event CredentialIssued(address indexed student, uint256 indexed tokenId, string degreeName, bytes32 studentNameHash);

    /// @notice Emitted when the issuer revokes (burns) a credential
    /// @param tokenId   credential id that was revoked
    event CredentialRevoked(uint256 indexed tokenId, address indexed by, string reason);

    event IssuerGranted(address indexed account, address indexed by);
    event IssuerRevoked(address indexed account, address indexed by);

    // ==========================================================================
    // CONSTRUCTOR
    // ==========================================================================

    /// @notice Deploys the credential registry. The deployer becomes the issuer.
    /// @dev    The owner is the only address allowed to issue or revoke credentials.
    constructor()
        ERC721("UNQ Academic Credential", "UNQ-CRED")
    {
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
        
    }

    // ==========================================================================
    // EXTERNAL — ISSUER
    // ==========================================================================

    /// @notice Issues a new credential to a student
    /// @param student     wallet that will own the credential
    /// @param tokenId     unique id assigned to this credential
    /// @param metadataURI ipfs:// or https:// URI pointing to the credential JSON

    function issueCredential(address student, uint256 tokenId, string memory degreeName, bytes32 studentNameHash, bytes32 documentHash, string memory metadataURI)
        public
        onlyRole(ISSUER_ROLE)
    {
        require(student != address(0), "Address cannot be empty");
        require(studentNameHash != bytes32(0),"studentNameHash cannot be empty");
        require(documentHash != bytes32(0),"documentHash cannot be empty");

        if (tokenIssueds[tokenId]) {
            revert("Token ID ya utilizado");
        }

        //require(!tokenIssueds[tokenId], "Token ID ya utilizado");
        // We use _mint (not _safeMint) because credentials are always issued to
        // student wallets (EOAs or smart-contract wallets that already accept transfers).
        // _mint already reverts if `student` is the zero address.
        _mint(student, tokenId);
        _setTokenURI(tokenId, metadataURI);

        credentials[tokenId] = Credential({
            degreeName: degreeName,
            studentNameHash: studentNameHash,
            issueDate: block.timestamp,
            documentHash: documentHash,
            active: true
        });
        studentCertificates[student].push(tokenId);
        tokenIssueds[tokenId] = true;
        emit CredentialIssued(student, tokenId, degreeName, studentNameHash);
    }

    /// @notice Revokes (burns) a previously issued credential
    /// @param tokenId credential id to revoke
    function revoke(uint256 tokenId, string memory reason) public onlyRole(ISSUER_ROLE) {
        require(_ownerOf(tokenId) != address(0), "Token does not exist");
        require(credentials[tokenId].active, "Credential already revoked");
        _burn(tokenId);
        credentials[tokenId].active = false;
        emit CredentialRevoked(tokenId, msg.sender, reason);
    }

    // ==========================================================================
    // PUBLIC — VERIFIERS (anyone)
    // ==========================================================================

    /// @notice Convenience helper: tells you whether a credential is currently valid
    /// @param tokenId credential id
    /// @return true if a credential with this id exists, false otherwise
    function isValid(uint256 tokenId) public view returns (bool) {
        return _ownerOf(tokenId) != address(0);
    }

    /// @notice Sobrescribir _update para revertir cualquier transferencia
    /// @param to dirección destino
    /// @param tokenId id de la credencial
    /// @param auth cuenta que está autorizando la operación. En una transferencia es el propietario (from).
    function _update(address to, uint256 tokenId, address auth)
        internal override returns (address)
    {
        address from = _ownerOf(tokenId);
        if (from != address(0) && to != address(0)) {
            revert("Soulbound: non-transferable");
        }
        return super._update(to, tokenId, auth);
    }

    function supportsInterface(bytes4 interfaceId)
        public
        view
        override(ERC721URIStorage, AccessControl)
    returns (bool)
    {
        return super.supportsInterface(interfaceId);
    }

    function grantIssuer(address account) public virtual onlyRole(getRoleAdmin(ISSUER_ROLE)) {
        require(account != address(0), "Address cannot be empty");
        grantRole(ISSUER_ROLE, account);
        emit IssuerGranted(account, msg.sender);
    }

    function revokeIssuer(address account) public virtual onlyRole(getRoleAdmin(ISSUER_ROLE)) {
        require(account != address(0), "Address cannot be empty");
        revokeRole(ISSUER_ROLE, account);
        emit IssuerRevoked(account, msg.sender);
    }

    function verify(uint256 tokenId)
        public
        view
        returns (
            Credential memory record, bool isValidCredential  
        )
    {
        isValidCredential= credentials[tokenId].active;
        record= credentials[tokenId];
        
    }

    function getCertificate(uint256 tokenId)
        public
        view
        returns (Credential memory)
    {
        return credentials[tokenId];
    }

    function certificatesOf(address student)
        public
        view
        returns (uint256[] memory)
    {
        return studentCertificates[student];
    }
}
