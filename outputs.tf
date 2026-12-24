output "cluster_name" {
  description = "GKE cluster name"
  value       = google_container_cluster.cluster.name
}

output "cluster_location" {
  description = "GKE cluster region"
  value       = google_container_cluster.cluster.location
}

output "cluster_endpoint" {
  description = "GKE API endpoint"
  value       = google_container_cluster.cluster.endpoint
  sensitive   = true
}

output "vpc_name" {
  description = "Created VPC name"
  value       = google_compute_network.vpc.name
}

output "subnet_name" {
  description = "Created subnet name"
  value       = google_compute_subnetwork.subnet.name
}

output "node_pool_name" {
  description = "Created node pool name"
  value       = google_container_node_pool.node_pool.name
}