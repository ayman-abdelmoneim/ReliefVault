// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";
import {PriceConverter} from "./PriceConverter.sol";

error ReliefVault__NotOwner();
error ReliefVault__MinimumDonationNotMet();
error ReliefVault__WithdrawFailed();
error ReliefVault__InvalidPriceFeed();
error ReliefVault__NoFundsAvailable();

/// @title ReliefVault
/// @notice A simple ETH donation vault with a minimum USD donation requirement.
/// @dev This is an educational portfolio contract and is not production-ready.
contract ReliefVault {
    using PriceConverter for uint256;

    uint256 public constant MINIMUM_USD = 5e18;

    /// @notice Emitted when a donation is successfully received.
    /// @param donor The address that sent the donation.
    /// @param amount The donated ETH amount in wei.
    event DonationReceived(address indexed donor, uint256 amount);

    /// @notice Emitted when the owner successfully withdraws vault funds.
    /// @param owner The address that received the withdrawn funds.
    /// @param amount The withdrawn ETH amount in wei.
    event FundsWithdrawn(address indexed owner, uint256 amount);

    address private immutable i_owner;
    AggregatorV3Interface private immutable i_priceFeed;

    mapping(address donor => uint256 amountDonated) private s_donorToAmountDonated;

    modifier onlyOwner() {
        if (i_owner != msg.sender) {
            revert ReliefVault__NotOwner();
        }
        _;
    }

    /// @notice Initializes the vault with an ETH/USD price feed.
    /// @param priceFeed The Chainlink-compatible ETH/USD price feed address.
    constructor(address priceFeed) {
        if (priceFeed == address(0)) {
            revert ReliefVault__InvalidPriceFeed();
        }

        i_owner = msg.sender;
        i_priceFeed = AggregatorV3Interface(priceFeed);
    }

    /// @notice Handles direct ETH transfers with empty calldata as donations.
    receive() external payable {
        donate();
    }

    /// @notice Handles ETH transfers with unknown calldata as donations.
    fallback() external payable {
        donate();
    }

    /// @notice Allows users to donate ETH if it meets the minimum USD requirement.
    /// @dev Uses the configured price feed to convert the donated ETH amount to USD.
    function donate() public payable {
        if (msg.value.getConversionRate(i_priceFeed) < MINIMUM_USD) {
            revert ReliefVault__MinimumDonationNotMet();
        }

        s_donorToAmountDonated[msg.sender] += msg.value;
        emit DonationReceived(msg.sender, msg.value);
    }

    /// @notice Allows the owner to withdraw all ETH stored in the vault.
    /// @dev Reverts if the vault balance is zero or if the ETH transfer fails.
    function withdraw() external onlyOwner {
        uint256 amount = address(this).balance;
        if (amount == 0) {
            revert ReliefVault__NoFundsAvailable();
        }
        (bool callSuccess,) = payable(i_owner).call{value: amount}("");

        if (!callSuccess) {
            revert ReliefVault__WithdrawFailed();
        }

        emit FundsWithdrawn(i_owner, amount);
    }

    /// @notice Returns the address of the vault owner.
    /// @return The owner address.
    function getOwner() external view returns (address) {
        return i_owner;
    }

    /// @notice Returns the configured price feed contract.
    /// @return The Chainlink-compatible price feed interface.
    function getPriceFeed() external view returns (AggregatorV3Interface) {
        return i_priceFeed;
    }

    /// @notice Returns the version of the configured price feed.
    /// @return The price feed version.
    function getVersion() external view returns (uint256) {
        return i_priceFeed.version();
    }

    /// @notice Returns the total ETH amount donated by a specific donor.
    /// @param donor The address of the donor to query.
    /// @return The total donated ETH amount in wei.
    function getAmountDonatedBy(address donor) external view returns (uint256) {
        return s_donorToAmountDonated[donor];
    }
}
