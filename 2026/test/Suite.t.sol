// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "../src/CampaignFactory.sol";
import "forge-std/Test.sol";

contract Suite is Test {
    address actor = address(0xA11CE);
    DemoAsset stake;
    DemoAsset rewards;
    CampaignFactory factory;
    Campaign pool;

    function setUp() public {
        vm.deal(actor, 100 ether);
        vm.startPrank(actor);
        stake = new DemoAsset();
        rewards = new DemoAsset();
        factory = new CampaignFactory();
        stake.faucet(actor, 100 ether);
        rewards.faucet(actor, 20 ether);
        rewards.approve(address(factory), 20 ether);
        pool = factory.create(stake, rewards, 1 days, 1000, 20 ether);
        stake.approve(address(pool), 100 ether);
        vm.stopPrank();
    }

    function testWorkflow() public {
        vm.startPrank(actor);
        pool.join(100 ether);
        vm.expectRevert();
        pool.reclaim();
        vm.warp(pool.end());
        pool.reclaim();
        assertEq(rewards.balanceOf(address(pool)), 10 ether);
        pool.exit();
        assertEq(pool.points(actor), 100 ether);
        assertEq(rewards.balanceOf(actor), 20 ether);
        vm.expectRevert();
        pool.exit();
        vm.stopPrank();
    }

    function testFuzzExit(uint64 n) public {
        vm.startPrank(actor);
        pool.join(uint256(n) + 10);
        pool.exit();
        assertEq(pool.reserved(), 0);
        assertEq(stake.balanceOf(actor), 100 ether);
    }

    function invariantAccounting() public view {
        assertTrue(pool.reserved() <= rewards.balanceOf(address(pool)));
    }
}
