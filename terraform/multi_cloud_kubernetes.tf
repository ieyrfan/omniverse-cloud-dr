# ==============================================================================
# V4 GOD-TIER: MULTI-CLOUD KUBERNETES DISASTER RECOVERY
# Demonstrates an Active-Passive Kubernetes Architecture across AWS and Google Cloud
# ==============================================================================

# Configure the Google Cloud Provider for the DR Site
provider "google" {
  project = "my-gcp-portfolio-project"
  region  = "europe-west1" # Deep failover to Europe
}

# ---------------------------------------------------------
# AWS PRIMARY SITE (AMAZON EKS)
# ---------------------------------------------------------
module "eks_primary" {
  source          = "terraform-aws-modules/eks/aws"
  version         = "~> 19.0"
  cluster_name    = "${var.environment}-primary-eks"
  cluster_version = "1.27"
  vpc_id          = aws_vpc.main.id
  subnet_ids      = [aws_subnet.public.id, aws_subnet.public_2.id]

  eks_managed_node_groups = {
    standard_node_group = {
      min_size     = 2
      max_size     = 5
      desired_size = 3
      instance_types = ["t3.medium"]
    }
  }

  tags = {
    Environment = "Primary"
    Purpose     = "Portfolio Showcase V4"
  }
}

# ---------------------------------------------------------
# GOOGLE CLOUD DR SITE (GOOGLE KUBERNETES ENGINE - GKE)
# ---------------------------------------------------------
resource "google_container_cluster" "gke_dr" {
  name     = "${var.environment}-dr-gke"
  location = "europe-west1-b"

  # Keep cluster empty (0 nodes) initially to save cost (Cold Standby)
  remove_default_node_pool = true
  initial_node_count       = 1
}

resource "google_container_node_pool" "primary_preemptible_nodes" {
  name       = "my-node-pool"
  location   = "europe-west1-b"
  cluster    = google_container_cluster.gke_dr.name
  node_count = 1 # AI will scale this up to 5 when disaster strikes

  node_config {
    preemptible  = true
    machine_type = "e2-medium"

    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform"
    ]
  }
}

# ---------------------------------------------------------
# VELERO BACKUP (KUBERNETES STATE REPLICATION)
# ---------------------------------------------------------
# In a real cluster, we would install Velero via Helm to sync EKS state to GKE.
# resource "helm_release" "velero_primary" {
#   name       = "velero"
#   repository = "https://vmware-tanzu.github.io/helm-charts"
#   chart      = "velero"
# }
