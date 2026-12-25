// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "../src/CampaignFactory.sol";
import "forge-std/Test.sol";

contract Boundaries is Test {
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

    function testEnrollmentBoundary() public {
        vm.startPrank(actor);
        vm.warp(pool.cutoff());
        vm.expectRevert();
        pool.join(100 ether);
        vm.warp(pool.end());
        pool.reclaim();
        assertEq(rewards.balanceOf(actor), 20 ether);
    }
}
