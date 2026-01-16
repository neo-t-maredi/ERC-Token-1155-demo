// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Test} from "forge-std/Test.sol";
import {MultiToken} from "../src/MultiToken.sol";

contract MultiTokenTest is Test {
    MultiToken public token;
    address public owner;
    address public user1;
    address public user2;

    function setUp() public {
        owner = address(this);
        user1 = vm.addr(1);
        user2 = vm.addr(2);
        token = new MultiToken("https://game.example/api/item/");
    }

    // Verify contract deploys correctly
    function test_Deployment() public view {
        assertEq(token.owner(), owner);
        assertEq(token.uri(0), "https://game.example/api/item/");
    }

    // Mint single token type
    function test_Mint() public {
        token.mint(user1, 1, 100);
        
        assertEq(token.balanceOf(user1, 1), 100);
    }

    // Mint multiple token types at once
    function test_MintBatch() public {
        uint256[] memory ids = new uint256[](3);
        uint256[] memory amounts = new uint256[](3);
        
        ids[0] = 1;  amounts[0] = 100;  // 100 of token 1 (fungible - gold coins)
        ids[1] = 2;  amounts[1] = 50;   // 50 of token 2 (fungible - silver coins)
        ids[2] = 3;  amounts[2] = 1;    // 1 of token 3 (NFT - unique sword)
        
        token.mintBatch(user1, ids, amounts);
        
        assertEq(token.balanceOf(user1, 1), 100);
        assertEq(token.balanceOf(user1, 2), 50);
        assertEq(token.balanceOf(user1, 3), 1);
    }

    // Check multiple balances in one call
    function test_BalanceOfBatch() public {
        token.mint(user1, 1, 100);
        token.mint(user2, 2, 50);
        
        address[] memory accounts = new address[](2);
        uint256[] memory ids = new uint256[](2);
        
        accounts[0] = user1;  ids[0] = 1;
        accounts[1] = user2;  ids[1] = 2;
        
        uint256[] memory balances = token.balanceOfBatch(accounts, ids);
        
        assertEq(balances[0], 100);
        assertEq(balances[1], 50);
    }

    // Transfer single token type
    function test_SafeTransferFrom() public {
        token.mint(owner, 1, 100);
        token.safeTransferFrom(owner, user1, 1, 30, "");
        
        assertEq(token.balanceOf(owner, 1), 70);
        assertEq(token.balanceOf(user1, 1), 30);
    }

    // Transfer multiple token types at once
    function test_SafeBatchTransferFrom() public {
        token.mint(owner, 1, 100);
        token.mint(owner, 2, 50);
        
        uint256[] memory ids = new uint256[](2);
        uint256[] memory amounts = new uint256[](2);
        
        ids[0] = 1;  amounts[0] = 40;
        ids[1] = 2;  amounts[1] = 20;
        
        token.safeBatchTransferFrom(owner, user1, ids, amounts, "");
        
        assertEq(token.balanceOf(owner, 1), 60);
        assertEq(token.balanceOf(owner, 2), 30);
        assertEq(token.balanceOf(user1, 1), 40);
        assertEq(token.balanceOf(user1, 2), 20);
    }

    // Approve operator for all tokens
    function test_SetApprovalForAll() public {
        token.setApprovalForAll(user1, true);
        
        assertTrue(token.isApprovedForAll(owner, user1));
    }

    // Approved operator can transfer
    function test_ApprovedTransfer() public {
        token.mint(owner, 1, 100);
        token.setApprovalForAll(user1, true);
        
        vm.prank(user1);
        token.safeTransferFrom(owner, user2, 1, 50, "");
        
        assertEq(token.balanceOf(owner, 1), 50);
        assertEq(token.balanceOf(user2, 1), 50);
    }

    // Burn tokens
    function test_Burn() public {
        token.mint(owner, 1, 100);
        token.burn(owner, 1, 30);
        
        assertEq(token.balanceOf(owner, 1), 70);
    }
}

