// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title Peer-to-Peer Decentralized Micro-Insurance Platform
 * @dev A simple decentralized insurance model where users can buy policies and claim insurance
 */
contract MicroInsurance {
    address public insurer;
    uint256 public policyCounter;

    struct Policy {
        uint256 id;
        address holder;
        uint256 premium;
        uint256 coverageAmount;
        bool active;
        bool claimed;
    }

    mapping(uint256 => Policy) public policies;

    event PolicyPurchased(uint256 indexed policyId, address indexed holder, uint256 premium, uint256 coverageAmount);
    event ClaimSubmitted(uint256 indexed policyId, address indexed holder, uint256 coverageAmount);
    event ClaimApproved(uint256 indexed policyId, address indexed holder, uint256 payout);

    constructor() {
        insurer = msg.sender;
        policyCounter = 0;
    }

    /**
     * @dev Core Function 1: Purchase a policy by paying premium
     */
    function purchasePolicy(uint256 coverageAmount) external payable {
        require(msg.value > 0, "Premium must be greater than zero");
        require(coverageAmount > 0, "Coverage must be greater than zero");

        policyCounter++;
        policies[policyCounter] = Policy({
            id: policyCounter,
            holder: msg.sender,
            premium: msg.value,
            coverageAmount: coverageAmount,
            active: true,
            claimed: false
        });

        emit PolicyPurchased(policyCounter, msg.sender, msg.value, coverageAmount);
    }

    /**
     * @dev Core Function 2: Submit an insurance claim
     */
    function submitClaim(uint256 policyId) external {
        Policy storage policy = policies[policyId];
        require(policy.holder == msg.sender, "Not the policy holder");
        require(policy.active, "Policy is not active");
        require(!policy.claimed, "Claim already submitted");

        policy.claimed = true;
        emit ClaimSubmitted(policyId, msg.sender, policy.coverageAmount);
    }

    /**
     * @dev Core Function 3: Approve claim (only insurer can approve)
     */
    function approveClaim(uint256 policyId) external {
        require(msg.sender == insurer, "Only insurer can approve claims");

        Policy storage policy = policies[policyId];
        require(policy.claimed, "Claim not submitted");
        require(policy.active, "Policy not active");

        policy.active = false;
        payable(policy.holder).transfer(policy.coverageAmount);

        emit ClaimApproved(policyId, policy.holder, policy.coverageAmount);
    }
}

