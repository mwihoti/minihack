// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

/**
 * @dev Minimal ERC-20 escrow for one payer -> payee deal mediated by an arbiter.
 *      payer deposits -> arbiter/payer release() to payee, or arbiter refund().
 */
contract Escrow is ReentrancyGuard {
    using SafeERC20 for IERC20;

    enum State { AwaitingDeposit, Funded, Released, Refunded }

    IERC20 public immutable token;
    address public immutable payer;
    address public immutable payee;
    address public immutable arbiter;

    uint256 public amount;
    State public state;

    event Deposited(address indexed payer, uint256 amount);
    event Released(address indexed payee, uint256 amount);
    event Refunded(address indexed payer, uint256 amount);

    error NotAuthorized();
    error WrongState();
    error ZeroAmount();

    constructor(address _token, address _payer, address _payee, address _arbiter) {
        require(_token != address(0) && _payer != address(0) && _payee != address(0) && _arbiter != address(0), "zero addr");
        token = IERC20(_token);
        payer = _payer;
        payee = _payee;
        arbiter = _arbiter;
    }

    function deposit(uint256 _amount) external nonReentrant {
        if (msg.sender != payer) revert NotAuthorized();
        if (state != State.AwaitingDeposit) revert WrongState();
        if (_amount == 0) revert ZeroAmount();

        amount = _amount;
        state = State.Funded;
        token.safeTransferFrom(payer, address(this), _amount);
        emit Deposited(payer, _amount);
    }

    function release() external nonReentrant {
        if (msg.sender != arbiter && msg.sender != payer) revert NotAuthorized();
        if (state != State.Funded) revert WrongState();

        uint256 amt = amount;
        amount = 0;
        state = State.Released;
        token.safeTransfer(payee, amt);
        emit Released(payee, amt);
    }

    function refund() external nonReentrant {
        if (msg.sender != arbiter) revert NotAuthorized();
        if (state != State.Funded) revert WrongState();

        uint256 amt = amount;
        amount = 0;
        state = State.Refunded;
        token.safeTransfer(payer, amt);
        emit Refunded(payer, amt);
    }
}
