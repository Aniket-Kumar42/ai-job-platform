variable "name" {
  description = "Container name"
  type        = string
}

variable "alias" {
  description = "Hostname / network alias used by other containers and Nagios"
  type        = string
}

variable "role" {
  description = "Puppet role (web or lb), passed as the node_role fact"
  type        = string
}

variable "image" {
  description = "Image ID of the Puppet node image"
  type        = string
}

variable "network" {
  description = "Docker network name"
  type        = string
}

variable "puppet_dir" {
  description = "Absolute path of the puppet/ directory"
  type        = string
}

variable "frontend_dir" {
  description = "Absolute path of the frontend directory"
  type        = string
}

variable "env" {
  description = "Extra environment variables (FACTER_* become Puppet facts)"
  type        = list(string)
  default     = []
}

variable "publish_port" {
  description = "Host port to publish container port 80 on (0 = do not publish)"
  type        = number
  default     = 0
}
