// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;


import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

contract PaymentSplitter {
    using SafeERC20 for IERC20;

    function splitPayment(
        address tokenA,
        address recipientA,
        address recipientB,
        uint256 amountA,
        uint256 amountB
    ) external {
        IERC20 token = IERC20(tokenA);

        token.safeTransferFrom(msg.sender, address(this), amountA + amountB);
        token.safeTransfer(recipientA, amountA);
        token.safeTransfer(recipientB, amountB);
    }
}
