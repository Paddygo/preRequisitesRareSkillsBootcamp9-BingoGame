// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC1155/ERC1155.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract BingoCards is ERC1155, Ownable(msg.sender) {
    /// @dev Card IDs must be in the range [1, 25]
    error InvalidCardId();

    uint256 public constant MIN_CARD_ID = 1;
    uint256 public constant MAX_CARD_ID = 25;

    constructor() ERC1155("") {}

    function mint(address to, uint256 id) external onlyOwner {
        if (id < MIN_CARD_ID || id > MAX_CARD_ID) {
            revert InvalidCardId();
        }

        _mint(to, id, 1, "");
    }
}
