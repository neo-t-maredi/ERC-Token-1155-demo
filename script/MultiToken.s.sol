// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Script, console} from "forge-std/Script.sol";
import {MultiToken} from "../src/MultiToken.sol";

contract DeployScript is Script {
    // Entry point for Foundry script execution
    function run() external {
        // Start recording transactions to broadcast to the network
        vm.startBroadcast();
        
        // Deploy MultiToken with base URI for metadata
        MultiToken token = new MultiToken("https://game.example/api/item/");
        
        // Log deployment info for verification
        console.log("MultiToken deployed at:", address(token));
        console.log("Owner:", token.owner());
        
        // Stop recording transactions
        vm.stopBroadcast();
    }
}