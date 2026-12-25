# Local walkthrough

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

## Interface notes

@notice Campaigns escrow participants' deposits until a common deadline. Each participant gets one fixed-rate reservation. The creator funds rewards in advance and can reclaim only the unreserved surplus after settlement opens.
@notice Local demonstration asset. Anyone can mint, so never use it as live collateral.
contract DemoAsset is ERC20 {
@notice Create test balances in base units.

- function faucet(address to, uint256 n) external {
contract Campaign is ReentrancyGuard {
@notice Reserve rewards before the midpoint. A user may maintain one active deposit.

- function join(uint256 n) external nonReentrant {
@notice Return principal and, after expiry, pay the reserved incentive and issue points.

- function exit() external nonReentrant {
@notice Recover only uncommitted funding once enrollment has ended.

- function reclaim() external nonReentrant {
@notice Deploy isolated incentive campaigns with an initial reward budget.
contract CampaignFactory {
@notice Create and fund an escrow in a single transaction.

- function create(IERC20 a, IERC20 b, uint256 duration, uint256 bps, uint256 budget) external returns (Campaign c) {

## Reproduce measurements

Run forge snapshot to refresh .gas-snapshot. Compare numbers only with the same compiler, optimizer and test inputs. Use forge test -vvvv for per-call event and balance traces.
