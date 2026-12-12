// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title ERC1967Proxy (Assignment 16) - Ahmed Raza
/// @notice Chhota sa proxy: har call implementation ko delegatecall se
///         bhejta hai. Address aur storage proxy ke rehte hain, code
///         implementation ka chalta hai, is liye upgrade par data nahi urta.
contract ERC1967Proxy {
    // ERC-1967 implementation slot
    bytes32 internal constant IMPLEMENTATION_SLOT =
        0x360894a13ba1a3210667c828492db98dca3e2076cc3735a920a3ca505d382bbc;

    error DelegateCallFailed();

    constructor(address impl, bytes memory initData) {
        require(impl != address(0), "implementation zero address");
        assembly {
            sstore(IMPLEMENTATION_SLOT, impl)
        }
        if (initData.length > 0) {
            // forge-lint: disable-next-line(controlled-delegatecall)
            (bool success, bytes memory returnData) = impl.delegatecall(initData);
            if (!success) {
                assembly {
                    revert(add(returnData, 0x20), mload(returnData))
                }
            }
        }
    }

    function implementation() external view returns (address current) {
        assembly {
            current := sload(IMPLEMENTATION_SLOT)
        }
    }

    // forge-lint: disable-next-item(missing-events-access-control, controlled-delegatecall)
    fallback() external payable {
        address impl;
        assembly {
            impl := sload(IMPLEMENTATION_SLOT)
        }
        assembly {
            calldatacopy(0, 0, calldatasize())
            let result := delegatecall(gas(), impl, 0, calldatasize(), 0, 0)
            returndatacopy(0, 0, returndatasize())
            switch result
            case 0 { revert(0, returndatasize()) }
            default { return(0, returndatasize()) }
        }
    }

    receive() external payable {}
}
