// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "../src/CampaignFactory.sol";
import "forge-std/Script.sol";

contract Deploy is Script {
    function run() external {
        address actor = msg.sender;
        vm.startBroadcast(actor);
        DemoAsset stake = new DemoAsset();
        DemoAsset rewards = new DemoAsset();
        CampaignFactory factory = new CampaignFactory();
        stake.faucet(actor, 100 ether);
        rewards.faucet(actor, 20 ether);
        rewards.approve(address(factory), 20 ether);
        Campaign pool = factory.create(stake, rewards, 1 days, 1000, 20 ether);
        stake.approve(address(pool), 100 ether);
        vm.stopBroadcast();
    }
}

contract LocalDemo is Script {
    function run() external {
        address actor = msg.sender;
        vm.startBroadcast(actor);
        DemoAsset stake = new DemoAsset();
        DemoAsset rewards = new DemoAsset();
        CampaignFactory factory = new CampaignFactory();
        stake.faucet(actor, 100 ether);
        rewards.faucet(actor, 20 ether);
        rewards.approve(address(factory), 20 ether);
        Campaign pool = factory.create(stake, rewards, 1 days, 1000, 20 ether);
        stake.approve(address(pool), 100 ether);
        pool.join(100 ether);
        vm.stopBroadcast();
    }
}
