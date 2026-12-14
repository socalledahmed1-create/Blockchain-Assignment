// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {MockCollateral, MockPriceFeed, AhmedUSD, StablecoinEngine} from "../src/Stablecoin.sol";

interface Vm {
    function prank(address sender) external;
    function expectRevert() external;
}

contract StablecoinTest {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    MockCollateral internal collateral;
    MockPriceFeed internal feed;
    AhmedUSD internal usd;
    StablecoinEngine internal engine;
    address internal borrower = address(0xB0110);
    address internal liquidator = address(0x119);

    function setUp() public {
        collateral = new MockCollateral();
        feed = new MockPriceFeed(2000e8); // 1 mWETH = $2000
        usd = new AhmedUSD();
        engine = new StablecoinEngine(address(collateral), address(feed), address(usd));
        usd.setEngine(address(engine));
        // Borrower: 10 mWETH faucet se, engine ko approve
        vm.prank(borrower);
        collateral.faucet(10 ether);
        vm.prank(borrower);
        collateral.approve(address(engine), 10 ether);
    }

    function _openPosition() internal {
        vm.prank(borrower);
        engine.depositCollateral(10 ether); // $20,000 collateral
        vm.prank(borrower);
        engine.mintStablecoin(5000 ether); // $5,000 debt
    }

    function testDepositAndMint() public {
        _openPosition();
        require(usd.balanceOf(borrower) == 5000 ether, "5000 aUSD mint hue");
        require(engine.collateralValueUsd(borrower) == 20000 ether, "collateral $20000");
        require(engine.debtMinted(borrower) == 5000 ether, "debt $5000");
    }

    function testHealthFactorCalculation() public {
        _openPosition();
        // Adjusted collateral = 50% of $20,000 = $10,000. HF = 10000/5000 = 2
        require(engine.healthFactor(borrower) == 2e18, "health factor 2");
    }

    function testMintTooMuchReverts() public {
        vm.prank(borrower);
        engine.depositCollateral(10 ether);
        vm.prank(borrower);
        vm.expectRevert(); // $10,001 debt par HF 1 se neeche
        engine.mintStablecoin(10001 ether);
    }

    function testPriceDropLowersHealthFactor() public {
        _openPosition();
        require(engine.healthFactor(borrower) == 2e18, "pehle HF 2");
        feed.setPrice(1000e8); // price aadhi: $1000
        // Collateral $10,000, adjusted $5,000, debt $5,000 => HF bilkul 1
        require(engine.healthFactor(borrower) == 1e18, "price girne par HF 1");
        feed.setPrice(900e8);
        require(engine.healthFactor(borrower) < 1e18, "aur girne par HF 1 se neeche");
    }

    function testLiquidationAfterPriceDrop() public {
        _openPosition();
        // Liquidator ko aUSD chahiye debt ada karne ke liye
        vm.prank(borrower);
        usd.transfer(liquidator, 1000 ether);
        feed.setPrice(900e8); // HF 1 se neeche, liquidation mumkin
        uint256 liquidatorCollateralBefore = collateral.balanceOf(liquidator);
        vm.prank(liquidator);
        engine.liquidate(borrower, 1000 ether); // $1000 debt cover
        require(engine.debtMinted(borrower) == 4000 ether, "debt $4000 reh gaya");
        require(usd.balanceOf(liquidator) == 0, "liquidator ke aUSD burn hue");
        // $1000 / $900 = 1.111 mWETH + 10% bonus = 1.222 mWETH
        uint256 seized = collateral.balanceOf(liquidator) - liquidatorCollateralBefore;
        require(seized > 1.2 ether && seized < 1.23 ether, "collateral + bonus mila");
    }

    function testCannotLiquidateHealthyPosition() public {
        _openPosition();
        vm.prank(borrower);
        usd.transfer(liquidator, 1000 ether);
        vm.prank(liquidator);
        vm.expectRevert(); // HF 2 hai, liquidation nahi ho sakti
        engine.liquidate(borrower, 1000 ether);
    }
}
