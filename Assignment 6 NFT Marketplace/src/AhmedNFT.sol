// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// Assignment 6: NFT marketplace
// Ahmed NFT - marketplace se mint honay wala ERC-721 token
contract AhmedNFT {
    string public name = "Ahmed NFT";
    string public symbol = "ANFT";

    uint256 private _nextTokenId = 1;

    mapping(uint256 => address) private _owners;
    mapping(address => uint256) public balanceOf;
    mapping(uint256 => address) private _tokenApprovals;
    mapping(uint256 => string) private _tokenURIs;

    event Transfer(address indexed from, address indexed to, uint256 indexed tokenId);
    event Approval(address indexed owner, address indexed approved, uint256 indexed tokenId);

    // forge-lint: disable-next-item(missing-events-access-control)
    function mint(address to, string memory uri) public returns (uint256) {
        require(to != address(0), "Zero address ko mint nahi kar sakte");

        uint256 tokenId = _nextTokenId;
        _nextTokenId++;

        _owners[tokenId] = to;
        balanceOf[to] += 1;
        _tokenURIs[tokenId] = uri;

        emit Transfer(address(0), to, tokenId);
        return tokenId;
    }

    function ownerOf(uint256 tokenId) public view returns (address) {
        address owner = _owners[tokenId];
        require(owner != address(0), "Token maujood nahi hai");
        return owner;
    }

    function tokenURI(uint256 tokenId) public view returns (string memory) {
        require(_owners[tokenId] != address(0), "Token maujood nahi hai");
        return _tokenURIs[tokenId];
    }

    function approve(address approved, uint256 tokenId) public {
        address owner = ownerOf(tokenId);
        require(msg.sender == owner, "Sirf malik approve kar sakta hai");

        _tokenApprovals[tokenId] = approved;
        emit Approval(owner, approved, tokenId);
    }

    function getApproved(uint256 tokenId) public view returns (address) {
        require(_owners[tokenId] != address(0), "Token maujood nahi hai");
        return _tokenApprovals[tokenId];
    }

    // forge-lint: disable-next-item(missing-events-access-control)
    function transferFrom(address from, address to, uint256 tokenId) public {
        require(to != address(0), "Zero address par nahi bhej sakte");
        require(ownerOf(tokenId) == from, "From malik nahi hai");
        require(
            msg.sender == from || msg.sender == _tokenApprovals[tokenId],
            "Transfer ki ijazat nahi hai"
        );

        _tokenApprovals[tokenId] = address(0);
        balanceOf[from] -= 1;
        balanceOf[to] += 1;
        _owners[tokenId] = to;

        emit Transfer(from, to, tokenId);
    }
}
