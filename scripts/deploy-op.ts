import { network } from "hardhat";

async function main() {
  const { ethers } = await network.connect({
    network: "hardhatOp", 
    chainType: "op",
  });

  const [deployer] = await ethers.getSigners();
  console.log("Deployer:", deployer.address);

  console.log("Deploying NFT...");
  const NFT = await ethers.getContractFactory("Nft");
  const nft = await NFT.deploy();
  await nft.waitForDeployment();
  console.log("NFT:", await nft.getAddress());

  console.log("Deploying Marketplace...");
  const Marketplace = await ethers.getContractFactory("nftMarketplace");
  const marketplace = await Marketplace.deploy(await nft.getAddress());
  await marketplace.waitForDeployment();
  console.log("Marketplace:", await marketplace.getAddress());

  console.log("Done");
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});