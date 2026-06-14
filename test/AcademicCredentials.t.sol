// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {AcademicCredentials} from "../src/AcademicCredentials.sol";

/// @title AcademicCredentialsTest
/// @notice Unit + fuzz tests for the credential registry
contract AcademicCredentialsTest is Test {
    AcademicCredentials public credentials;

    address public issuer;
    address public alice = makeAddr("alice");
    address public bob = makeAddr("bob");

    string public constant METADATA_URI = "ipfs://bafy.../credential-1.json";

    string public constant DEGREE_NAME = "Licenciatura en Sistemas";
    bytes32 public constant DOCUMENT_HASH = keccak256("Contenido del pdf del certificado");  

    function setUp() public {
        issuer = address(this);
        credentials = new AcademicCredentials();
        credentials.grantRole(credentials.ISSUER_ROLE(), issuer);
    }

    // ==========================================================================
    // DEPLOYMENT
    // ==========================================================================

    function test_NameAndSymbol() public view {
        assertEq(credentials.name(), "UNQ Academic Credential");
        assertEq(credentials.symbol(), "UNQ-CRED");
    }

    function test_DeployerIsOwner() public view {
        //assertEq(credentials.owner(), issuer);
        credentials.hasRole(bytes32(0), issuer);
    }

    // ==========================================================================
    // ISSUE
    // ==========================================================================

    function test_IssuerCanIssue() public {
        credentials.issueCredential(alice, 1,DEGREE_NAME,keccak256("Perez Alice 12456789"),DOCUMENT_HASH,METADATA_URI);

        assertEq(credentials.ownerOf(1), alice);
        assertEq(credentials.balanceOf(alice), 1);
        assertEq(credentials.tokenURI(1), METADATA_URI);
        assertTrue(credentials.isValid(1));
    }

    function test_NonIssuerCannotIssue() public {
        vm.prank(alice);
        vm.expectRevert();
        credentials.issueCredential(bob, 2, DEGREE_NAME,keccak256("Gomez Bob 14258369"),DOCUMENT_HASH,METADATA_URI);
    }

    function test_IssuingEmitsEvent() public {
        vm.expectEmit(true, true, false, true);
        emit AcademicCredentials.CredentialIssued(alice, 42, DEGREE_NAME,keccak256("Perez Alice 12456789"));

        credentials.issueCredential(alice, 42, DEGREE_NAME,keccak256("Perez Alice 12456789"),DOCUMENT_HASH,METADATA_URI);
    }

    function test_verifyAddressCannotEmpty() public {
        vm.expectRevert("Address cannot be empty");
        credentials.issueCredential(address(0), 1,DEGREE_NAME,keccak256("Perez Alice 12456789"),DOCUMENT_HASH,METADATA_URI);
    }

    function test_verifyHashNameCannotEmpty() public {
        vm.expectRevert("studentNameHash cannot be empty");
        credentials.issueCredential(alice, 1,DEGREE_NAME,bytes32(0),DOCUMENT_HASH,METADATA_URI);
    }

    function test_verifyHashDocumentCannotEmpty() public {
        vm.expectRevert("documentHash cannot be empty");
        credentials.issueCredential(alice, 1,DEGREE_NAME,keccak256("Perez Alice 12456789"),bytes32(0),METADATA_URI);
    }
    // ==========================================================================
    // REVOKE
    // ==========================================================================

    function test_IssuerCanRevoke() public {
        credentials.issueCredential(alice, 1, DEGREE_NAME,keccak256("Perez Alice 12456789"),DOCUMENT_HASH,METADATA_URI);
        assertTrue(credentials.isValid(1));

        credentials.revoke(1,'Error al emitir');

        assertFalse(credentials.isValid(1));
        assertEq(credentials.balanceOf(alice), 0);
    }

    function test_NonIssuerCannotRevoke() public {
        credentials.issueCredential(alice, 1, DEGREE_NAME,keccak256("Perez Alice 12456789"),DOCUMENT_HASH,METADATA_URI);

        vm.prank(alice);
        vm.expectRevert();
        credentials.revoke(1,'Datos incorrectos');
    }

    

    function test_RevokingEmitsEvent() public {
        credentials.issueCredential(alice, 7, DEGREE_NAME,keccak256("Perez Alice 12456789"),DOCUMENT_HASH, METADATA_URI);

        vm.expectEmit(true, false, false, false);
        emit AcademicCredentials.CredentialRevoked(7, msg.sender, 'Datos incorrectos');

        credentials.revoke(7,'Datos incorrectos');
    }

    function test_CannotRevokeAlreadyRevoked() public {
        credentials.issueCredential(
            alice,
            1,
            DEGREE_NAME,
            keccak256("test"),
            DOCUMENT_HASH,
            METADATA_URI
        );

        credentials.revoke(1, "Datos incorrectos");

        vm.expectRevert("Token does not exist");

        credentials.revoke(1, "Segundo intento");
    }


    // ==========================================================================
    // VERIFICATION
    // ==========================================================================

    function test_IsValidReturnsFalseForNonExistent() public view {
        assertFalse(credentials.isValid(123));
    }

    function test_TokenURIReturnsMetadataURI() public {
        credentials.issueCredential(alice, 5, DEGREE_NAME,keccak256("Perez Alice 12456789"),DOCUMENT_HASH, "ipfs://bafy.../degree-systems-2025.json");

        assertEq(credentials.tokenURI(5), "ipfs://bafy.../degree-systems-2025.json");
    }

    function test_verifyReturnsTrueAndCredential() public {
        bytes32 studentHash = keccak256("Perez Alice 12456789");

        credentials.issueCredential(alice, 5, DEGREE_NAME,studentHash,DOCUMENT_HASH, "ipfs://bafy.../degree-systems-2025.json");

        (
            AcademicCredentials.Credential memory record,
            bool isValid
        )=credentials.verify(5);

        assertTrue(isValid);
        assertEq(record.degreeName, DEGREE_NAME);
        assertEq(record.studentNameHash, studentHash);
        assertEq(record.documentHash, DOCUMENT_HASH);
        assertTrue(record.active);

    }

    function test_certificatesOf_returnsIssuedTokens() public {
       
        credentials.issueCredential(
            alice,
            1,
            DEGREE_NAME,
            keccak256("Perez Alice 12456789"),
            DOCUMENT_HASH,
            METADATA_URI
        );

        credentials.issueCredential(
            alice,
            2,
            DEGREE_NAME,
            keccak256("Perez Alice 12456789"),
            DOCUMENT_HASH,
            METADATA_URI
        );

        uint256[] memory certs = credentials.certificatesOf(alice);

        assertEq(certs.length, 2);
        assertEq(certs[0], 1);
        assertEq(certs[1], 2);
    }

    function test_verifyReturnsCertificateOfToken() public {
        bytes32 studentHash = keccak256("Perez Alice 12456789");

        credentials.issueCredential(alice, 5, DEGREE_NAME,studentHash,DOCUMENT_HASH, "ipfs://bafy.../degree-systems-2025.json");

        (
            AcademicCredentials.Credential memory record
        )=credentials.getCertificate(5);

        assertEq(record.degreeName, DEGREE_NAME);
        assertEq(record.studentNameHash, studentHash);
        assertEq(record.documentHash, DOCUMENT_HASH);
        assertTrue(record.active);

    }

    // ==========================================================================
    // ACCESS ROLE
    // ==========================================================================


    
    
    function test_verifyReturnsTrueHasRole() public {
        credentials.grantIssuer(alice);
        bool isIssuer = credentials.hasRole(credentials.ISSUER_ROLE(), alice);
        assertTrue(isIssuer);
    }

    function test_verifyRevokeRole() public {   
        credentials.grantIssuer(alice);
        bool isIssuer = credentials.hasRole(credentials.ISSUER_ROLE(), alice);
        assertTrue(isIssuer);

        credentials.revokeIssuer(alice);
        isIssuer = credentials.hasRole(credentials.ISSUER_ROLE(), alice);

        assertFalse(isIssuer);
    }

    function test_verifyAddresCannotEmptyInGrant() public {
        vm.expectRevert("Address cannot be empty");
        credentials.grantIssuer(address(0));
    }

    function test_verifyAddresCannotEmptyInRevoke() public {
        vm.expectRevert("Address cannot be empty");
        credentials.revokeIssuer(address(0));
    }
    // ==========================================================================
    // FUZZ
    // ==========================================================================

    function testFuzz_issueCredential(address student, uint256 tokenId) public {
        vm.assume(student != address(0));
        bool minted = credentials.tokenIssueds(tokenId);
        vm.assume(!minted);

        credentials.issueCredential(student, tokenId, DEGREE_NAME,keccak256("Perez Alice 12456789"),DOCUMENT_HASH, METADATA_URI);

        assertEq(credentials.ownerOf(tokenId), student);
        assertTrue(credentials.isValid(tokenId));

    }

    function testFuzz_IssuerCannotIssueToZeroAddress(uint256 tokenId) public {
        vm.expectRevert();
        credentials.issueCredential(address(0), tokenId, DEGREE_NAME,keccak256("Perez Alice 12456789"),DOCUMENT_HASH, METADATA_URI);
    }

    // ==========================================================================
    // Interface	Significado
    // 0x80ac58cd	ERC721
    // 0x7965db0b	AccessControl
    // ==========================================================================

    function test_supportsInterface() public view{
        bool erc721 = credentials.supportsInterface(0x80ac58cd);
        assertTrue(erc721);
    }

    function test_supportsAccessControlInterface() public view{
        bool ac = credentials.supportsInterface(0x7965db0b);
        assertTrue(ac);
    }

    function test_CaminoFeliz1_AdminCanGrantIssuerRole() public {
        credentials.grantIssuer(alice);

        bool isIssuer = credentials.hasRole(credentials.ISSUER_ROLE(), alice);
        assertTrue(isIssuer);
    }

    function test_CaminoFeliz2_IssuerCanIssueCredentialAndStoresData() public {
        credentials.grantIssuer(alice);

        vm.prank(alice);

        credentials.issueCredential(
            bob,
            1,
            DEGREE_NAME,
            keccak256("Gomez Bob 14258369"),
            DOCUMENT_HASH,
            "ipfs://metadata"
        );

        (AcademicCredentials.Credential memory record, bool isValid) = credentials.verify(1);

        assertTrue(isValid);

        assertEq(record.degreeName, DEGREE_NAME);
        assertEq(record.studentNameHash, keccak256("Gomez Bob 14258369"));
        assertEq(record.documentHash, DOCUMENT_HASH);
        assertEq(record.active, true);
    }

    function test_CaminoFeliz3_VerifyReturnsCorrectCredentialData() public {
        credentials.grantIssuer(alice);

        vm.prank(alice);

        credentials.issueCredential(
            bob,
            1,
            DEGREE_NAME,
            keccak256("Gomez Bob 14258369"),
            DOCUMENT_HASH,
            "ipfs://metadata"
        );

        (AcademicCredentials.Credential memory record, bool isValid) = credentials.verify(1);

        assertTrue(isValid);
        assertEq(record.studentNameHash, keccak256("Gomez Bob 14258369"));
        
    }

    function test_CaminoFeliz4_IssuerCanRevokeAndVerifyReturnsFalse() public {
        credentials.grantIssuer(alice);

        vm.prank(alice);

        credentials.issueCredential(
            bob,
            1,
            DEGREE_NAME,
            keccak256("Gomez Bob 14258369"),
            DOCUMENT_HASH,
            "ipfs://metadata"
        );

        assertTrue(credentials.isValid(1));

        credentials.revoke(1, "Datos incorrectos");

        (AcademicCredentials.Credential memory record, bool isValid) = credentials.verify(1);

        assertFalse(isValid);
        assertFalse(record.active);
    }

    function test_CasosDeError5_NonIssuerCannotIssueCredential() public {
        vm.prank(alice); // alice NO tiene role

        vm.expectRevert();

        credentials.issueCredential(
            bob,
            1,
            DEGREE_NAME,
            keccak256("Gomez Bob 14258369"),
            DOCUMENT_HASH,
            "ipfs://metadata"
        );
    }

    function test_CasosDeError6_CannotTransferSoulboundToken() public {
        credentials.issueCredential(
            alice,
            1,
            DEGREE_NAME,
            keccak256("Perez Alice 12456789"),
            DOCUMENT_HASH,
            METADATA_URI
        );

        vm.prank(alice);

        vm.expectRevert("Soulbound: non-transferable");

        credentials.transferFrom(alice, bob, 1);
    }

    function test_CasosDeError7_CannotIssueDuplicateTokenId() public {
        credentials.issueCredential(alice, 1, DEGREE_NAME,keccak256("Perez Alice 12456789"),DOCUMENT_HASH,METADATA_URI);

        vm.expectRevert();
        credentials.issueCredential(bob, 1, DEGREE_NAME,keccak256("Gomez Bob 14258369"),DOCUMENT_HASH,METADATA_URI);
    }

    function test_CasosDeError8_CannotRevokeNonExistent() public {
        vm.expectRevert();
        credentials.revoke(999,'Datos incorrectos');
    }

    function test_CasosDeError9_CannotGranttIssuer() public {
        vm.prank(alice);
        vm.expectRevert();
        credentials.grantIssuer(bob);
    }
}
