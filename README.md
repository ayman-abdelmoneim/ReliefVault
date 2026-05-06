# ReliefVault

ReliefVault is a Solidity and Foundry portfolio project that implements a simple ETH donation vault with a minimum USD donation requirement.

The contract accepts ETH, checks the donated value against an ETH/USD price feed, tracks how much each address has donated, and allows the owner to withdraw the vault balance.

This is an educational V1 project. It is inspired by the common FundMe learning pattern, but rebuilt as a personal implementation with custom naming, events, custom errors, NatSpec, deployment configuration, interaction scripts, tests, CI, and documentation.

## Project Status

ReliefVault V1 is not production-ready and has not been audited.

The goal is to demonstrate beginner Solidity and Foundry skills in a clear, reviewable project. It should be treated as a portfolio and learning project, not real-world charity infrastructure.

## Features

- Accept ETH donations through `donate()`.
- Accept direct ETH transfers through `receive()`.
- Accept ETH transfers with unknown calldata through `fallback()`.
- Enforce a minimum donation of 5 USD using an ETH/USD price feed.
- Track total donated ETH per donor address.
- Allow only the owner to withdraw all vault funds.
- Emit events for successful donations and withdrawals.
- Use custom errors for clearer and more gas-efficient reverts.
- Use immutable owner and price feed configuration.
- Use a local mock price feed on Anvil.
- Include unit tests, integration tests, deployment scripts, interaction scripts, and CI checks.

## Architecture

| File | Purpose |
| --- | --- |
| `src/ReliefVault.sol` | Main vault contract. Handles donations, withdrawals, donor accounting, events, and access control. |
| `src/PriceConverter.sol` | Library that converts ETH amounts to USD value through a Chainlink-compatible price feed. |
| `script/DeployReliefVault.s.sol` | Deploys `ReliefVault` using the active network configuration. |
| `script/HelperConfig.s.sol` | Selects the ETH/USD price feed for the current chain ID. Deploys `MockV3Aggregator` on Anvil. |
| `script/Interactions.s.sol` | Contains scripts for donating to and withdrawing from an already deployed `ReliefVault`. |
| `test/unit/ReliefVaultTest.t.sol` | Unit tests for constructor behavior, donations, withdrawals, events, `receive`, and `fallback`. |
| `test/integration/DeployReliefVaultTest.t.sol` | Integration tests for the deployment script and selected price feed version. |
| `test/integration/InteractionsTest.t.sol` | Integration test for donation and withdrawal through the interaction scripts. |
| `.github/workflows/test.yml` | GitHub Actions workflow for Foundry format, build, and test checks. |

## How It Works

1. A user sends ETH through `donate()`, a plain ETH transfer, or a fallback call with ETH.
2. `ReliefVault` asks `PriceConverter` to convert the donated ETH amount into a USD value.
3. If the value is below `MINIMUM_USD`, the donation reverts.
4. If the donation is valid, the contract adds the ETH amount to the donor's total.
5. The contract emits `DonationReceived`.
6. The owner can call `withdraw()` to transfer the full contract balance to the owner address.
7. A successful withdrawal emits `FundsWithdrawn`.

The minimum donation is defined as:

```solidity
uint256 public constant MINIMUM_USD = 5e18;
```

That represents 5 USD with 18 decimals.

## Requirements

- Git
- Foundry
- An RPC URL for Sepolia deployment
- A funded Sepolia account if deploying to Sepolia

## Quickstart

Clone the repository with submodules:

```bash
git clone --recurse-submodules https://github.com/ayman-abdelmoneim/ReliefVault.git
cd ReliefVault
```

If the repository was cloned without submodules:

```bash
git submodule update --init --recursive
```

Build the project:

```bash
forge build
```

Run the test suite:

```bash
forge test
```

## Environment Variables

The repository includes `.env.example`:

```bash
SEPOLIA_RPC_URL=
MAINNET_RPC_URL=
RELIEF_VAULT_ADDRESS=
ETHERSCAN_API_KEY=
```

Create a local `.env` file when needed:

```bash
cp .env.example .env
```

Use these variables for local configuration:

| Variable | Used for |
| --- | --- |
| `SEPOLIA_RPC_URL` | RPC endpoint for Sepolia deployment and Sepolia script runs. |
| `MAINNET_RPC_URL` | RPC endpoint for Mainnet configuration or future fork usage. Mainnet deployment is not part of this V1 README. |
| `RELIEF_VAULT_ADDRESS` | Address of an already deployed `ReliefVault` used by the interaction scripts. |
| `ETHERSCAN_API_KEY` | Optional Etherscan API key for contract verification. |

