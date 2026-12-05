variable "docker_host" {
  description = "Docker daemon socket. On Docker Desktop for Mac the default usually works; if not, use unix:///Users/<you>/.docker/run/docker.sock"
  type        = string
  default     = "unix:///var/run/docker.sock"
}

variable "nagios_admin_password" {
  description = "Password for the Nagios web login (user: nagiosadmin)"
  type        = string
  default     = "nagios123"
}

variable "nagios_platform" {
  description = "Platform to pull the Nagios image for (the image is amd64; Apple Silicon runs it through emulation)"
  type        = string
  default     = "linux/amd64"
}
