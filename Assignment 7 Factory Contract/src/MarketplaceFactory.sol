// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {AhmedToken} from "./AhmedToken.sol";
import {AhmedNFT} from "./AhmedNFT.sol";
import {NFTMarketplace} from "./NFTMarketplace.sol";

// Assignment 7: Factory contract
// Ek transaction mein token, NFT collection aur marketplace deploy karta hai
contract MarketplaceFactory {
    struct Deployment {
        address token;
        address nft;
        address marketplace;
    }

    mapping(address => Deployment[]) private _deployments;
    uint256 public totalDeployments;

    event MarketplaceCreated(
        address indexed creator, address token, address nft, address marketplace
    );

    // forge-lint: disable-next-item(reentrancy-events, missing-events-access-control)
    function createMarketplace(uint256 initialSupply)
        public
        returns (address tokenAddress, address nftAddress, address marketplaceAddress)
    {
        AhmedToken token = new AhmedToken(initialSupply, msg.sender);
        AhmedNFT nft = new AhmedNFT();
        NFTMarketplace marketplace =
            new NFTMarketplace(address(token), address(nft), msg.sender);

        _deployments[msg.sender].push(
            Deployment({
                token: address(token),
                nft: address(nft),
                marketplace: address(marketplace)
            })
        );
        totalDeployments++;

        emit MarketplaceCreated(msg.sender, address(token), address(nft), address(marketplace));

        return (address(token), address(nft), address(marketplace));
    }

    function getDeploymentCount(address creator) public view returns (uint256) {
        return _deployments[creator].length;
    }

    function getDeployment(address creator, uint256 index)
        public
        view
        returns (address token, address nft, address marketplace)
    {
        require(index < _deployments[creator].length, "Deployment maujood nahi hai");
        Deployment memory deployment = _deployments[creator][index];
        return (deployment.token, deployment.nft, deployment.marketplace);
    }
}