Do not commit `.env`. It is ignored by Git and should only contain local secrets or local deployment configuration.

## Build, Test, Format, Coverage

Format check:

```bash
forge fmt --check
```

Build:

```bash
forge build
```

Run tests:

```bash
forge test
```

Run coverage summary:

```bash
forge coverage --report summary
```

Current local test result:

```text
24 tests passed, 0 failed, 0 skipped
```

Coverage snapshot from `forge coverage --report summary`:

```text
src/ReliefVault.sol      96.97% lines, 96.15% statements, 80.00% branches, 100.00% functions
src/PriceConverter.sol  100.00% lines, 100.00% statements, 100.00% functions
Total                   79.27% lines, 79.17% statements, 41.67% branches, 80.95% functions
```

The total coverage includes scripts and helper configuration, so it should be read as a development snapshot rather than a production quality claim.

## Local Deployment With Anvil

Start a local Anvil node:

```bash
anvil
```

In another terminal, deploy `ReliefVault`:

```bash
forge script script/DeployReliefVault.s.sol:DeployReliefVault \
  --rpc-url http://127.0.0.1:8545 \
  --private-key <ANVIL_PRIVATE_KEY> \
  --broadcast
```

On Anvil, `HelperConfig.s.sol` deploys a local `MockV3Aggregator` and passes that mock price feed into the `ReliefVault` constructor.

After deployment, copy the deployed `ReliefVault` address into `RELIEF_VAULT_ADDRESS` before using the interaction scripts.

## Interaction Scripts

`script/Interactions.s.sol` contains two scripts:

| Script contract | Purpose |
| --- | --- |
| `DonateReliefVault` | Sends `0.01 ether` to `donate()` on an already deployed `ReliefVault`. |
| `WithdrawReliefVault` | Calls `withdraw()` on an already deployed `ReliefVault`. |

Both `run()` functions read the target contract from:

```solidity
vm.envAddress("RELIEF_VAULT_ADDRESS")
```

The interaction scripts do not deploy `ReliefVault`. They require `RELIEF_VAULT_ADDRESS` to point to an existing deployment.

Donate on Anvil:

```bash
RELIEF_VAULT_ADDRESS=<DEPLOYED_RELIEF_VAULT_ADDRESS> \
forge script script/Interactions.s.sol:DonateReliefVault \
  --rpc-url http://127.0.0.1:8545 \
  --private-key <ANVIL_PRIVATE_KEY> \
  --broadcast
```

Withdraw on Anvil:

```bash
RELIEF_VAULT_ADDRESS=<DEPLOYED_RELIEF_VAULT_ADDRESS> \
forge script script/Interactions.s.sol:WithdrawReliefVault \
  --rpc-url http://127.0.0.1:8545 \
  --private-key <OWNER_ANVIL_PRIVATE_KEY> \
  --broadcast
```

The withdraw script must be run by the owner account. In this project, the owner is the account that deployed `ReliefVault`.

## Sepolia Deployment

`DeployReliefVault.s.sol` deploys a new `ReliefVault`.

`HelperConfig.s.sol` selects the configured Sepolia ETH/USD price feed when the chain ID is `11155111`.

Example Sepolia deployment:

```bash
forge script script/DeployReliefVault.s.sol:DeployReliefVault \
  --rpc-url "$SEPOLIA_RPC_URL" \
  --account <FOUNDRY_ACCOUNT_NAME> \
  --broadcast \
  -vvvv
```

Optional verification:

```bash
forge script script/DeployReliefVault.s.sol:DeployReliefVault \
  --rpc-url "$SEPOLIA_RPC_URL" \
  --account <FOUNDRY_ACCOUNT_NAME> \
  --broadcast \
  --verify \
  --etherscan-api-key "$ETHERSCAN_API_KEY" \
  -vvvv
```

Verified Sepolia deployment:

