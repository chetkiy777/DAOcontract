// SPDX-License-Identifier: Nolicense
pragma solidity ^0.8.30;

import {Script} from "../lib/forge-std/src/Script.sol";
import {DAOcontract} from "../src/DAOcontract.sol";
import {console} from "../lib/forge-std/src/Console.sol";


contract Deploy is Script {
    function run() public  {

        uint pk = vm.envUint("PRIVATE_KEY");
        vm.startBroadcast(pk);


        DAOcontract dao = new DAOcontract(
            0xB2EBb5A2177852c725D66D860E868eA0D66926Cc,
            10000,
            3 days
        );

        console.log("DAO contract deployed to:", address(dao));


        vm.stopBroadcast();
    }
}