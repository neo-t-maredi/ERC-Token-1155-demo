// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract MultiToken {
    // Emitted on single transfer
    event TransferSingle(address indexed operator, address indexed from, address indexed to, uint256 id, uint256 value);

    // Emitted on batch transfer
    event TransferBatch(
        address indexed operator, address indexed from, address indexed to, uint256[] ids, uint256[] values
    );

    // Emitted when approval is granted/revoked for all tokens
    event ApprovalForAll(address indexed account, address indexed operator, bool approved);

    // Emitted when URI changes for a token
    event URI(string value, uint256 indexed id);

    // tokenId => account => balance
    mapping(uint256 => mapping(address => uint256)) private _balances;

    // account => operator => approved
    mapping(address => mapping(address => bool)) private _operatorApprovals;

    // Base URI for metadata
    string private _uri;

    // Contract owner
    address public owner;

    constructor(string memory uri_) {
        _uri = uri_;
        owner = msg.sender;
    }

    // Get balance of specific token ID for an account
    function balanceOf(address account, uint256 id) public view returns (uint256) {
        require(account != address(0), "ERC1155: zero address");
        return _balances[id][account];
    }

    // Get balances for multiple account/token pairs
    function balanceOfBatch(address[] memory accounts, uint256[] memory ids) public view returns (uint256[] memory) {
        require(accounts.length == ids.length, "ERC1155: length mismatch");

        uint256[] memory batchBalances = new uint256[](accounts.length);
        for (uint256 i = 0; i < accounts.length; i++) {
            batchBalances[i] = balanceOf(accounts[i], ids[i]);
        }
        return batchBalances;
    }

    // Approve or revoke operator for all your tokens
    function setApprovalForAll(address operator, bool approved) public {
        require(msg.sender != operator, "ERC1155: approve to caller");
        _operatorApprovals[msg.sender][operator] = approved;
        emit ApprovalForAll(msg.sender, operator, approved);
    }

    // Check if operator is approved for all tokens
    function isApprovedForAll(address account, address operator) public view returns (bool) {
        return _operatorApprovals[account][operator];
    }

    // Transfer a single token type
    function safeTransferFrom(address from, address to, uint256 id, uint256 amount, bytes memory) public {
        require(from == msg.sender || isApprovedForAll(from, msg.sender), "ERC1155: not authorized");
        require(to != address(0), "ERC1155: transfer to zero address");

        uint256 fromBalance = _balances[id][from];
        require(fromBalance >= amount, "ERC1155: insufficient balance");

        _balances[id][from] = fromBalance - amount;
        _balances[id][to] += amount;

        emit TransferSingle(msg.sender, from, to, id, amount);
    }

    // Transfer multiple token types in one transaction
    function safeBatchTransferFrom(
        address from,
        address to,
        uint256[] memory ids,
        uint256[] memory amounts,
        bytes memory 
    ) public {
        require(from == msg.sender || isApprovedForAll(from, msg.sender), "ERC1155: not authorized");
        require(to != address(0), "ERC1155: transfer to zero address");
        require(ids.length == amounts.length, "ERC1155: length mismatch");

        for (uint256 i = 0; i < ids.length; i++) {
            uint256 id = ids[i];
            uint256 amount = amounts[i];
            uint256 fromBalance = _balances[id][from];
            require(fromBalance >= amount, "ERC1155: insufficient balance");
            _balances[id][from] = fromBalance - amount;
            _balances[id][to] += amount;
        }

        emit TransferBatch(msg.sender, from, to, ids, amounts);
    }

    // Mint new tokens - only owner
    function mint(address to, uint256 id, uint256 amount) public {
        require(msg.sender == owner, "ERC1155: only owner can mint");
        require(to != address(0), "ERC1155: mint to zero address");

        _balances[id][to] += amount;
        emit TransferSingle(msg.sender, address(0), to, id, amount);
    }

    // Batch mint multiple token types
    function mintBatch(address to, uint256[] memory ids, uint256[] memory amounts) public {
        require(msg.sender == owner, "ERC1155: only owner can mint");
        require(to != address(0), "ERC1155: mint to zero address");
        require(ids.length == amounts.length, "ERC1155: length mismatch");

        for (uint256 i = 0; i < ids.length; i++) {
            _balances[ids[i]][to] += amounts[i];
        }

        emit TransferBatch(msg.sender, address(0), to, ids, amounts);
    }

    // Burn tokens
    function burn(address from, uint256 id, uint256 amount) public {
        require(from == msg.sender || isApprovedForAll(from, msg.sender), "ERC1155: not authorized");

        uint256 fromBalance = _balances[id][from];
        require(fromBalance >= amount, "ERC1155: burn amount exceeds balance");

        _balances[id][from] = fromBalance - amount;
        emit TransferSingle(msg.sender, from, address(0), id, amount);
    }

    // Get metadata URI for a token
    function uri(uint256) public view returns (string memory) {
        return _uri;
    }
}
