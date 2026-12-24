// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

interface IZoneFactory {
    struct CreateZoneParams {
        address initialToken;
        bool accessMode;
        bool gatewayMode;
        address[] allowedAccounts;
        address[] zoneGateways;
        address admin;
        address[] sequencers;
        uint8 threshold;
        string rpcUrl;
    }

    function createZone(CreateZoneParams calldata params) external returns (uint32 zoneId, address portal);
}

interface IZonePortal {
    function depositCount() external view returns (uint64);
}

interface ITIP20 {
    function balanceOf(address account) external view returns (uint256);
    function transfer(address to, uint256 amount) external returns (bool);
}

contract ZoneDepositTest {
    IZoneFactory constant FACTORY = IZoneFactory(0x5aF2000000000000000000000000000000000000);
    ITIP20 constant PATH_USD = ITIP20(0x20C0000000000000000000000000000000000000);

    IZonePortal portal;

    function setUp() public {
        IZoneFactory.CreateZoneParams memory params;
        params.initialToken = address(PATH_USD);
        params.admin = address(this);
        params.sequencers = new address[](1);
        params.sequencers[0] = address(this);
        params.threshold = 1;

        (, address created) = FACTORY.createZone(params);
        portal = IZonePortal(created);
    }

    function test_transferDepositsIntoZone() public {
        // Zone 1, key version 1
        PATH_USD.transfer(0x00000001fCFCFCfcFCFcFcfCfC01000000000000, 1e6);

        require(portal.depositCount() == 1, "no deposit queued");
        require(PATH_USD.balanceOf(address(portal)) == 1e6, "portal not paid");
    }
}
