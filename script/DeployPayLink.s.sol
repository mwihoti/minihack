// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console2} from "forge-std/Script.sol";
import {MockUSDC} from "../src/MockUSDC.sol";
import {PayLink} from "../src/PayLink.sol";

contract DeployPayLink is Script {
    function run() external {
        vm.startBroadcast();

        MockUSDC usdc = new MockUSDC();
        PayLink payLink = new PayLink(address(usdc));

        vm.stopBroadcast();

        console2.log("MockUSDC: ", address(usdc));
        console2.log("PayLink:  ", address(payLink));
    }
}
