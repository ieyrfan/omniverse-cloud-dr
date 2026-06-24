# IAM Role for AWS Backup
resource "aws_iam_role" "backup_role" {
  name = "${var.environment}-backup-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "backup.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "backup_role_policy" {
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup"
  role       = aws_iam_role.backup_role.name
}

# Vault in Primary Region
resource "aws_backup_vault" "primary_vault" {
  name = "${var.environment}-primary-vault"
}

# Vault in Secondary (DR) Region (Using the 'dr' provider alias)
resource "aws_backup_vault" "dr_vault" {
  provider = aws.dr
  name     = "${var.environment}-dr-vault"
}

# The Backup Plan
resource "aws_backup_plan" "dr_plan" {
  name = "${var.environment}-dr-plan"

  rule {
    rule_name         = "daily-backup-with-dr-copy"
    target_vault_name = aws_backup_vault.primary_vault.name
    schedule          = "cron(0 12 * * ? *)" # Runs Daily at 12:00 UTC

    lifecycle {
      delete_after = 14 # Keep backups in primary region for 14 days
    }

    # Cross-Region Copy to DR Vault! This is the Disaster Recovery part.
    copy_action {
      destination_vault_arn = aws_backup_vault.dr_vault.arn
      lifecycle {
        delete_after = 30 # Keep DR backups for 30 days
      }
    }
  }
}

# Select Resources to Backup (Any resource tagged with Backup = true)
resource "aws_backup_selection" "web_server_backup" {
  iam_role_arn = aws_iam_role.backup_role.arn
  name         = "${var.environment}-web-backup-selection"
  plan_id      = aws_backup_plan.dr_plan.id

  selection_tag {
    type  = "STRINGEQUALS"
    key   = "Backup"
    value = "true"
  }
}
