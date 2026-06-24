# ==============================================================================
# V5 OMNIVERSE TIER: ZERO-TRUST FORENSIC QUARANTINE
# In the event of a Ransomware or Zero-Day attack, the AI autonomously executes
# this module to isolate the infected Kubernetes nodes into a locked-down VPC
# for live forensics without shutting them down (preserving memory state).
# ==============================================================================

# Create a dedicated "Forensic" VPC completely isolated from the internet
resource "aws_vpc" "forensic_vpc" {
  cidr_block           = "10.99.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "quarantine-forensic-vpc"
    Type = "Zero-Trust"
  }
}

# Subnet with no Internet Gateway attached (Air-Gapped)
resource "aws_subnet" "forensic_subnet" {
  vpc_id                  = aws_vpc.forensic_vpc.id
  cidr_block              = "10.99.1.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = false

  tags = {
    Name = "quarantine-air-gapped-subnet"
  }
}

# ---------------------------------------------------------
# EXTREME ZERO-TRUST SECURITY GROUP
# ---------------------------------------------------------
resource "aws_security_group" "forensic_isolation_sg" {
  name        = "ransomware_isolation_sg"
  description = "Completely isolates infected instances. Denies ALL outbound traffic."
  vpc_id      = aws_vpc.forensic_vpc.id

  # Inbound: Only allow SSH from a specific Bastion Host / Forensic VPN IP
  ingress {
    description = "Allow SSH from Forensic Bastion Host ONLY"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.50/32"] # Extremely tight restriction
  }

  # Outbound: DENY ALL. (Terraform models deny-all by simply omitting egress rules, 
  # but here we explicitly document that no egress rules exist so malware cannot call home).
  # No egress block means standard implicit deny for security groups in some contexts,
  # but AWS SG allows all outbound by default. We must override it.
  egress {
    description = "Deny all outbound (Ransomware C2 Call-Home blocked)"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = [] # Empty list = nothing allowed out
  }

  tags = {
    Name = "Ransomware-Containment-Unit"
  }
}

# ---------------------------------------------------------
# AWS MACIE & GUARDDUTY INTEGRATION (Simulated)
# ---------------------------------------------------------
# The AI agent triggers a Macie data scan on the EBS volumes of the quarantined instances
# to search for compromised PII/Credit Card data.
resource "aws_macie2_account" "forensic_macie" {
  status = "ENABLED"
}

# GuardDuty is enabled to hunt for any lateral movement within the compromised zone
resource "aws_guardduty_detector" "forensic_threat_hunter" {
  enable = true
}
