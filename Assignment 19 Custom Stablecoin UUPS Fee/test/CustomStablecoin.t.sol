// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {
    MockCollateral,
    MockPriceFeed,
    AhmedUSD,
    StablecoinEngineV1,
    StablecoinEngineV2
} from "../src/CustomStablecoin.sol";
import {ERC1967Proxy} from "../src/ERC1967Proxy.sol";

interface Vm {
    function prank(address sender) external;
    function expectRevert() external;
}

contract CustomStablecoinTest {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    MockCollateral internal collateral;
    MockPriceFeed internal feed;
    AhmedUSD internal usd;
    ERC1967Proxy internal proxy;
    StablecoinEngineV1 internal engine; // proxy ko V1 samajh kar bulana
    address internal owner = address(0xA11CE);
    address internal borrower = address(0xB0110);
    address internal treasury = address(0x72EA5);
    address internal stranger = address(0xB0B);

    function setUp() public {
        collateral = new MockCollateral();
        feed = new MockPriceFeed(2000e8);
        usd = new AhmedUSD();
        StablecoinEngineV1 implementationV1 = new StablecoinEngineV1();
        bytes memory initData = abi.encodeWithSignature(
            "initialize(address,address,address,address,address)",
            owner,
            address(collateral),
            address(feed),
            address(usd),
            treasury
        );
        proxy = new ERC1967Proxy(address(implementationV1), initData);
        engine = StablecoinEngineV1(address(proxy));
        usd.setEngine(address(proxy)); // minter proxy hai, implementation nahi
        vm.prank(borrower);
        collateral.faucet(10 ether);
        vm.prank(borrower);
        collateral.approve(address(proxy), 10 ether);
    }

    function _openPositionV1() internal {
        vm.prank(borrower);
        engine.depositCollateral(10 ether); // $20,000
        vm.prank(borrower);
        engine.mintStablecoin(5000 ether); // $5,000 debt
    }

    function _upgradeToV2() internal returns (StablecoinEngineV2) {
        StablecoinEngineV2 implementationV2 = new StablecoinEngineV2();
        vm.prank(owner);
        engine.upgradeTo(address(implementationV2));
        return StablecoinEngineV2(address(proxy));
    }

    function testV1MintingIsFeeFree() public {
        _openPositionV1();
        require(engine.version() == 1, "V1 chal raha hai");
        require(engine.mintingFee() == 0, "V1 fee zero");
        require(usd.balanceOf(borrower) == 5000 ether, "poori amount mili");
        require(usd.balanceOf(treasury) == 0, "treasury ko kuch nahi gaya");
    }

    function testUpgradePreservesProxyCollateralAndDebt() public {
        _openPositionV1();
        address proxyBefore = address(proxy);
        StablecoinEngineV2 engineV2 = _upgradeToV2();
        require(address(engineV2) == proxyBefore, "proxy address wahi");
        require(engineV2.version() == 2, "ab V2 hai");
        require(engineV2.collateralDeposited(borrower) == 10 ether, "collateral mehfooz");
        require(engineV2.debtMinted(borrower) == 5000 ether, "debt mehfooz");
        require(usd.balanceOf(borrower) == 5000 ether, "balance mehfooz");
    }

    function testV2MintSendsOneDollarToTreasury() public {
        _openPositionV1();
        StablecoinEngineV2 engineV2 = _upgradeToV2();
        require(engineV2.mintingFee() == 1 ether, "fee flat $1");
        vm.prank(borrower);
        engineV2.mintStablecoin(100 ether);
        require(usd.balanceOf(treasury) == 1 ether, "treasury ko $1 gaya");
        require(usd.balanceOf(borrower) == 5000 ether + 99 ether, "user ko 99 mile");
        require(engineV2.debtMinted(borrower) == 5100 ether, "debt poori 100 barha");
    }

    function testNonOwnerCannotUpgrade() public {
        StablecoinEngineV2 implementationV2 = new StablecoinEngineV2();
        vm.prank(stranger);
        vm.expectRevert();
        engine.upgradeTo(address(implementationV2));
    }

    function testCannotInitializeTwice() public {
        vm.expectRevert();
        engine.initialize(stranger, address(collateral), address(feed), address(usd), stranger);
        require(engine.owner() == owner, "owner nahi badla");
    }

    function testMintTooMuchRevertsAndNoFeeTaken() public {
        _openPositionV1();
        StablecoinEngineV2 engineV2 = _upgradeToV2();
        vm.prank(borrower);
        vm.expectRevert(); // health factor toot jayega
        engineV2.mintStablecoin(6000 ether);
        require(usd.balanceOf(treasury) == 0, "fail mint par fee nahi gayi");
    }
}
