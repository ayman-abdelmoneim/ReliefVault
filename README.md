# ReliefVault

ReliefVault is a Solidity and Foundry portfolio project that implements a simple ETH donation vault with a minimum USD donation requirement powered by a Chainlink-compatible ETH/USD price feed.

The project is designed as an educational V1 implementation. It demonstrates constructor-based configuration, custom errors, events, Foundry tests, deployment scripts, and local mock price feeds for Anvil.

## Project Status

ReliefVault is currently a V1 educational portfolio project.

It is not production-ready and has not been audited. The goal of this version is to demonstrate core Solidity and Foundry development skills through a small but well-tested smart contract system.

ReliefVault V1 is inspired by the common FundMe learning pattern and is structured as a personal portfolio implementation with custom naming, events, tests, deployment configuration, and documentation.

## Features

- Accepts ETH donations through a public `donate()` function.
- Enforces a minimum donation amount based on USD value.
- Uses a Chainlink-compatible ETH/USD price feed.
- Supports direct ETH transfers through `receive()`.
- Supports ETH transfers with unknown calldata through `fallback()`.
- Tracks the total amount donated by each donor.
- Allows only the owner to withdraw collected ETH.
- Emits events for successful donations and withdrawals.
- Uses custom errors for gas-efficient reverts.
- Uses immutable configuration for the owner and price feed.
- Includes deployment configuration for Mainnet, Sepolia, and Anvil.
- Uses a mock price feed for local Anvil testing.

## Core Contracts

| File | Description |
| --- | --- |
| `src/ReliefVault.sol` | Main donation vault contract. Handles donations, withdrawals, events, and donor tracking. |
| `src/PriceConverter.sol` | Library used to convert ETH amounts into USD value using a Chainlink-compatible price feed. |
| `script/HelperConfig.s.sol` | Selects the correct price feed configuration based on the current chain. Deploys a mock price feed on Anvil. |
| `script/DeployReliefVault.s.sol` | Deployment script for the ReliefVault contract. |

## How It Works

1. A user sends ETH to the contract using `donate()`, a direct ETH transfer, or a fallback call with ETH.
2. The contract uses the configured price feed to calculate the USD value of the sent ETH.
3. If the USD value is below the minimum requirement, the transaction reverts.
4. If the donation is valid, the contract records the donor's total donated amount.
5. The contract emits a `DonationReceived` event.
6. The owner can withdraw all ETH stored in the vault.
7. A successful withdrawal emits a `FundsWithdrawn` event.

## Minimum Donation

The minimum donation is set to:

```solidity
uint256 public constant MINIMUM_USD = 5e18;
```

This represents 5 USD using 18 decimals.

## Events

### DonationReceived

Emitted when a donation is successfully received.

```solidity
event DonationReceived(address indexed donor, uint256 amount);
```

- `donor`: The address that sent the donation.
- `amount`: The donated ETH amount in wei.

### FundsWithdrawn

Emitted when the owner successfully withdraws vault funds.

```solidity
event FundsWithdrawn(address indexed owner, uint256 amount);
```

- `owner`: The address that received the withdrawn funds.
- `amount`: The withdrawn ETH amount in wei.

## Testing

This project uses Foundry for testing.

Run all tests:

```bash
forge test
```

Run tests with verbose output:

```bash
forge test -vvv
```

Run coverage:

```bash
forge coverage
```

Current test status:

```text
23 tests passed
0 failed
0 skipped
```

Current coverage highlights:

```text
src/ReliefVault.sol
- Lines:      96.97%
- Statements: 96.15%
- Branches:   80.00%
- Functions: 100.00%
```

## Test Coverage Includes

The test suite covers:

- Constructor configuration.
- Invalid price feed protection.
- Minimum donation enforcement.
- Donation tracking.
- Multiple donations from the same donor.
- Multiple donors.
- Vault balance changes after donations.
- Donor balance changes after donations.
- Owner-only withdrawal protection.
- Empty vault withdrawal protection.
- Owner withdrawal behavior.
- Donation events.
- Withdrawal events.
- Direct ETH transfers through `receive()`.
- Unknown calldata ETH transfers through `fallback()`.
- Deployment script behavior.
- Expected price feed version per supported network.

## Local Development

### Requirements

- Foundry
- Git

### Clone the repository

```bash
git clone <your-repository-url>
cd ReliefVault
```

### Install dependencies

```bash
forge install
```

### Build

```bash
forge build
```

### Format

```bash
forge fmt
```

### Test

```bash
forge test
```

## Local Deployment With Anvil

Start a local Anvil node:

```bash
anvil
```

Deploy locally:

```bash
forge script script/DeployReliefVault.s.sol:DeployReliefVault \
  --rpc-url http://127.0.0.1:8545 \
  --broadcast \
  --private-key <ANVIL_PRIVATE_KEY>
```

The helper configuration deploys a local mock price feed when running on Anvil.

## Testnet Deployment

Example Sepolia deployment command:

```bash
forge script script/DeployReliefVault.s.sol:DeployReliefVault \
  --rpc-url $SEPOLIA_RPC_URL \
  --broadcast \
  --account <ACCOUNT_NAME> \
  -vvvv
```

Never commit private keys, RPC URLs, or wallet secrets to the repository.

## Supported Networks

| Network | Chain ID | Price Feed |
| --- | --- | --- |
| Ethereum Mainnet | 1 | ETH/USD Chainlink-compatible feed |
| Sepolia | 11155111 | ETH/USD Chainlink-compatible feed |
| Anvil | 31337 | Local MockV3Aggregator |

Unsupported chains revert during helper configuration.

## Design Notes

ReliefVault V1 keeps the design intentionally simple.

The contract tracks total donations per donor, but it does not store a list of all donors. This avoids unnecessary storage complexity for the first version.

The donation record represents the total amount donated by each address over time. It is not reset when the owner withdraws funds.

The owner can withdraw all ETH stored in the vault. This is suitable for the educational V1 design, but a production donation system would likely need stronger fund management controls.

## Security Notes

This project is not audited and should not be used in production.

Known limitations:

- No stale price feed protection.
- No multi-signature withdrawal mechanism.
- No role-based access control beyond a single owner.
- No cause-based donation tracking in V1.
- No emergency pause mechanism.
- No donor list enumeration.
- No production-grade accounting or reporting system.

## Future Improvements

Possible improvements for future versions:

- Add cause-based donations.
- Track total donations per cause.
- Add stale price feed checks.
- Add richer event data for off-chain indexing.
- Add a donor count or donor registry if needed.
- Add multi-signature withdrawal support.
- Add pause functionality.
- Add more detailed deployment documentation.
- Add frontend integration.
- Add integration tests on forked networks.

## What This Project Demonstrates

This project demonstrates:

- Solidity contract structure.
- Foundry testing workflow.
- Custom errors.
- Events and event testing.
- Constructor-based dependency injection.
- Chainlink-compatible price feed usage.
- Mock contracts for local testing.
- Deployment scripts.
- Network-specific helper configuration.
- Basic access control.
- Clear documentation for a beginner portfolio project.

## License

This project is licensed under the MIT License.
