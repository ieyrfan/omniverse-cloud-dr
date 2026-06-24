// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title DisasterRecoveryCompliance
 * @dev Implements an immutable Web3 Audit Trail for Disaster Recovery events.
 * Used to prove to auditors (e.g. SOC2, ISO27001) that DR failovers were executed
 * and their exact state is cryptographically secured on the Ethereum Blockchain.
 */
contract DisasterRecoveryCompliance {
    
    struct DREvent {
        uint256 timestamp;
        string cloudProviderFailed;
        string cloudProviderActive;
        string aiActionTaken;
        string triggerReason;
    }

    // Immutable array of all global catastrophe events
    DREvent[] public auditTrail;
    address public immutable authorizedAIAgent;

    // Emitted when a new DR event is logged to the blockchain
    event DREventLogged(
        uint256 timestamp, 
        string cloudProviderFailed, 
        string cloudProviderActive, 
        string triggerReason
    );

    /**
     * @dev Sets the deploying address as the only authorized AI Agent that can log events.
     */
    constructor() {
        authorizedAIAgent = msg.sender;
    }

    /**
     * @dev Restricts functions to the AI SRE Agent only.
     */
    modifier onlyAIAgent() {
        require(msg.sender == authorizedAIAgent, "Unauthorized: Only the AI SRE Agent can log DR events.");
        _;
    }

    /**
     * @dev Logs a massive failover event permanently on-chain.
     * @param _failedProvider Name of the failed cloud (e.g., "AWS EKS US-East")
     * @param _activeProvider Name of the activated cloud (e.g., "GCP GKE Europe")
     * @param _action Code executed by the AI (e.g., "terraform apply auto-approve")
     * @param _reason The error or catastrophe detected (e.g., "Ransomware detection / AZ Down")
     */
    function logFailoverEvent(
        string memory _failedProvider,
        string memory _activeProvider,
        string memory _action,
        string memory _reason
    ) public onlyAIAgent {
        
        auditTrail.push(DREvent({
            timestamp: block.timestamp,
            cloudProviderFailed: _failedProvider,
            cloudProviderActive: _activeProvider,
            aiActionTaken: _action,
            triggerReason: _reason
        }));

        emit DREventLogged(block.timestamp, _failedProvider, _activeProvider, _reason);
    }

    /**
     * @dev Returns the total number of apocalyptic events survived by the infrastructure.
     */
    function getTotalEvents() public view returns (uint256) {
        return auditTrail.length;
    }
}
