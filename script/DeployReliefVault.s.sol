// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;
import {Script} from "forge-std/Script.sol";
import {ReliefVault} from "../src/ReliefVault.sol";
import {HelperConfig} from "./HelperConfig.s.sol";

contract DeployReliefVault is Script {
    ReliefVault public reliefVault;

    function run() public returns (ReliefVault) {
        HelperConfig helperConfig = new HelperConfig();
        address ethUsdPriceFeed = helperConfig.activeNetworkConfig();

        vm.startBroadcast();
        reliefVault = new ReliefVault(ethUsdPriceFeed);
        vm.stopBroadcast();
        return reliefVault;
    }
}
