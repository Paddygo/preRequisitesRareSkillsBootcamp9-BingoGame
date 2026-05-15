// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

error AlreadyRegistered();
error InvalidBoard();
error NotRegistered();
error AlreadyWon();
error NoBingo();
error InvalidNumber();
error NumberAlreadyDrawn();

contract BingoGame {
    /*//////////////////////////////////////////////////////////////
                                EVENTS
    //////////////////////////////////////////////////////////////*/

    event BoardRegistered(address indexed player);
    event NumberDrawn(uint8 number);
    event Bingo(address indexed winner);

    /*//////////////////////////////////////////////////////////////
                                STORAGE
    //////////////////////////////////////////////////////////////*/

    address public winner;

    // Player board: flattened 5x5 grid
    mapping(address => uint8[25]) private boards;
    mapping(address => bool) public hasBoard;

    // Numbers drawn by the game
    mapping(uint8 => bool) public numberDrawn;

    /*//////////////////////////////////////////////////////////////
                            BOARD REGISTRATION
    //////////////////////////////////////////////////////////////*/

    function registerBoard(uint8[25] calldata board) external {
        if (hasBoard[msg.sender]) revert AlreadyRegistered();

        // Validate board: numbers 1–25, no duplicates
        bool[26] memory seen; // index 1–25

        for (uint256 i = 0; i < 25; i++) {
            uint8 num = board[i];
            if (num < 1 || num > 25) revert InvalidBoard();
            if (seen[num]) revert InvalidBoard();
            seen[num] = true;
        }

        boards[msg.sender] = board;
        hasBoard[msg.sender] = true;

        emit BoardRegistered(msg.sender);
    }

    /*//////////////////////////////////////////////////////////////
                            GAME MECHANICS
    //////////////////////////////////////////////////////////////*/

    function drawNumber(uint8 number) external {
        // In a real game this would be time/randomness gated
        if (number < 1 || number > 25) revert InvalidNumber();
        if (numberDrawn[number]) revert NumberAlreadyDrawn();

        numberDrawn[number] = true;
        emit NumberDrawn(number);
    }

    /*//////////////////////////////////////////////////////////////
                            CLAIM BINGO
    //////////////////////////////////////////////////////////////*/

    function claimBingo() external {
        if (winner != address(0)) revert AlreadyWon();
        if (!hasBoard[msg.sender]) revert NotRegistered();
        if (!checkBingo(msg.sender)) revert NoBingo();

        winner = msg.sender;
        emit Bingo(msg.sender);
    }

    /*//////////////////////////////////////////////////////////////
                        BINGO VERIFICATION
    //////////////////////////////////////////////////////////////*/

    function checkBingo(address player) public view returns (bool) {
        uint8[25] storage board = boards[player];

        // Rows
        for (uint256 row = 0; row < 5; row++) {
            bool complete = true;
            for (uint256 col = 0; col < 5; col++) {
                if (!numberDrawn[board[row * 5 + col]]) {
                    complete = false;
                    break;
                }
            }
            if (complete) return true;
        }

        // Columns
        for (uint256 col = 0; col < 5; col++) {
            bool complete = true;
            for (uint256 row = 0; row < 5; row++) {
                if (!numberDrawn[board[row * 5 + col]]) {
                    complete = false;
                    break;
                }
            }
            if (complete) return true;
        }

        // Diagonal TL → BR
        bool diag1 = true;
        for (uint256 i = 0; i < 5; i++) {
            if (!numberDrawn[board[i * 6]]) {
                diag1 = false;
                break;
            }
        }
        if (diag1) return true;

        // Diagonal TR → BL
        bool diag2 = true;
        for (uint256 i = 0; i < 5; i++) {
            if (!numberDrawn[board[(i + 1) * 4]]) {
                diag2 = false;
                break;
            }
        }
        if (diag2) return true;

        return false;
    }
}
