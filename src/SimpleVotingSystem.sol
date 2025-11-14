// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/access/AccessControl.sol";

contract SimpleVotingSystem is Ownable, AccessControl {

    bytes32 public constant PHASE1_ADMIN = keccak256("PHASE1_ADMIN");
    bytes32 public constant PHASE2_ADMIN = keccak256("PHASE2_ADMIN");
    bytes32 public constant PHASE3_ADMIN = keccak256("PHASE3_ADMIN");
    bytes32 public constant PHASE4_ADMIN = keccak256("PHASE4_ADMIN");

    enum Phase { None, Registration, Donation, Voting, Tally }
    Phase public currentPhase;

    struct Candidate {
        uint id;
        string name;
        uint voteCount;
    }

    mapping(uint => Candidate) public candidates;
    uint[] public candidateIds;

    mapping(address => bool) public hasVoted;

    event PhaseStarted(Phase phase);
    event PhaseEnded(Phase phase);
    event CandidateAdded(uint id, string name);
    event Voted(address voter, uint candidateId);
    event Donated(address donor, uint amount);

    constructor() Ownable(msg.sender) {
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender); /
    }


    function setPhaseAdmin(uint phaseNumber, address admin) external onlyOwner {
        if (phaseNumber == 1) _grantRole(PHASE1_ADMIN, admin);
        if (phaseNumber == 2) _grantRole(PHASE2_ADMIN, admin);
        if (phaseNumber == 3) _grantRole(PHASE3_ADMIN, admin);
        if (phaseNumber == 4) _grantRole(PHASE4_ADMIN, admin);
    }

    function startPhase(uint phaseNumber) external {
        require(currentPhase == Phase.None, "phase active");

        if (phaseNumber == 1)
            require(msg.sender == owner() || hasRole(PHASE1_ADMIN, msg.sender));
        if (phaseNumber == 2)
            require(msg.sender == owner() || hasRole(PHASE2_ADMIN, msg.sender));
        if (phaseNumber == 3)
            require(msg.sender == owner() || hasRole(PHASE3_ADMIN, msg.sender));
        if (phaseNumber == 4)
            require(msg.sender == owner() || hasRole(PHASE4_ADMIN, msg.sender));

        currentPhase = Phase(phaseNumber);
        emit PhaseStarted(currentPhase);
    }

    function endPhase() external {
        require(currentPhase != Phase.None, "no phase active");
        emit PhaseEnded(currentPhase);
        currentPhase = Phase.None;
    }

    function addCandidate(string memory _name) external {
        require(currentPhase == Phase.Registration, "not registration");

        require(
            msg.sender == owner() || hasRole(PHASE1_ADMIN, msg.sender),
            "not admin"
        );

        uint id = candidateIds.length + 1;
        candidates[id] = Candidate(id, _name, 0);
        candidateIds.push(id);

        emit CandidateAdded(id, _name);
    }

    function donate() external payable {
        require(currentPhase == Phase.Donation, "not donation");
        require(msg.value > 0, "send eth");

        payable(owner()).transfer(msg.value);
        emit Donated(msg.sender, msg.value);
    }

    function vote(uint candidateId) external {
        require(currentPhase == Phase.Voting, "not voting");
        require(!hasVoted[msg.sender], "already voted");
        require(candidateId > 0 && candidateId <= candidateIds.length, "invalid id");

        hasVoted[msg.sender] = true;
        candidates[candidateId].voteCount++;

        emit Voted(msg.sender, candidateId);
    }

    function tallyWinner()
        external
        view
        returns (uint winnerId, string memory winnerName, uint votes)
    {
        require(currentPhase == Phase.Tally, "not tally");

        uint max = 0;
        uint best = 0;

        for (uint i = 0; i < candidateIds.length; i++) {
            uint cid = candidateIds[i];
            if (candidates[cid].voteCount > max) {
                max = candidates[cid].voteCount;
                best = cid;
            }
        }

        if (best > 0) {
            return (best, candidates[best].name, candidates[best].voteCount);
        }

        return (0, "", 0);
    }
    function supportsInterface(bytes4 interfaceId)
        public
        view
        override(AccessControl)
        returns (bool)
    {
        return super.supportsInterface(interfaceId);
    }
}
