variable "gcp_project_id" {
  description = "GCP Project ID"
  type        = string
  default     = "inspiring-being-516406-v8"
}

variable "gcp_region" {
  description = "GCP region"
  type        = string
  default     = "us-central1"
}

variable "gke_cluster_name" {
  description = "GKE cluster name"
  type        = string
  default     = "demo-cluster"

  validation {
    condition     = length(var.gke_cluster_name) >= 1 && length(var.gke_cluster_name) <= 40
    error_message = "The GKE cluster name must contain 1 to 40 characters."
  }
}

variable "argocd_release_name" {
  description = "Argo CD Helm release name"
  type        = string
  default     = "argocd"
}

variable "argocd_namespace" {
  description = "Namespace where Argo CD is installed"
  type        = string
  default     = "argocd"
}

variable "argocd_chart_version" {
  description = "Argo CD Helm chart version"
  type        = string
  default     = "7.7.16"
}
