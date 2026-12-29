// SPDX-License-Identifier: UNLICENSED
pragma solidity 0.8.38;

import { ERC20 } from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import { ERC20Permit } from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Permit.sol";

/// @notice Fixed genesis issuance, exact transfers, signed allowances and voluntary holder burns.
contract KlxToken is ERC20Permit {
    error InvalidGenesisRecipients();

    uint256 private constant GENESIS_SHARE = 500_000_000 ether;

    constructor(address firstRecipient, address secondRecipient)
        ERC20("Kylix", "KLX")
        ERC20Permit("Kylix")
    {
        if (
            firstRecipient == address(0) || secondRecipient == address(0)
                || firstRecipient == secondRecipient || firstRecipient == address(this)
                || secondRecipient == address(this)
        ) revert InvalidGenesisRecipients();

        _mint(firstRecipient, 2 * GENESIS_SHARE);
        _transfer(firstRecipient, secondRecipient, GENESIS_SHARE);
    }

    function burn(uint256 amount) external {
        _burn(msg.sender, amount);
    }
}
