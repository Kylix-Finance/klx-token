// SPDX-License-Identifier: UNLICENSED
pragma solidity 0.8.38;

import {KlxToken} from "../src/KlxToken.sol";

interface Vm {
    function addr(uint256) external returns (address);
    function sign(uint256, bytes32) external returns (uint8, bytes32, bytes32);
    function expectRevert(bytes4) external;
    function prank(address) external;
}

contract KlxTokenTest {
    Vm constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    uint256 constant SUPPLY = 1_000_000_000 ether;
    uint256 constant TEST_KEY = 12345; // Local fixture only. Never fund this account.
    address constant OTHER = address(0x2222);
    address holder;
    KlxToken token;

    function setUp() public {
        holder = vm.addr(TEST_KEY);
        token = new KlxToken(holder, OTHER);
    }

    function testIdentityAndSupply() public view {
        require(keccak256(bytes(token.name())) == keccak256("Kylix"));
        require(keccak256(bytes(token.symbol())) == keccak256("KLX"));
        require(token.decimals() == 18 && token.totalSupply() == SUPPLY);
        require(token.balanceOf(holder) + token.balanceOf(OTHER) == SUPPLY);
    }

    function testRejectInvalidRecipients() public {
        vm.expectRevert(KlxToken.InvalidGenesisRecipients.selector);
        new KlxToken(address(0), OTHER);
        vm.expectRevert(KlxToken.InvalidGenesisRecipients.selector);
        new KlxToken(holder, holder);
    }

    function testFuzzExactTransferAndBurn(uint256 amount) public {
        uint256 beforeHolder = token.balanceOf(holder);
        uint256 beforeOther = token.balanceOf(OTHER);
        amount %= beforeHolder + 1;
        vm.prank(holder);
        require(token.transfer(OTHER, amount));
        require(token.balanceOf(holder) == beforeHolder - amount);
        require(token.balanceOf(OTHER) == beforeOther + amount);
        require(token.totalSupply() == SUPPLY);
        vm.prank(OTHER);
        token.burn(amount);
        require(token.balanceOf(OTHER) == beforeOther);
        require(token.totalSupply() == SUPPLY - amount);
    }

    function testApprovalLimitsSpending() public {
        vm.prank(holder);
        require(token.approve(address(this), 25 ether));
        require(token.transferFrom(holder, OTHER, 25 ether));
        require(token.allowance(holder, address(this)) == 0);
        (bool ok,) = address(token).call(abi.encodeCall(token.transferFrom, (holder, OTHER, 1)));
        require(!ok);
    }

    function testPermitSetsAllowanceOnce() public {
        bytes32 typeHash =
            keccak256("Permit(address owner,address spender,uint256 value,uint256 nonce,uint256 deadline)");
        uint256 deadline = block.timestamp + 1 hours;
        bytes32 data = keccak256(abi.encode(typeHash, holder, OTHER, 7 ether, 0, deadline));
        bytes32 digest = keccak256(abi.encodePacked(hex"1901", token.DOMAIN_SEPARATOR(), data));
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(TEST_KEY, digest);
        token.permit(holder, OTHER, 7 ether, deadline, v, r, s);
        require(token.allowance(holder, OTHER) == 7 ether && token.nonces(holder) == 1);
        (bool ok,) = address(token).call(abi.encodeCall(token.permit, (holder, OTHER, 7 ether, deadline, v, r, s)));
        require(!ok);
    }

    function testNoPublicMintOrThirdPartyBurn() public {
        vm.prank(holder);
        (bool minted,) = address(token).call(abi.encodeWithSignature("mint(address,uint256)", holder, 1));
        vm.prank(holder);
        (bool burned,) = address(token).call(abi.encodeWithSignature("burnFrom(address,uint256)", OTHER, 1));
        require(!minted && !burned && token.totalSupply() == SUPPLY);
    }
}
