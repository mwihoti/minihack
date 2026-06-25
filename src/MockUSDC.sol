// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

/**
 * @dev Testnet stand-in for USDC. ERC-20 with 6 decimals (like real USDC, not
 *      the 18-decimal default) and an open mint() so anyone can fund a wallet
 *      faucet-style on Fuji. Testnet only — never ship an open mint to mainnet.
 *      Remember: 6 decimals => 1 mUSDC == 1_000_000 base units (1e6).
 */
contract MockUSDC is ERC20 {
    constructor() ERC20("Mock USD Coin", "mUSDC") {
        _mint(msg.sender, 1_000_000 * 10 ** decimals());
    }

    function decimals() public pure override returns (uint8) {
        return 6;
    }

    function mint(address to, uint256 amount) external {
        _mint(to, amount);
    }
}
