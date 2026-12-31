// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/access/AccessControl.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

/**
 * @title MilestoneEscrow
 * @notice Auditable conservation and biohealth grant treasury. Locks stablecoin
 *         matching funds and releases tranches strictly after scientific verifiers
 *         (e.g., Marapp satellite pipelines or field reviewers) sign milestone attestations.
 */
contract MilestoneEscrow is AccessControl, ReentrancyGuard {
    using SafeERC20 for IERC20;

    bytes32 public constant SCIENTIFIC_ORACLE_ROLE = keccak256("SCIENTIFIC_ORACLE_ROLE");
    bytes32 public constant TREASURY_ADMIN_ROLE = keccak256("TREASURY_ADMIN_ROLE");

    struct Milestone {
        string title;
        uint256 allocationAmount;
        bytes32 telemetryHash; // SHA-256 hash of satellite/field verification report
        bool verified;
        bool released;
    }

    IERC20 public immutable settlementToken; // e.g., USDC on Base / Arbitrum
    address public immutable granteeAddress;  // Verified project address (e.g., okavango.natgeo)
    string public projectHandle;

    Milestone[] public milestones;
    uint256 public totalCommitted;

    event FundsDeposited(address indexed donor, uint256 amount);
    event MilestoneAdded(uint256 indexed milestoneId, string title, uint256 amount);
    event MilestoneVerified(
        uint256 indexed milestoneId,
        bytes32 telemetryHash,
        address indexed verifier
    );
    event TrancheReleased(
        uint256 indexed milestoneId,
        address indexed grantee,
        uint256 amount
    );

    error InvalidMilestoneId();
    error MilestoneAlreadyVerified();
    error MilestoneNotVerified();
    error TrancheAlreadyReleased();
    error InsufficientEscrowBalance(uint256 required, uint256 available);

    constructor(
        address _settlementToken,
        address _granteeAddress,
        string memory _projectHandle,
        address _admin,
        address _scientificOracle
    ) {
        settlementToken = IERC20(_settlementToken);
        granteeAddress = _granteeAddress;
        projectHandle = _projectHandle;

        _grantRole(DEFAULT_ADMIN_ROLE, _admin);
        _grantRole(TREASURY_ADMIN_ROLE, _admin);
        _grantRole(SCIENTIFIC_ORACLE_ROLE, _scientificOracle);
    }

    /**
     * @notice Allows philanthropic sponsors or matching pools to fund the escrow.
     */
    function depositFunds(uint256 amount) external nonReentrant {
        settlementToken.safeTransferFrom(msg.sender, address(this), amount);
        emit FundsDeposited(msg.sender, amount);
    }

    /**
     * @notice Defines a verifiable conservation or biohealth milestone tranche.
     */
    function addMilestone(string calldata title, uint256 allocationAmount)
        external
        onlyRole(TREASURY_ADMIN_ROLE)
    {
        milestones.push(
            Milestone({
                title: title,
                allocationAmount: allocationAmount,
                telemetryHash: bytes32(0),
                verified: false,
                released: false
            })
        );
        totalCommitted += allocationAmount;
        emit MilestoneAdded(milestones.length - 1, title, allocationAmount);
    }

    /**
     * @notice Called by the scientific verifier / Marapp oracle pipeline once field
     *         or satellite telemetry confirms the milestone criteria are met.
     */
    function attestMilestone(uint256 milestoneId, bytes32 telemetryHash)
        external
        onlyRole(SCIENTIFIC_ORACLE_ROLE)
    {
        if (milestoneId >= milestones.length) revert InvalidMilestoneId();
        Milestone storage m = milestones[milestoneId];
        if (m.verified) revert MilestoneAlreadyVerified();

        m.verified = true;
        m.telemetryHash = telemetryHash;

        emit MilestoneVerified(milestoneId, telemetryHash, msg.sender);
    }

    /**
     * @notice Releases the verified tranche to the vetted Explorer/project wallet.
     */
    function releaseTranche(uint256 milestoneId)
        external
        nonReentrant
        onlyRole(TREASURY_ADMIN_ROLE)
    {
        if (milestoneId >= milestones.length) revert InvalidMilestoneId();
        Milestone storage m = milestones[milestoneId];

        if (!m.verified) revert MilestoneNotVerified();
        if (m.released) revert TrancheAlreadyReleased();

        uint256 balance = settlementToken.balanceOf(address(this));
        if (balance < m.allocationAmount) {
            revert InsufficientEscrowBalance(m.allocationAmount, balance);
        }

        m.released = true;
        settlementToken.safeTransfer(granteeAddress, m.allocationAmount);

        emit TrancheReleased(milestoneId, granteeAddress, m.allocationAmount);
    }

    function getMilestoneCount() external view returns (uint256) {
        return milestones.length;
    }
}
