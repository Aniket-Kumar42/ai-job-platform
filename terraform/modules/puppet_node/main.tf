terraform {
  required_providers {
    docker = {
      source = "kreuzwerker/docker"
    }
  }
}

# A container that runs Puppet to configure itself (role comes from a Facter fact).
resource "docker_container" "node" {
  name     = var.name
  hostname = var.alias
  image    = var.image
  restart  = "unless-stopped"

  env = concat(var.env, ["FACTER_node_role=${var.role}"])

  networks_advanced {
    name    = var.network
    aliases = [var.alias]
  }

  volumes {
    host_path      = var.puppet_dir
    container_path = "/etc/puppet-code"
    read_only      = true
  }

  volumes {
    host_path      = var.frontend_dir
    container_path = "/srv/frontend"
    read_only      = true
  }

  dynamic "ports" {
    for_each = var.publish_port > 0 ? [var.publish_port] : []
    content {
      internal = 80
      external = ports.value
    }
  }
}
