# Campaign lifecycle

The creator approves a budget before factory deployment. The funding and staking assets must differ. Enrollment closes halfway through the duration. Reserving floor(amount * rate / 10000) at entry prevents later participants from consuming earlier commitments.

Early exit releases the reservation without paying points. After expiry, returning principal, paying the reward and recording points are atomic. The creator can reclaim only the unreserved reward balance. Points are nontransferable and scoped to the campaign.

## Local walkthrough

Deploy.run initializes the contracts. LocalDemo.run also performs the interactions below. The broadcast sender owns the initial balances and roles. Amounts use base units unless scaled by ether.

~~~solidity

        DemoAsset stake = new DemoAsset();
        DemoAsset rewards = new DemoAsset();
        CampaignFactory factory = new CampaignFactory();
        stake.faucet(actor, 100 ether);
        rewards.faucet(actor, 20 ether);
        rewards.approve(address(factory), 20 ether);
        Campaign pool = factory.create(stake, rewards, 1 days, 1000, 20 ether);
        stake.approve(address(pool), 100 ether);
        pool.join(100 ether);

~~~

## Contract reference

### `faucet`

Create test balances in base units.

~~~solidity
function faucet(address to, uint256 n) external
~~~

### `join`

Reserve rewards before the midpoint. A user may maintain one active deposit.

~~~solidity
function join(uint256 n) external nonReentrant
~~~

### `exit`

Return principal and, after expiry, pay the reserved incentive and issue points.

~~~solidity
function exit() external nonReentrant
~~~

### `reclaim`

Recover only uncommitted funding once enrollment has ended.

~~~solidity
function reclaim() external nonReentrant
~~~

### `create`

Create and fund an escrow in a single transaction.

~~~solidity
function create(IERC20 a, IERC20 b, uint256 duration, uint256 bps, uint256 budget) external returns (Campaign c)
~~~

## Reproduce verification

Use `forge test --match-contract Boundaries -vvvv` for edge cases and `forge test --match-contract Suite` for the complete workflow, fuzz cases and invariants. Run `forge coverage` and inspect the row for `src/CampaignFactory.sol`. The combined total also includes dependency code. A passing invariant only checks the property written in the test over the generated calls.

Local verification used Forge 1.3.5 and Solidity 0.8.30 with the Cancun EVM and 200 optimizer runs. The configuration targets Solidity 0.8.39. Regenerate gas measurements with `forge snapshot` when changing the compiler.

## Continuous integration configuration

The following workflow is provided for review. It is inactive until installed at `.github/workflows/portfolio.yml` in the repository root.

~~~yaml
name: Portfolio checks
on: [push, pull_request]
permissions:
  contents: read
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          submodules: false
      - uses: foundry-rs/foundry-toolchain@v1
        with:
          version: v1.11.0
      - run: |
          if [ -d 2026 ]; then cd 2026; fi
          make deps check demo
          forge test --gas-report
          forge coverage
~~~
