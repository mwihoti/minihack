// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {MockUSDC} from "../src/MockUSDC.sol";
import {PayLink} from "../src/PayLink.sol";

contract PayLinkTest is Test {
    MockUSDC usdc;
    PayLink payLink;

    address merchant = address(0xBEEF);
    address customer = address(0xCAFE);

    function setUp() public {
        usdc = new MockUSDC();
        payLink = new PayLink(address(usdc));

        usdc.mint(customer, 1_000 * 1e6);
    }

    function test_CreateInvoice_StoresInvoice() public {
        vm.prank(merchant);
        uint256 id = payLink.createInvoice(100 * 1e6, "https://pay.link/abc");

        (address storedMerchant, uint256 amount, string memory link, bool paid) = payLink.invoices(id);
        assertEq(storedMerchant, merchant);
        assertEq(amount, 100 * 1e6);
        assertEq(link, "https://pay.link/abc");
        assertFalse(paid);
    }

    function test_PayInvoice_MovesFundsCustomerToMerchant() public {
        vm.prank(merchant);
        uint256 id = payLink.createInvoice(100 * 1e6, "https://pay.link/abc");

        vm.startPrank(customer);
        usdc.approve(address(payLink), 100 * 1e6);
        payLink.payInvoice(id);
        vm.stopPrank();

        assertEq(usdc.balanceOf(merchant), 100 * 1e6);
        assertEq(usdc.balanceOf(customer), 900 * 1e6);

        (, , , bool paid) = payLink.invoices(id);
        assertTrue(paid);
    }

    function test_PayInvoice_RevertsIfAlreadyPaid() public {
        vm.prank(merchant);
        uint256 id = payLink.createInvoice(100 * 1e6, "x");

        vm.startPrank(customer);
        usdc.approve(address(payLink), 200 * 1e6);
        payLink.payInvoice(id);
        vm.expectRevert(PayLink.AlreadyPaid.selector);
        payLink.payInvoice(id);
        vm.stopPrank();
    }

    function test_CreateInvoice_RevertsOnZeroAmount() public {
        vm.expectRevert(PayLink.ZeroAmount.selector);
        payLink.createInvoice(0, "x");
    }

    function test_MockUSDC_HasSixDecimals() public view {
        assertEq(usdc.decimals(), 6);
    }
}
