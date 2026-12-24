# Required Mandatory Variables
variable "project_id" {
  type = string
}
variable "region" {
  type    = string
  default = "us-central1"
}
variable "cluster_name" {
  type = string
}
variable "node_service_account" {
  type = string
}

# Optional Variables
variable "machine_type" {
  type    = string
  default = "e2-medium"
}
variable "node_count" {
  type    = number
  default = 1
}
variable "min_nodes" {
  type    = number
  default = 1
}
variable "max_nodes" {
  type    = number
  default = 2
}
 