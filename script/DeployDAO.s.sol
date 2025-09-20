// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/GovToken.sol";
import "../src/InvestmentTreasury.sol";
import "../src/GovernorDAO.sol";
import "../src/LockTimeStaking.sol";

contract DeployDAO is Script {
    function run() external {
        // Load private key from environment (set via: export PRIVATE_KEY=0x...)
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(deployerPrivateKey);

        // 1. Deploy Governance Token
        GovToken govToken = new GovToken();
        console.log("GovToken deployed at:", address(govToken));

        // 2. Deploy Treasury
        InvestmentTreasury treasury = new InvestmentTreasury(address(govToken));
        console.log("Treasury deployed at:", address(treasury));

        // Transfer ownership of GovToken to Treasury (so it can mint voting tokens)
        govToken.transferOwnership(address(treasury));

        // 3. Deploy GovernorDAO
        // Example params: quorum = 1000 GOV, votingPeriod = 3 days
        GovernorDAO governor = new GovernorDAO(
            address(treasury),
            address(govToken),
            1000 ether, // quorum (assuming decimals = 18)
            3 days
        );
        console.log("GovernorDAO deployed at:", address(governor));

        // 4. Deploy LockTimeStaking
        LockTimeStaking staking = new LockTimeStaking(address(govToken));
        console.log("LockTimeStaking deployed at:", address(staking));

        vm.stopBroadcast();
    }
}
