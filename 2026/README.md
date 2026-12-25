# CampaignFactory

Campaigns escrow participants' deposits until a common deadline. Each participant gets one fixed-rate reservation. The creator funds rewards in advance and can reclaim only the unreserved surplus after settlement opens.

**Unaudited educational build. Use a disposable Anvil chain only.**

## Run locally

Use Bash with Git, Make and Foundry. The CI target is Foundry 1.11.0 and solc 0.8.39. Run these commands from the directory containing this README.

```sh
make deps
make check
make demo
forge test --gas-report
forge coverage
```

Run `anvil` in a second terminal on its default port. Use `make local` to send the demonstration transactions from its first unlocked account. The demo creates a fresh deployment on each run. Never point it at a public endpoint.

## Architecture

```mermaid
flowchart LR
  User --> CampaignFactory
  CampaignFactory --> Accounting["Held principal"]
  Accounting --> Result["Campaign rewards"]
```

Holding 100 units through a 10% incentive campaign earns ten reward units. Early exit forfeits the incentive.

## Verification

The workflow test executes the scripted scenario and checks resulting balances or state transitions. The fuzz suite runs 1,000 cases. The invariant suite checks the following property after randomized calls.

```solidity
pool.reserved()<=rewards.balanceOf(address(pool))
```

See [the walkthrough](docs/GUIDE.md) for call order and the generated interface reference. [Review trust assumptions](SECURITY.md) before adapting any contract.
