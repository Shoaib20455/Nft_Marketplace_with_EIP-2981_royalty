// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

// Import our NFT contract
import "./Nft.sol";

contract nftMarketplace {
    
    // This connects to our NFT contract
    // Like having a phone number to call the NFT contract
    Nft public nftContract;
    
    // This stores information about each NFT listing
    struct NFTListing {
        address seller;      // Who is selling the NFT
        uint256 price;       // How much they want for it
        bool isForSale;      // Is it currently for sale?
    }
    
    // This stores all the NFT listings
    // Like a big list: "NFT #1 is for sale by Alice for 1 ETH"
    mapping(uint256 => NFTListing) public allListings;
    
    // Events are like announcements that apps can listen to
    
    // When someone puts an NFT for sale
    event NFTListed(uint256 tokenId, address seller, uint256 price);
    
    // When someone buys an NFT
    event NFTSold(uint256 tokenId, address seller, address buyer, uint256 price, uint256 royaltyPaid);
    
    // This runs when we first create the marketplace
    constructor(address _nftContractAddress) {
        // Connect to the NFT contract
        nftContract = Nft(_nftContractAddress);
    }


    // Put your NFT up for sale
    function listNFTForSale(uint256 tokenId, uint256 price) public {
        // Check if you actually own this NFT
        require(nftContract.getOwner(tokenId) == msg.sender, "You don't own this NFT!");
        
        // Check if price is more than 0
        require(price > 0, "Price must be more than 0");
        require(!allListings[tokenId].isForSale, "This NFT is already listed");
        // Create the listing
        allListings[tokenId] = NFTListing({
            seller: msg.sender,
            price: price,
            isForSale: true
        });
        
        // Announce that this NFT is now for sale
        emit NFTListed(tokenId, msg.sender, price);
    }

     // Buy an NFT that's for sale
    function buyNFT(uint256 tokenId) public payable {
        NFTListing memory listing = allListings[tokenId];
        require(listing.isForSale, "This NFT is not for sale!");
        require(msg.value >= listing.price, "You didn't send enough ETH!");
        require(msg.sender != listing.seller, "You can't buy your own NFT!");
        (address royaltyReceiver, uint256 royaltyAmount) = nftContract.getRoyaltyInfo(tokenId, listing.price);
        uint256 sellerAmount = listing.price - royaltyAmount;
        payable(listing.seller).transfer(sellerAmount);
        if (royaltyAmount > 0) {
            payable(royaltyReceiver).transfer(royaltyAmount);
        }
        nftContract.transferFrom(listing.seller, msg.sender, tokenId);
        allListings[tokenId].isForSale = false;
        emit NFTSold(tokenId, listing.seller, msg.sender, listing.price, royaltyAmount);
    }

    function checkIfForSale(uint256 tokenId) public view returns (bool) {
        return allListings[tokenId].isForSale;
    }
}