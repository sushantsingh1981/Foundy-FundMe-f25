// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";

contract FundMeTest is Test{
    FundMe fundMe;
    address USER = makeAddr("user");
    function setUp() external {
        // fundMe = new FundMe();
        DeployFundMe deployFundMe = new DeployFundMe();
        fundMe = deployFundMe.run();
        vm.deal(USER, 10e18);
        
    }

    function testMenimumUsdIsFive() public view {
        assertEq(fundMe.MINIMUM_USD(), 5e18);
    }

    function testOwnerIsMsgSender() public view{
        assertEq(fundMe.getOwner(), msg.sender);
    }

    function testVersionAccurate() public view{
        uint256 version = fundMe.getVersion();
        assertEq(version, 4);
        console.log(version);
    }

    function test_FailWithout_Sending_Enough_Eth() public {
        vm.expectRevert();
        fundMe.fund();
    }

    modifier funded(){
         vm.prank(USER);
        fundMe.fund{value: 1e18}();
        _;
    }

    function testFundUpdatesFundedDataStructure() public funded{
        // vm.prank(USER); 
        // fundMe.fund{value: 1e18}();
        uint256 amountFunded = fundMe.getAddressToAmountFunded(USER);
        assertEq(amountFunded, 1e18);
    }

    function testAddFundersToArrayOfFunder() public funded{
        // vm.prank(USER);
        // fundMe.fund{value: 1e18}();
        
        address funder = fundMe.getFunder(0);
        assertEq(funder, USER);
    }

    function testfailOnlyOwnerCanWithdraw() public funded{
        // vm.prank(USER);
        // fundMe.fund{value: 1e18}();

        vm.expectRevert();
        vm.prank(USER);
        fundMe.withdraw();
    }
    function testWithdrawWithSingleUser() public funded{
        //Arrange
        uint256 startingOwnerBalance = fundMe.getOwner().balance;

        uint256 startingFundMeBalance = address(fundMe).balance;
        //Act
        uint256 gasStart = gasleft();
        vm.txGasPrice(1);
        vm.prank(fundMe.getOwner());
        fundMe.withdraw();

        uint256 gasEnd = gasleft();

        uint256 gasUsed = (gasStart - gasEnd)  * tx.gasprice;
        console.log(gasUsed);
        //Assert

        uint256 endingOwnerBalance = fundMe.getOwner().balance;
        uint256 endingFundMeBalance = address(fundMe).balance;

        assertEq(endingFundMeBalance, 0);
        assertEq(startingFundMeBalance + startingOwnerBalance,  endingOwnerBalance);
    }

    function testWithdrawFromMultipleFunders() public funded{
        uint160 numberOfFunders = 10;
        uint160 startingFunderIndex = 1;
        // creating multiple funders 
        for(uint160 i= startingFunderIndex; i < numberOfFunders; i++){
            //hoax prank and deal both
            hoax(address(i),10e18);
            fundMe.fund{value: 10e18}();
        }
        uint256 startingOwnerBalance = fundMe.getOwner().balance;

        uint256 startingFundMeBalance = address(fundMe).balance;

         vm.startPrank(fundMe.getOwner());
        fundMe.withdraw();
        vm.stopPrank();

        assert(address(fundMe).balance == 0);
        assert(startingFundMeBalance + startingOwnerBalance == fundMe.getOwner().balance);
    }

    function testCheaperWithdrawFromMultipleFunders() public funded{
        uint160 numberOfFunders = 10;
        uint160 startingFunderIndex = 1;
        // creating multiple funders 
        for(uint160 i= startingFunderIndex; i < numberOfFunders; i++){
            //hoax prank and deal both
            hoax(address(i),10e18);
            fundMe.fund{value: 10e18}();
        }
        uint256 startingOwnerBalance = fundMe.getOwner().balance;

        uint256 startingFundMeBalance = address(fundMe).balance;

         vm.startPrank(fundMe.getOwner());
        fundMe.cheaperWithdraw();
        vm.stopPrank();

        assert(address(fundMe).balance == 0);
        assert(startingFundMeBalance + startingOwnerBalance == fundMe.getOwner().balance);
    }
}