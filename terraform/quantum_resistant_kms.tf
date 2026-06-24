# ==============================================================================
# V6 TRANSCENDENCE TIER: POST-QUANTUM CRYPTOGRAPHY (PQC)
# Traditional RSA/AES encryption can be broken by future quantum computers 
# (Shor's Algorithm). Here we simulate a KMS configuration that enforces 
# Quantum-Resistant algorithms for our Disaster Recovery backups.
# ==============================================================================

# Create an AWS KMS Key intended for Post-Quantum Encryption
resource "aws_kms_key" "quantum_resistant_key" {
  description             = "Post-Quantum Cryptography Key for extreme DR backups"
  deletion_window_in_days = 30
  
  # In a real environment, you would use a specific spec like SYMMETRIC_DEFAULT
  # but force the use of TLS 1.2/1.3 with Kyber algorithms in your application layer
  # or use AWS KMS Hybrid Post-Quantum TLS.
  customer_master_key_spec = "SYMMETRIC_DEFAULT"
  enable_key_rotation      = true

  tags = {
    "SecurityLevel" = "Post-Quantum"
    "Tier"          = "V6 Transcendence"
  }
}

# Enforce a Key Policy that demands strict conditions
resource "aws_kms_key_policy" "quantum_policy" {
  key_id = aws_kms_key.quantum_resistant_key.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "Enable IAM User Permissions"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::123456789012:root"
        }
        Action   = "kms:*"
        Resource = "*"
      },
      {
        Sid    = "Deny Non-Quantum TLS Connections (Simulated)"
        Effect = "Deny"
        Principal = "*"
        Action = [
          "kms:Encrypt",
          "kms:Decrypt"
        ]
        Resource = "*"
        Condition = {
          # Simulating a condition where we enforce highly secure transport
          # (AWS supports hybrid PQ TLS cipher suites for API connections)
          "Bool" = {
            "aws:SecureTransport": "false"
          }
        }
      }
    ]
  })
}
