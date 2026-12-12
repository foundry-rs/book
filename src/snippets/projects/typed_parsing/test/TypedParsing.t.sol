// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {ParseVm} from "./ParseVm.sol";

ParseVm constant vm = ParseVm(address(uint160(uint256(keccak256("hevm cheat code")))));

struct Item {
    uint256 amount;
    string name;
}

contract TypedParsingTest {
    // [!region json-arrays]
    function testJsonArrays() public pure {
        string memory json =
            '{"owners": ["0x0000000000000000000000000000000000000001"], "deltas": [-5, 10], "tags": ["a", "b"]}';

        address[] memory owners = vm.parseJsonAddressArray(json, ".owners");
        int256[] memory deltas = vm.parseJsonIntArray(json, ".deltas");
        string[] memory tags = vm.parseJsonStringArray(json, ".tags");

        vm.assertEq(owners[0], address(1));
        vm.assertEq(deltas[0], -5);
        vm.assertEq(tags[1], "b");
    }
    // [!endregion json-arrays]

    // [!region toml-arrays]
    function testTomlArrays() public pure {
        string memory toml =
            'flags = [true, false]\nroots = ["0x0000000000000000000000000000000000000000000000000000000000000001"]\n';

        bool[] memory flags = vm.parseTomlBoolArray(toml, ".flags");
        bytes32[] memory roots = vm.parseTomlBytes32Array(toml, ".roots");

        vm.assertEq(flags[1], false);
        vm.assertEq(roots[0], bytes32(uint256(1)));
    }
    // [!endregion toml-arrays]

    // [!region default-values]
    function testDefaultValues() public pure {
        string memory json = '{"fee": 30}';

        // The key exists, so its value is returned.
        vm.assertEq(vm.parseJsonUint(json, ".fee", 100), 30);
        // The key does not exist, so the default is returned.
        vm.assertEq(vm.parseJsonUint(json, ".limit", 100), 100);
        vm.assertEq(vm.parseJsonString(json, ".network", "mainnet"), "mainnet");

        address[] memory fallbackOwners = new address[](1);
        fallbackOwners[0] = address(1);
        vm.assertEq(vm.parseJsonAddressArray(json, ".owners", fallbackOwners)[0], address(1));

        // TOML works the same way.
        vm.assertEq(vm.parseTomlUint("fee = 30\n", ".limit", 100), 100);
    }
    // [!endregion default-values]

    // [!region default-value-reverts]
    function testDefaultValueOnlyForMissingKeys() public pure {
        string memory json = '{"fee": null, "name": "pool"}';

        // A key that exists is parsed as usual, even with a default:
        // a null or a value of the wrong type reverts.
        try vm.parseJsonUint(json, ".fee", 100) returns (uint256) {
            revert("expected a revert for null");
        } catch {}
        try vm.parseJsonUint(json, ".name", 100) returns (uint256) {
            revert("expected a revert for a string");
        } catch {}
    }
    // [!endregion default-value-reverts]

    function testMissingParentUsesDefault() public pure {
        vm.assertEq(vm.parseJsonUint('{"fee": 30}', ".pool.fee", 100), 100);
    }

    function testInvalidKeyReverts() public pure {
        // `fee` is not a valid JSONPath (`.fee` is), so the default does not apply.
        try vm.parseJsonUint('{"fee": 30}', "fee", 100) returns (uint256) {
            revert("expected a revert for an invalid key");
        } catch {}
    }

    function testEmptyArrayIsNotMissing() public pure {
        address[] memory fallbackOwners = new address[](1);
        fallbackOwners[0] = address(1);
        vm.assertEq(vm.parseJsonAddressArray('{"owners": []}', ".owners", fallbackOwners).length, 0);
    }

    // [!region toml-type]
    function testParseTomlType() public pure {
        string memory toml = '[item]\nname = "widget"\namount = 42\n';

        // Fields are encoded in the order of the type description, not the TOML key order.
        Item memory item = abi.decode(vm.parseTomlType(toml, ".item", "Item(uint256 amount,string name)"), (Item));

        vm.assertEq(item.amount, 42);
        vm.assertEq(item.name, "widget");
    }
    // [!endregion toml-type]

    function testParseTomlTypeWholeDocument() public pure {
        Item memory item = abi.decode(vm.parseTomlType('amount = 5\nname = "w"\n', "Item(uint256 amount,string name)"), (Item));
        vm.assertEq(item.amount, 5);
    }

    // [!region toml-type-array]
    function testParseTomlTypeArray() public pure {
        string memory toml = '[[items]]\namount = 1\nname = "a"\n\n[[items]]\namount = 2\nname = "b"\n';

        Item[] memory items =
            abi.decode(vm.parseTomlTypeArray(toml, ".items", "Item(uint256 amount,string name)"), (Item[]));

        vm.assertEq(items.length, 2);
        vm.assertEq(items[1].name, "b");
    }
    // [!endregion toml-type-array]
}
