// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

/**
 * @title PayLink
 * @notice Merchant invoice contract. It records invoices and routes payment,
 *         but never holds customer USDC.
 */
contract PayLink {
    using SafeERC20 for IERC20;

    IERC20 public immutable token;

    struct Invoice {
        address merchant;
        uint256 amount;
        string paymentLink;
        bool paid;
    }

    mapping(uint256 => Invoice) public invoices;
    uint256 public nextInvoiceId;

    event InvoiceCreated(
        uint256 indexed invoiceId,
        address indexed merchant,
        uint256 amount,
        string paymentLink
    );
    event InvoicePaid(
        uint256 indexed invoiceId,
        address indexed payer,
        address indexed merchant,
        uint256 amount
    );

    error ZeroAmount();
    error InvoiceNotFound();
    error AlreadyPaid();

    constructor(address _token) {
        require(_token != address(0), "zero token");
        token = IERC20(_token);
    }

    function createInvoice(uint256 amount, string calldata paymentLink)
        external
        returns (uint256 invoiceId)
    {
        if (amount == 0) revert ZeroAmount();

        invoiceId = nextInvoiceId++;
        invoices[invoiceId] = Invoice({
            merchant: msg.sender,
            amount: amount,
            paymentLink: paymentLink,
            paid: false
        });

        emit InvoiceCreated(invoiceId, msg.sender, amount, paymentLink);
    }

    function payInvoice(uint256 invoiceId) external {
        Invoice storage invoice = invoices[invoiceId];
        if (invoice.merchant == address(0)) revert InvoiceNotFound();
        if (invoice.paid) revert AlreadyPaid();

        invoice.paid = true;
        address merchant = invoice.merchant;
        uint256 amount = invoice.amount;

        token.safeTransferFrom(msg.sender, merchant, amount);
        emit InvoicePaid(invoiceId, msg.sender, merchant, amount);
    }
}
