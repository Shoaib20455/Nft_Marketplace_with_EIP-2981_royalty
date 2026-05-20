// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract Nft{
    // This stores who owns each NFT
    // Like a notebook that says: "NFT #1 belongs to Alice"
    mapping(uint256 => address) public nftOwners;
    
    // This stores who is allowed to transfer each NFT
    // Like giving temporary permission: "Bob can transfer NFT #1"
    mapping(uint256 => address) public approvedPeople;
    
    // This stores the creators/minters who created nft for the first time, gets royalty money for each NFT
    // Like saying: "Artist Charlie gets paid when NFT #1 is sold"
    mapping(uint256 => address) public royaltyReceivers;
    
    // This stores how much royalty percentage for each NFT
    // 100 means 1%, 500 means 5%, 1000 means 10%
    mapping(uint256 => uint256) public royaltyPercentages;
        
    // When an NFT moves from one person to another
    event NFTTransferred(address from, address to, uint256 tokenId);
    
    // When someone gets permission to transfer an NFT
    event ApprovalGiven(address owner, address approved, uint256 tokenId);

    // Create a new NFT
    function createNFT(uint256 tokenId, uint256 royaltyPercent) public {
        // Check if this NFT ID already exists
        require(nftOwners[tokenId] == address(0), "This NFT is already minted!");
        
        // Check if royalty is not too high (max 10%)
        require(royaltyPercent <= 1000, "Royalty cannot be more than 10%");
        
        // Set the caller as the owner of this new NFT
        nftOwners[tokenId] = msg.sender;
        
        // Set the caller as the royalty receiver
        royaltyReceivers[tokenId] = msg.sender;
        
        // Store the royalty percentage
        royaltyPercentages[tokenId] = royaltyPercent;
        
        // Announce that a new NFT was created
        emit NFTTransferred(address(0), msg.sender, tokenId);
    }

    // This function tells marketplaces about royalties (EIP-2981 standard)
    function getRoyaltyInfo(uint256 tokenId, uint256 salePrice) 
        external 
        view 
        returns (address receiver, uint256 royaltyAmount) 
    {
        // Get who should receive royalties
        receiver = royaltyReceivers[tokenId];
        
        // Get the royalty percentage
        uint256 percent = royaltyPercentages[tokenId];
        
        // Calculate how much royalty money
        // Example: 1 ETH sale with 5% royalty = 0.05 ETH
        royaltyAmount = (salePrice * percent) / 10000;
        
        return (receiver, royaltyAmount);
    }
    
    function transferNFT(address to, uint256 tokenId) public {
        require(nftOwners[tokenId] == msg.sender, "You don't own this NFT!");
        nftOwners[tokenId] = to;
        approvedPeople[tokenId] = address(0);
        emit NFTTransferred(msg.sender, to, tokenId);
    }

    function transferFrom(address from, address to, uint256 tokenId) public {
        // Check if 'from' actually owns this NFT
        require(nftOwners[tokenId] == from, "From address doesn't own this NFT!");
        
        // Check if the caller is approved to transfer this NFT
        require(approvedPeople[tokenId] == msg.sender, "You are not approved to transfer this NFT!");
        
        // Transfer ownership to the new person
        nftOwners[tokenId] = to;
        
        // Clear any previous approvals (safety measure)
        approvedPeople[tokenId] = address(0);
        
        // Announce the transfer
        emit NFTTransferred(from, to, tokenId);
    }
     // Give someone permission to transfer your NFT
    function giveApproval(address to, uint256 tokenId) public {
        // Check if you own the NFT
        require(nftOwners[tokenId] == msg.sender, "You don't own this NFT!");
        
        // Give permission
        approvedPeople[tokenId] = to;
        
        // Announce the approval
        emit ApprovalGiven(msg.sender, to, tokenId);
    }
          // Check who owns an NFT
    function getOwner(uint256 tokenId) public view returns (address) {
        return nftOwners[tokenId];
        }
    
    // Check who has approval for an NFT
    function getApprovedPerson(uint256 tokenId) public view returns (address) {
        return approvedPeople[tokenId];
        }
    }


//transferNFT - For direct transfers when you own the NFT

// transferFrom - For approved transfers (marketplaces, operators)