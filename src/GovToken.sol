// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title GovToken
 * @dev Simple ERC20 governance token used for DAO voting.
 *      - Minted by the owner (GovernorDAO or Treasury).
 *      - 1 token = 1 vote in governance.
 */
contract GovToken is ERC20, Ownable {
    constructor() ERC20("Governance Token", "GOV") Ownable(msg.sender) {}

    /**
     * @dev Mint new governance tokens.
     * @param to Address to receive the tokens.
     * @param amount Number of tokens to mint.
     */
    function mint(address to, uint256 amount) external onlyOwner {
        _mint(to, amount);
    }

    /**
     * @dev Burn governance tokens (optional, for flexibility).
     * @param from Address whose tokens are burned.
     * @param amount Number of tokens to burn.
     */
    function burn(address from, uint256 amount) external onlyOwner {
        _burn(from, amount);
    }
}
