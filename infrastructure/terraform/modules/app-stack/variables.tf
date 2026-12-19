variable "name" {
  type        = string
  description = "Name prefix for all resources, e.g. ecommerce-dev"
}
variable "dockerhub_user" {
  type        = string
  description = "Docker Hub username that owns the ecommerce-* images"
}
variable "image_tag" {
  type    = string
  default = "latest"
}
variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}
variable "public_subnet_cidr" {
  type    = string
  default = "10.0.1.0/24"
}
variable "instance_type" {
  type    = string
  default = "t3.small"
}
variable "root_volume_size" {
  type    = number
  default = 12
}
variable "ssh_cidr" {
  type        = string
  default     = null
  description = "Optional CIDR allowed to SSH (e.g. 1.2.3.4/32). Null disables SSH."
}
variable "tags" {
  type    = map(string)
  default = {}
}
