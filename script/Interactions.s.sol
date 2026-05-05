// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Script} from "forge-std/Script.sol";
import {ReliefVault} from "../src/ReliefVault.sol";

contract DonateReliefVault is Script {
    uint256 private constant SEND_VALUE = 0.01 ether;

    function run() external {
        address reliefVaultAddress = vm.envAddress("RELIEF_VAULT_ADDRESS");
        donateToReliefVault(reliefVaultAddress);
    }

    function donateToReliefVault(address reliefVaultAddress) public {
        vm.startBroadcast();
        ReliefVault(payable(reliefVaultAddress)).donate{value: SEND_VALUE}();
        vm.stopBroadcast();
    }
}

contract WithdrawReliefVault is Script {
    function run() external {
        address reliefVaultAddress = vm.envAddress("RELIEF_VAULT_ADDRESS");
        withdrawFromReliefVault(reliefVaultAddress);
    }

    function withdrawFromReliefVault(address reliefVaultAddress) public {
        vm.startBroadcast();
        ReliefVault(payable(reliefVaultAddress)).withdraw();
        vm.stopBroadcast();
    }
}
