# ---------------------------------------
# Enable Required APIs
# ---------------------------------------

resource "google_project_service" "apis" {
  for_each = toset([
    "compute.googleapis.com",
    "container.googleapis.com",
    "iam.googleapis.com"
  ])

  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}

# ---------------------------------------
# Create Custom VPC
# ---------------------------------------

resource "google_compute_network" "vpc" {
  name                    = "${var.cluster_name}-vpc"
  project                 = var.project_id
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"

  depends_on = [
    google_project_service.apis
  ]
}

# ---------------------------------------
# Create Subnet
# ---------------------------------------

resource "google_compute_subnetwork" "subnet" {
  name          = "${var.cluster_name}-subnet"
  project       = var.project_id
  region        = var.region
  network       = google_compute_network.vpc.id
  ip_cidr_range = "10.10.0.0/20"

  # GKE Pod IP range
  secondary_ip_range {
    range_name    = "gke-pods"
    ip_cidr_range = "10.20.0.0/16"
  }

  # GKE Service IP range
  secondary_ip_range {
    range_name    = "gke-services"
    ip_cidr_range = "10.30.0.0/20"
  }

  private_ip_google_access = true
}

# ---------------------------------------
# Create Regional GKE Cluster
# ---------------------------------------

resource "google_container_cluster" "cluster" {
  name     = var.cluster_name
  project  = var.project_id
  location = var.region

  network    = google_compute_network.vpc.id
  subnetwork = google_compute_subnetwork.subnet.id

  networking_mode = "VPC_NATIVE"

  # Use existing custom secondary ranges
  ip_allocation_policy {
    cluster_secondary_range_name  = "gke-pods"
    services_secondary_range_name = "gke-services"
  }

  # Create cluster without retaining default node pool
  initial_node_count       = 0

  # Regional cluster configuration
  release_channel {
    channel = "REGULAR"
  }

  deletion_protection = false

  depends_on = [
    google_project_service.apis
  ]
}

# ---------------------------------------
# Create Separate Node Pool
# ---------------------------------------

resource "google_container_node_pool" "node_pool" {
  name     = "${var.cluster_name}-node-pool"
  project  = var.project_id
  location = var.region
  cluster  = google_container_cluster.cluster.name

  # Keep the initial node pool in one zone
  # while retaining a regional control plane.
  node_locations = ["${var.region}-a"]

  initial_node_count = var.node_count

  autoscaling {
    min_node_count = var.min_nodes
    max_node_count = var.max_nodes
  }

  management {
    auto_repair  = true
    auto_upgrade = true
  }

  node_config {
    machine_type = var.machine_type
    service_account = var.node_service_account
    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform"
    ]

    labels = {
      environment = "training"
      managed_by  = "terraform"
    }

    tags = [
      "gke-node",
      "terraform-managed"
    ]

    metadata = {
      disable-legacy-endpoints = "true"
    }
  }

  depends_on = [
    google_container_cluster.cluster
  ]
}