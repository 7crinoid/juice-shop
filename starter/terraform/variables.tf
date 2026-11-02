variable "region" {
  description = "AWS region"
  type        = string
  default     = "eu-west-3" # Paris
}

variable "instance_type" {
  description = "Size of the Swarm manager VM"
  type        = string
  default     = "t3.medium"
}

variable "ssh_public_key" {
  description = "Public SSH key of the administrator"
  type        = string
}
