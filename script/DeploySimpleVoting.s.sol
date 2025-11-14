// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import {Script} from "forge-std/Script.sol";
import {console} from "forge-std/console.sol";
import {SimpleVotingSystem} from "../src/SimpleVotingSystem.sol";

contract DeploySimpleVotingSystem is Script {
    function run() external {
        // Démarre la transaction de déploiement
        vm.startBroadcast();

        // Déploie le contrat
        SimpleVotingSystem voting = new SimpleVotingSystem();
        
        // Log l'adresse du contrat déployé
        console.log("SimpleVotingSystem deployed to:", address(voting));

        // Arrête la diffusion (broadcast)
        vm.stopBroadcast();
    }
}
