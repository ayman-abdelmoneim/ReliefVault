// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test} from "forge-std/Test.sol";
import {ReliefVault} from "../../src/ReliefVault.sol";
import {DeployReliefVault} from "../../script/DeployReliefVault.s.sol";
import {DonateReliefVault, WithdrawReliefVault} from "../../script/Interactions.s.sol";

contract InteractionsTest is Test {
    ReliefVault private reliefVault;
    DeployReliefVault private deployReliefVault;

    uint256 private constant SEND_VALUE = 0.01 ether;

    function setUp() public {
        deployReliefVault = new DeployReliefVault();
        reliefVault = deployReliefVault.run();
    }

    function testUserCanDonateAndOwnerCanWithdrawThroughInteractionScripts() public {
        DonateReliefVault donateReliefVault = new DonateReliefVault();
        WithdrawReliefVault withdrawReliefVault = new WithdrawReliefVault();

        uint256 startingReliefVaultBalance = address(reliefVault).balance;

        donateReliefVault.donateToReliefVault(address(reliefVault));

        uint256 reliefVaultBalanceAfterDonation = address(reliefVault).balance;

        assertEq(reliefVaultBalanceAfterDonation, startingReliefVaultBalance + SEND_VALUE);

        address owner = reliefVault.getOwner();
        uint256 amountToWithdraw = address(reliefVault).balance;
        uint256 startingOwnerBalance = owner.balance;

        withdrawReliefVault.withdrawFromReliefVault(address(reliefVault));

        uint256 endingReliefVaultBalance = address(reliefVault).balance;
        uint256 endingOwnerBalance = owner.balance;

        assertEq(endingReliefVaultBalance, 0);
        assertEq(endingOwnerBalance, startingOwnerBalance + amountToWithdraw);
    }
}
