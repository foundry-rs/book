// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

interface PostQuantumVm {
    function signMlDsa65(uint256 privateKey, bytes32 digest) external pure returns (bytes memory signature);
    function publicKeyMlDsa65(uint256 privateKey) external pure returns (bytes memory publicKey, address keyAddr);
    function signSlhDsa128s(bytes calldata privateKey, bytes32 digest) external pure returns (bytes memory signature);
    function publicKeySlhDsa128s(bytes calldata privateKey) external pure returns (bytes32 publicKey, address keyAddr);
    function assertTrue(bool condition) external pure;
}

interface ISignatureVerifier {
    function verify(address signer, bytes32 hash, bytes calldata signature) external view returns (bool);
}

contract PostQuantumTest {
    PostQuantumVm constant vm = PostQuantumVm(address(uint160(uint256(keccak256("hevm cheat code")))));
    ISignatureVerifier constant verifier = ISignatureVerifier(0x5165300000000000000000000000000000000000);

    bytes32 constant DIGEST = keccak256("approve payment #42");

    // [!region ml-dsa]
    function test_signMlDsa65() public view {
        uint256 privateKey = 0xA11CE;

        (, address signer) = vm.publicKeyMlDsa65(privateKey);
        bytes memory signature = vm.signMlDsa65(privateKey, DIGEST);

        vm.assertTrue(verifier.verify(signer, DIGEST, signature));
    }

    // [!endregion ml-dsa]

    // [!region slh-dsa]
    function test_signSlhDsa128s() public view {
        // 64 bytes: SK.seed, SK.prf, PK.seed and PK.root. Only for tests.
        bytes memory privateKey = hex"1212121212121212121212121212121212121212121212121212121212121212"
            hex"12121212121212121212121212121212452f9e710f06109cf7f96dc83e0a4617";

        (, address signer) = vm.publicKeySlhDsa128s(privateKey);
        bytes memory signature = vm.signSlhDsa128s(privateKey, DIGEST);

        vm.assertTrue(verifier.verify(signer, DIGEST, signature));
    }

    // [!endregion slh-dsa]
}
