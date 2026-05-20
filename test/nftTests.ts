import { expect } from "chai";
import { network } from "hardhat";

const { ethers } = await network.connect();

describe("nftMarketPlace", function () {
  async function deployMyNftContract() {
    const [owner, signer2] = await ethers.getSigners();
    //Deploying the NFT contract
    const nft = await ethers.getContractFactory("Nft");
    const myNft = await nft.deploy();

    const myNftMarket = await ethers.getContractFactory("nftMarketplace");
    const myMarket = await myNftMarket.deploy(await myNft.getAddress());
    return { myNft, myMarket, owner, signer2 };
  }
 //I will be doing four tests for nft smart contract:
 //1. Creating an nft
 //2. Transferring an nft
  //3.royalty calculations
  //4.approval system

it("should create an NFT", async function () {
  const {myNft} = await deployMyNftContract();
 await myNft.createNFT(1, 10);
  });

  it("should transfer an NFT", async function () {
    const { myNft, owner, signer2 } = await deployMyNftContract();
    await myNft.createNFT(1, 100);
    await myNft.transferNFT(signer2.address, 1);
    expect(await myNft.getOwner(1)).to.equal(signer2.address);
  });


  it("should calculate royalties correctly", async function () {
    const { myNft } = await deployMyNftContract();
    await myNft.createNFT(1, 100);
    const [receiver, royaltyAmount] = await myNft.getRoyaltyInfo(1, 1000);
    expect(royaltyAmount).to.equal(10);
  });

  it("should approve another address to manage an NFT", async function () {
    const { myNft, owner, signer2 } = await deployMyNftContract();
    await myNft.createNFT(1, 100);
    await myNft.giveApproval(signer2.address, 1);
    expect(await myNft.getApprovedPerson(1)).to.equal(signer2.address);
  });


  //Now i will do three tests for nft marketplace contract:
  //1. Listing an nft
  //2. Buying an nft
  //3. Checking owner

  it("should list an NFT on the marketplace", async function () {
    const { myNft, myMarket, owner } = await deployMyNftContract();
    await myNft.createNFT(1, 100);
    await myNft.giveApproval(await myMarket.getAddress(), 1);
    const market = myMarket as any; //<<<<<<------------------------------------------------------------------------
    await market.listNFTForSale(1, 500);
    expect(await market.checkIfForSale(1)).to.equal(true);
});
  it("should buy an NFT from the marketplace", async function () {
    const { myNft, myMarket, owner, signer2 } = await deployMyNftContract();
    await myNft.createNFT(1, 100);
    await myNft.giveApproval(await myMarket.getAddress(), 1);
    const market = myMarket as any; //<<<<<<------------------------------------------------------------------------
    await market.listNFTForSale(1, 500);
    await market.connect(signer2).buyNFT(1, { value: 500 });
    expect(await myNft.getOwner(1)).to.equal(signer2.address);

  });

  it("should check the owner of an NFT", async function () {
    const { myNft, owner, signer2 } = await deployMyNftContract();
    await myNft.createNFT(1, 100);
    expect(await myNft.getOwner(1)).to.equal(owner.address);
  });
  });

  //References:
  //Alchemy University: https://www.youtube.com/watch?v=4kLA7Z6dP34&t=222s
 // https://v2.hardhat.org/hardhat-runner/docs/guides/test-contracts
//https://ethereum.stackexchange.com/questions/111201/how-to-write-unit-tests-for-smart-contracts-in-hardhat
//https://ethereum.stackexchange.com/questions/127199/how-to-deploy-contracts-to-local-hardhat-network