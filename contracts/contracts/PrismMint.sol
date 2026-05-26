// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
// PrismMint — USDC-priced NFT collection
contract PrismMint {
    address public owner;
    string  public collectionName = "PrismMint";
    uint256 public totalSupply;
    uint256 public maxSupply   = 1000;
    uint256 public mintPrice   = 0.5 ether;
    uint256 public maxPerWallet = 10;
    mapping(address => uint256) public balanceOf;
    mapping(uint256 => address) public ownerOf;
    event Minted(address indexed to, uint256 indexed tokenId);
    event Transferred(address indexed from, address indexed to, uint256 indexed tokenId);
    constructor() { owner = msg.sender; }
    modifier onlyOwner() { require(msg.sender == owner, "Not owner"); _; }
    function mint(uint256 qty) external payable {
        require(qty >= 1 && qty <= 10, "1-10 per tx");
        require(balanceOf[msg.sender] + qty <= maxPerWallet, "Wallet limit");
        require(totalSupply + qty <= maxSupply, "Sold out");
        require(msg.value >= mintPrice * qty, "Insufficient USDC");
        for (uint256 i = 0; i < qty; i++) {
            ownerOf[totalSupply] = msg.sender;
            balanceOf[msg.sender]++;
            emit Minted(msg.sender, totalSupply++);
        }
    }
    function transfer(address to, uint256 tokenId) external {
        require(ownerOf[tokenId] == msg.sender, "Not owner");
        ownerOf[tokenId] = to;
        balanceOf[msg.sender]--;
        balanceOf[to]++;
        emit Transferred(msg.sender, to, tokenId);
    }
    function setPrice(uint256 price) external onlyOwner { mintPrice = price; }
    function withdraw() external onlyOwner { payable(owner).transfer(address(this).balance); }
}