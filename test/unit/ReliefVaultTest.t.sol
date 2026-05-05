// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test} from "forge-std/Test.sol";
import {MockV3Aggregator} from "@chainlink/contracts/src/v0.8/tests/MockV3Aggregator.sol";
import {
    ReliefVault,
    ReliefVault__NotOwner,
    ReliefVault__MinimumDonationNotMet,
    ReliefVault__InvalidPriceFeed,
    ReliefVault__NoFundsAvailable
} from "../../src/ReliefVault.sol";

contract ReliefVaultTest is Test {
    // =============================================================
    // Test State
    // =============================================================

    ReliefVault private reliefVault;
    MockV3Aggregator private s_priceFeed;

    event DonationReceived(address indexed donor, uint256 amount);
    event FundsWithdrawn(address indexed owner, uint256 amount);

    address private USER = makeAddr("User");
    uint256 private constant STARTING_BALANCE = 10 ether;
    uint256 private constant SEND_VALUE = 0.01 ether;

    uint8 private constant PRICE_FEED_DECIMALS = 8;
    int256 private constant ETH_USD_PRICE = 2000e8;

    // =============================================================
    // Test Setup
    // =============================================================

    receive() external payable {}

    function setUp() public {
        vm.deal(USER, STARTING_BALANCE);

        s_priceFeed = new MockV3Aggregator(PRICE_FEED_DECIMALS, ETH_USD_PRICE);
        reliefVault = new ReliefVault(address(s_priceFeed));
    }

    // =============================================================
    // Constructor & Configuration Tests
    // =============================================================

    function testConstructorRevertsIfPriceFeedIsZero() public {
        vm.expectRevert(ReliefVault__InvalidPriceFeed.selector);
        new ReliefVault(address(0));
    }

    function testConstructorSetsOwnerToDeployer() public view {
        assertEq(reliefVault.getOwner(), address(this));
    }

    function testMinimumUsdIsFiveDollars() public view {
        assertEq(reliefVault.MINIMUM_USD(), 5e18);
    }

    function testPriceFeedVersionIsAccurate() public view {
        uint256 version = reliefVault.getVersion();
        assertEq(version, 0);
    }

    function testGetPriceFeedReturnsConfiguredPriceFeed() public view {
        assertEq(address(reliefVault.getPriceFeed()), address(s_priceFeed));
    }

    // =============================================================
    // Donation Tests
    // =============================================================

    function testDonateRevertsWhenDonationBelowMinimumUsd() public {
        vm.prank(USER);
        vm.expectRevert(ReliefVault__MinimumDonationNotMet.selector);
        reliefVault.donate{value: 1 wei}();
    }

    function testDonateRecordsDonorContribution() public {
        vm.prank(USER);
        reliefVault.donate{value: SEND_VALUE}();

        uint256 amountDonated = reliefVault.getAmountDonatedBy(USER);

        assertEq(amountDonated, SEND_VALUE);
    }

    function testDonateAccumulatesMultipleDonationsFromSameDonor() public {
        vm.startPrank(USER);

        reliefVault.donate{value: SEND_VALUE}();
        reliefVault.donate{value: SEND_VALUE}();

        vm.stopPrank();

        uint256 amountDonated = reliefVault.getAmountDonatedBy(USER);

        assertEq(amountDonated, SEND_VALUE * 2);
    }

    function testMultipleDonorsCanDonateAndAreTrackedSeparately() public {
        uint160 numberOfDonors = 5;
        uint160 startingDonorIndex = 1;

        uint256 startingVaultBalance = address(reliefVault).balance;

        for (uint160 i = startingDonorIndex; i < numberOfDonors + startingDonorIndex; i++) {
            address donor = address(i);

            hoax(donor, SEND_VALUE);
            reliefVault.donate{value: SEND_VALUE}();

            assertEq(reliefVault.getAmountDonatedBy(donor), SEND_VALUE);
        }

        uint256 endingVaultBalance = address(reliefVault).balance;

        assertEq(endingVaultBalance, startingVaultBalance + uint256(numberOfDonors) * SEND_VALUE);
    }

    function testDonateIncreasesVaultBalance() public {
        uint256 startingVaultBalance = address(reliefVault).balance;

        vm.prank(USER);
        reliefVault.donate{value: SEND_VALUE}();

        uint256 endingVaultBalance = address(reliefVault).balance;

        assertEq(endingVaultBalance, startingVaultBalance + SEND_VALUE);
    }

    function testDonateReducesDonorBalanceByDonationAmount() public {
        uint256 startingDonorBalance = USER.balance;

        vm.prank(USER);
        reliefVault.donate{value: SEND_VALUE}();

        uint256 endingDonorBalance = USER.balance;

        assertEq(endingDonorBalance, startingDonorBalance - SEND_VALUE);
    }

    function testDonateEmitsDonationReceivedEvent() public {
        vm.expectEmit(true, false, false, true, address(reliefVault));
        emit DonationReceived(USER, SEND_VALUE);

        vm.prank(USER);
        reliefVault.donate{value: SEND_VALUE}();
    }

    // =============================================================
    // Withdraw Tests
    // =============================================================

    function testNonOwnerCannotWithdraw() public {
        vm.prank(USER);
        vm.expectRevert(ReliefVault__NotOwner.selector);
        reliefVault.withdraw();
    }

    function testWithdrawRevertsWhenVaultHasNoFunds() public {
        vm.expectRevert(ReliefVault__NoFundsAvailable.selector);
        reliefVault.withdraw();
    }

    function testOwnerWithdrawEmptiesVaultBalance() public {
        uint256 startingVaultBalance = address(reliefVault).balance;

        vm.prank(USER);
        reliefVault.donate{value: SEND_VALUE}();

        uint256 balanceAfterDonation = address(reliefVault).balance;
        assertEq(balanceAfterDonation, startingVaultBalance + SEND_VALUE);

        reliefVault.withdraw();

        uint256 endingVaultBalance = address(reliefVault).balance;
        assertEq(endingVaultBalance, 0);
    }

    function testWithdrawSendsFundsToOwner() public {
        address owner = reliefVault.getOwner();

        vm.prank(USER);
        reliefVault.donate{value: SEND_VALUE}();

        uint256 startingOwnerBalance = owner.balance;
        uint256 startingVaultBalance = address(reliefVault).balance;

        reliefVault.withdraw();

        uint256 endingOwnerBalance = owner.balance;
        uint256 endingVaultBalance = address(reliefVault).balance;

        assertEq(endingOwnerBalance - startingOwnerBalance, startingVaultBalance);
        assertEq(endingVaultBalance, 0);
    }

    function testWithdrawEmitsFundsWithdrawnEvent() public {
        vm.prank(USER);
        reliefVault.donate{value: SEND_VALUE}();

        address owner = reliefVault.getOwner();
        uint256 amountToWithdraw = address(reliefVault).balance;

        vm.expectEmit(true, false, false, true, address(reliefVault));
        emit FundsWithdrawn(owner, amountToWithdraw);

        vm.prank(owner);
        reliefVault.withdraw();
    }

    // =============================================================
    // Receive & Fallback Tests
    // =============================================================

    function testReceiveRecordsDirectEthDonation() public {
        uint256 startingDonation = reliefVault.getAmountDonatedBy(USER);

        vm.prank(USER);
        (bool success,) = address(reliefVault).call{value: SEND_VALUE}("");
        assertTrue(success);

        uint256 endingDonation = reliefVault.getAmountDonatedBy(USER);
        assertEq(endingDonation - startingDonation, SEND_VALUE);
    }

    function testReceiveEmitsDonationReceivedEvent() public {
        vm.expectEmit(true, false, false, true, address(reliefVault));
        emit DonationReceived(USER, SEND_VALUE);

        vm.prank(USER);
        (bool success,) = address(reliefVault).call{value: SEND_VALUE}("");

        assertTrue(success);
    }

    function testFallbackRecordsDonationWithUnknownCalldata() public {
        uint256 startingDonation = reliefVault.getAmountDonatedBy(USER);

        vm.prank(USER);
        (bool success,) = address(reliefVault).call{value: SEND_VALUE}(abi.encodeWithSignature("unknownFunction()"));
        assertTrue(success);

        uint256 endingDonation = reliefVault.getAmountDonatedBy(USER);
        assertEq(endingDonation - startingDonation, SEND_VALUE);
    }

    function testFallbackEmitsDonationReceivedEventWithUnknownCalldata() public {
        vm.expectEmit(true, false, false, true, address(reliefVault));
        emit DonationReceived(USER, SEND_VALUE);

        vm.prank(USER);
        (bool success,) = address(reliefVault).call{value: SEND_VALUE}(abi.encodeWithSignature("unknownFunction()"));

        assertTrue(success);
    }
}
