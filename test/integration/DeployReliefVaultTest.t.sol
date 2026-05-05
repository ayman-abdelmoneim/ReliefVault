// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;
import {Test} from "forge-std/Test.sol";
import {DeployReliefVault} from "../../script/DeployReliefVault.s.sol";
import {ReliefVault} from "../../src/ReliefVault.sol";

error DeployReliefVaultTest__UnsupportedChain();

contract DeployReliefVaultTest is Test {
    function testDeployScriptDeploysReliefVault() public {
        DeployReliefVault deployReliefVault = new DeployReliefVault();

        ReliefVault reliefVault = deployReliefVault.run();
        assertTrue(address(reliefVault) != address(0));
    }

    function testDeployScriptUsesExpectedPriceFeedVersion() public {
        DeployReliefVault deployReliefVault = new DeployReliefVault();
        ReliefVault reliefVault = deployReliefVault.run();

        uint256 version = reliefVault.getVersion();
        if (block.chainid == 1) {
            assertEq(version, 6);
        } else if (block.chainid == 11155111) {
            assertEq(version, 4);
        } else if (block.chainid == 31337) {
            assertEq(version, 0);
        } else {
            revert DeployReliefVaultTest__UnsupportedChain();
        }
    }
}
