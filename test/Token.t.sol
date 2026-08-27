// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "forge-std/Test.sol";
import "../src/Token.sol";

contract TokenTest is Test {
    Token public token;
    address public owner = address(this);
    address public user = address(0x1);

    function setUp() public {
        token = new Token("USD Coin", "USDC", 18, 1_000_000 * 10**18);
    }

    function test_NameAndSymbol() public {
        assertEq(token.name(), "USD Coin");
        assertEq(token.symbol(), "USDC");
        assertEq(token.decimals(), 18);
    }

    function test_InitialSupply() public {
        assertEq(token.balanceOf(owner), 1_000_000 * 10**18);
    }

    function test_Faucet() public {
        vm.prank(user);
        token.faucet();
        assertEq(token.balanceOf(user), 1000 * 10**18);
    }

    function test_Transfer() public {
        token.transfer(user, 100);
        assertEq(token.balanceOf(user), 100);
    }
}