// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/access/AccessControl.sol";
import "@openzeppelin/contracts/utils/math/Math.sol";

interface IExplorerPassSBT {
    function balanceOf(address owner) external view returns (uint256);
    function holderPassId(address owner) external view returns (uint256);
}

/**
 * @title QuadraticGrantPool
 * @notice Sybil-resistant exhibit micro-grant allocation contract. Verified museum
 *         visitors holding a non-transferable ExplorerPassSBT allocate 100 Impact
 *         Credits across vetted field research projects using quadratic weighting.
 */
contract QuadraticGrantPool is AccessControl {
    bytes32 public constant ROUND_ADMIN_ROLE = keccak256("ROUND_ADMIN_ROLE");

    uint256 public constant CREDITS_PER_PASS = 100;

    struct GrantCandidate {
        string projectName;
        string projectHandle; // e.g., "pristine-seas.natgeo"
        address escrowAddress;
        uint256 totalQuadraticVotes;
        uint256 totalCreditsAllocated;
    }

    IExplorerPassSBT public immutable passContract;
    string public roundTitle;
    bool public roundActive;

    GrantCandidate[] public candidates;

    // Tracks whether a specific Soulbound tokenId has already voted in this round
    mapping(uint256 => bool) public hasPassVoted;
    // Tracks quadratic votes cast per passId => candidateId
    mapping(uint256 => mapping(uint256 => uint256)) public passVotesForCandidate;

    event RoundStatusChanged(bool active);
    event CandidateAdded(uint256 indexed candidateId, string projectName, string projectHandle);
    event QuadraticBallotCast(
        uint256 indexed passId,
        address indexed voter,
        uint256[] creditsAllocated
    );

    error RoundNotActive();
    error InvalidPassHolder();
    error PassAlreadyVoted(uint256 passId);
    error InvalidAllocationLength();
    error CreditBudgetExceeded(uint256 used, uint256 maxAllowed);
    error ZeroCreditsAllocated();

    constructor(
        address _passContract,
        string memory _roundTitle,
        address _admin
    ) {
        passContract = IExplorerPassSBT(_passContract);
        roundTitle = _roundTitle;
        roundActive = true;

        _grantRole(DEFAULT_ADMIN_ROLE, _admin);
        _grantRole(ROUND_ADMIN_ROLE, _admin);
    }

    /**
     * @notice Registers a vetted conservation or biohealth project for visitor voting.
     */
    function addCandidate(
        string calldata projectName,
        string calldata projectHandle,
        address escrowAddress
    ) external onlyRole(ROUND_ADMIN_ROLE) {
        candidates.push(
            GrantCandidate({
                projectName: projectName,
                projectHandle: projectHandle,
                escrowAddress: escrowAddress,
                totalQuadraticVotes: 0,
                totalCreditsAllocated: 0
            })
        );
        emit CandidateAdded(candidates.length - 1, projectName, projectHandle);
    }

    /**
     * @notice Casts a quadratic ballot across all active candidates in a single
     *         gasless transaction (sponsored via ERC-4337 Paymaster).
     * @param credits Array of credits allocated to each candidate index; sum <= 100.
     */
    function castBallot(uint256[] calldata credits) external {
        if (!roundActive) revert RoundNotActive();
        if (passContract.balanceOf(msg.sender) == 0) revert InvalidPassHolder();

        uint256 passId = passContract.holderPassId(msg.sender);
        if (hasPassVoted[passId]) revert PassAlreadyVoted(passId);
        if (credits.length != candidates.length) revert InvalidAllocationLength();

        uint256 totalCreditsUsed = 0;

        for (uint256 i = 0; i < credits.length; i++) {
            uint256 allocated = credits[i];
            if (allocated > 0) {
                totalCreditsUsed += allocated;
                uint256 quadraticWeight = Math.sqrt(allocated);

                candidates[i].totalCreditsAllocated += allocated;
                candidates[i].totalQuadraticVotes += quadraticWeight;
                passVotesForCandidate[passId][i] = quadraticWeight;
            }
        }

        if (totalCreditsUsed == 0) revert ZeroCreditsAllocated();
        if (totalCreditsUsed > CREDITS_PER_PASS) {
            revert CreditBudgetExceeded(totalCreditsUsed, CREDITS_PER_PASS);
        }

        hasPassVoted[passId] = true;
        emit QuadraticBallotCast(passId, msg.sender, credits);
    }

    function setRoundActive(bool _active) external onlyRole(ROUND_ADMIN_ROLE) {
        roundActive = _active;
        emit RoundStatusChanged(_active);
    }

    function getCandidateCount() external view returns (uint256) {
        return candidates.length;
    }
}