- Contract: `ReliefVault`
- Address: [`0xba21365BbD1C64f47DBE93F645655820C3AB8EEE`](https://sepolia.etherscan.io/address/0xba21365BbD1C64f47DBE93F645655820C3AB8EEE)
- Status: Deployed and verified on Etherscan

The interaction scripts were also checked against this Sepolia deployment. `DonateReliefVault` successfully donated `0.01 ETH`, `WithdrawReliefVault` successfully withdrew the vault balance back to the owner, and the final `ReliefVault` balance after withdrawal was `0`.

For a new Sepolia deployment, update `RELIEF_VAULT_ADDRESS` locally before running the interaction scripts.

## Deployments

| Network | Contract | Address | Status |
| --- | --- | --- | --- |
| Sepolia | ReliefVault | [`0xba21365BbD1C64f47DBE93F645655820C3AB8EEE`](https://sepolia.etherscan.io/address/0xba21365BbD1C64f47DBE93F645655820C3AB8EEE) | Deployed and verified |
| Anvil | ReliefVault | Local deployment only | Supported |

## Events

```solidity
event DonationReceived(address indexed donor, uint256 amount);
event FundsWithdrawn(address indexed owner, uint256 amount);
```

`DonationReceived` is emitted after a valid donation is recorded.

`FundsWithdrawn` is emitted after the owner successfully withdraws the vault balance.

## Custom Errors

`ReliefVault.sol` defines:

- `ReliefVault__NotOwner()`
- `ReliefVault__MinimumDonationNotMet()`
- `ReliefVault__WithdrawFailed()`
- `ReliefVault__InvalidPriceFeed()`
- `ReliefVault__NoFundsAvailable()`

`HelperConfig.s.sol` defines:

- `HelperConfig__UnsupportedChain()`

## Testing Overview

The tests are split into unit and integration tests.

The unit tests cover:

- Constructor configuration
- Invalid price feed protection
- Minimum donation enforcement
- Donor accounting
- Multiple donations from one address
- Multiple donors
- Vault balance changes
- Owner-only withdrawals
- Empty vault withdrawal protection
- Donation and withdrawal events
- `receive()` donation behavior
- `fallback()` donation behavior

The integration tests cover:

- Deployment through `DeployReliefVault`
- Expected price feed version for the active network
- Donation and withdrawal through `DonateReliefVault` and `WithdrawReliefVault`

CI runs:

- `forge fmt --check`
- `forge build --sizes`
- `forge test -vvv`

## Supported Networks

| Network | Chain ID | Price feed behavior | Status |
| --- | --- | --- | --- |
| Anvil | 31337 | Deploys a local `MockV3Aggregator` with an initial ETH/USD price of `2000e8`. | Supported for local development |
| Sepolia | 11155111 | Uses the configured Sepolia ETH/USD price feed. | Deployed and verified |
| Ethereum Mainnet | 1 | Uses the configured Mainnet ETH/USD price feed. | Config exists, not deployed |

Unsupported chain IDs revert in `HelperConfig.s.sol`.

## Design Notes

ReliefVault keeps V1 intentionally small.

The contract records total donated ETH per address, but it does not store an enumerable donor list. That keeps storage and contract behavior simple for a first version.

Donation totals are historical per-address totals. They are not reset when the owner withdraws funds.

The owner can withdraw the full contract balance. That is acceptable for this educational design, but a real donation system would need stronger operational controls and clearer fund management rules.

## Security Notes and Known Limitations

This project is not audited and should not be used in production.

Known limitations:

- No stale price feed check.
- No validation for negative price feed answers before casting to `uint256`.
- No multi-signature withdrawal flow.
- No role system beyond a single owner.
- No pause mechanism.
- No donor enumeration.
- No cause, campaign, or recipient accounting.
- No partial withdrawals.
- No production-grade reporting or reconciliation.

## Future Improvements

Realistic next steps for a V2:

- Add stale price feed protection.
- Handle invalid or negative price feed answers before conversion.
- Add more helper config tests, including unsupported-chain behavior.
- Add fork tests for Sepolia configuration.
- Add cause-based donation tracking.
- Add optional donor count or donor registry if the feature is needed.
- Add partial withdrawal support.
- Add a fuller post-deployment runbook for repeatable testnet deployments.

## What This Project Demonstrates

- Solidity contract structure
- Constructor-based dependency injection
- Chainlink-compatible price feed usage
- Library usage with `using for`
- Custom errors
- Events and event testing
- Basic owner access control
- Foundry unit and integration tests
- Local mocks for Anvil
- Deployment scripts
- Interaction scripts
- GitHub Actions for Foundry checks
- Practical documentation for a beginner portfolio project

## License

This project is licensed under the MIT License. See the [`LICENSE`](LICENSE) file for details.
