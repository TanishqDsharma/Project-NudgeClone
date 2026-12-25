// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
/// @notice Campaigns escrow participants' deposits until a common deadline. Each participant gets one fixed-rate reservation. The creator funds rewards in advance and can reclaim only the unreserved surplus after settlement opens.
/// @notice Local demonstration asset. Anyone can mint, so never use it as live collateral.

contract DemoAsset is ERC20 {
    constructor() ERC20("Demo", "DEMO") {}
    /// @notice Create test balances in base units.

    function faucet(address to, uint256 n) external {
        _mint(to, n);
    }
}

contract Campaign is ReentrancyGuard {
    using SafeERC20 for IERC20;

    IERC20 public immutable stake;
    IERC20 public immutable reward;
    address public immutable creator;
    uint256 public immutable end;
    uint256 public immutable rate;
    uint256 public reserved;
    uint256 public immutable cutoff;
    mapping(address => uint256) public deposit;
    mapping(address => uint256) public points;

    event Joined(address indexed user, uint256 amount);
    event Exited(address indexed user, uint256 earned);

    constructor(IERC20 a, IERC20 b, uint256 duration, uint256 bps, address owner) {
        require(a != b && duration >= 2 && bps > 0 && bps <= 10000);
        stake = a;
        reward = b;
        rate = bps;
        creator = owner;
        end = block.timestamp + duration;
        cutoff = block.timestamp + duration / 2;
    }
    /// @notice Reserve rewards before the midpoint. A user may maintain one active deposit.

    function join(uint256 n) external nonReentrant {
        uint256 due = n * rate / 10000;
        require(block.timestamp < cutoff && deposit[msg.sender] == 0 && due > 0);
        reserved += due;
        require(reserved <= reward.balanceOf(address(this)));
        deposit[msg.sender] = n;
        stake.safeTransferFrom(msg.sender, address(this), n);
        emit Joined(msg.sender, n);
    }
    /// @notice Return principal and, after expiry, pay the reserved incentive and issue points.

    function exit() external nonReentrant {
        uint256 n = deposit[msg.sender];
        require(n > 0);
        delete deposit[msg.sender];
        uint256 due = n * rate / 10000;
        reserved -= due;
        stake.safeTransfer(msg.sender, n);
        if (block.timestamp >= end) {
            points[msg.sender] += n;
            reward.safeTransfer(msg.sender, due);
        } else {
            due = 0;
        }
        emit Exited(msg.sender, due);
    }
    /// @notice Recover only uncommitted funding once enrollment has ended.

    function reclaim() external nonReentrant {
        require(msg.sender == creator && block.timestamp >= end);
        reward.safeTransfer(creator, reward.balanceOf(address(this)) - reserved);
    }
}
/// @notice Deploy isolated incentive campaigns with an initial reward budget.

contract CampaignFactory {
    using SafeERC20 for IERC20;

    event Created(address indexed creator, Campaign campaign);
    /// @notice Create and fund an escrow in a single transaction.

    function create(IERC20 a, IERC20 b, uint256 duration, uint256 bps, uint256 budget) external returns (Campaign c) {
        require(budget > 0);
        c = new Campaign(a, b, duration, bps, msg.sender);
        b.safeTransferFrom(msg.sender, address(c), budget);
        emit Created(msg.sender, c);
    }
}
