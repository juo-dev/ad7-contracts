// SPDX-License-Identifier: CC0-1.0

pragma solidity 0.8.9;

import {Test} from "../../lib/forge-std/src/Test.sol";
import {Ad7SftMarketplace} from "../../contracts/Ad7SftMarketplace.sol";
import {Ad7MarketplaceRoyalties} from "../../contracts/Ad7MarketplaceRoyalties.sol";
import {SftRolesRegistrySingleRole} from "../../contracts/mocks/SftRolesRegistrySingleRole.sol";
import {MockERC1155} from "../../contracts/mocks/MockERC1155.sol";
import {MockERC20} from "../../contracts/mocks/MockERC20.sol";

contract SetupTest is Test {
    Ad7SftMarketplace public marketplace;
    Ad7MarketplaceRoyalties public royalties;
    SftRolesRegistrySingleRole public rolesRegistry;
    MockERC1155 public sft;
    MockERC20 public feeToken;

    uint64 public constant MAX_DURATION = 90 days;
    uint256 public constant tokenId = 1;
    uint256 public constant tokenAmount = 1;

    address public operator = vm.addr(1);
    address public lender = vm.addr(2);
    address public borrower = vm.addr(3);

    bytes32 public constant UNIQUE_ROLE = keccak256("UNIQUE_ROLE");

    function setUp() public virtual {
        operator = address(this);

        _deployContracts();

        _setupContracts();
    }

    function _deployContracts() internal {
        rolesRegistry = new SftRolesRegistrySingleRole(address(0)); // marketplace address will be set later
        royalties = new Ad7MarketplaceRoyalties();
        royalties.initialize(
            address(this),
            address(rolesRegistry),
            address(0),
            MAX_DURATION
        );
        marketplace = new Ad7SftMarketplace();
        marketplace.initialize(address(this), address(royalties));
        feeToken = new MockERC20();
        sft = new MockERC1155();
    }

    function _setupContracts() internal {
        bool[] memory _isTrusted = new bool[](1);
        _isTrusted[0] = true;
        address[] memory _tokenAddresses = new address[](1);
        _tokenAddresses[0] = address(sft);
        address[] memory _feeTokenAddresses = new address[](1);
        _feeTokenAddresses[0] = address(feeToken);

        sft.mint(address(lender), tokenId, tokenAmount, "");
        royalties.setTrustedFeeTokenForToken(
            _tokenAddresses,
            _feeTokenAddresses,
            _isTrusted
        );
        royalties.setRolesRegistry(address(sft), address(rolesRegistry));
    }
}
