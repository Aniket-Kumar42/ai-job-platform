terraform {
  required_version = ">= 1.5.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {
  host = var.docker_host
}

# ---------- Locals: workspace-aware names and ports ----------
locals {
  prefix = "aijp-${terraform.workspace}"
  root   = abspath("${path.module}/..")

  port_map = {
    default = { lb = 8080, nagios = 8081 }
    dev     = { lb = 8080, nagios = 8081 }
    prod    = { lb = 9080, nagios = 9081 }
  }
  ports = lookup(local.port_map, terraform.workspace, local.port_map["default"])
}

# ---------- Network and volume ----------
resource "docker_network" "main" {
  name = "${local.prefix}-net"
}

resource "docker_volume" "mongo_data" {
  name = "${local.prefix}-mongo-data"
}

# ---------- Images ----------
resource "docker_image" "backend" {
  name         = "aijp-backend:latest"
  keep_locally = true

  build {
    context = "${local.root}/app/backend"
  }

  triggers = {
    server_js    = filesha1("${local.root}/app/backend/server.js")
    package_json = filesha1("${local.root}/app/backend/package.json")
  }
}

resource "docker_image" "puppet_node" {
  name         = "aijp-puppet-node:latest"
  keep_locally = true

  build {
    context = "${local.root}/docker/puppet-node"
  }

  triggers = {
    dockerfile = filesha1("${local.root}/docker/puppet-node/Dockerfile")
    entrypoint = filesha1("${local.root}/docker/puppet-node/entrypoint.sh")
  }
}

resource "docker_image" "mongo" {
  name         = "mongo:7"
  keep_locally = true
}

resource "docker_image" "nagios" {
  name         = "jasonrivers/nagios:latest"
  keep_locally = true
  platform     = var.nagios_platform
}

# ---------- Database ----------
resource "docker_container" "mongo" {
  name    = "${local.prefix}-mongo"
  image   = docker_image.mongo.image_id
  restart = "unless-stopped"

  networks_advanced {
    name    = docker_network.main.name
    aliases = ["mongo"]
  }

  volumes {
    volume_name    = docker_volume.mongo_data.name
    container_path = "/data/db"
  }
}

# ---------- Backend API containers (two instances) ----------
resource "docker_container" "backend" {
  for_each = toset(["backend1", "backend2"])

  name     = "${local.prefix}-${each.key}"
  hostname = each.key
  image    = docker_image.backend.image_id
  restart  = "unless-stopped"

  env = [
    "PORT=5000",
    "MONGO_URL=mongodb://mongo:27017/aijp",
  ]

  networks_advanced {
    name    = docker_network.main.name
    aliases = [each.key]
  }

  depends_on = [docker_container.mongo]
}

# ---------- Puppet-managed nodes (module reused three times) ----------
module "web1" {
  source       = "./modules/puppet_node"
  name         = "${local.prefix}-web1"
  alias        = "web1"
  role         = "web"
  image        = docker_image.puppet_node.image_id
  network      = docker_network.main.name
  puppet_dir   = "${local.root}/puppet"
  frontend_dir = "${local.root}/app/frontend"
  env          = ["FACTER_backend_host=backend1"]

  depends_on = [docker_container.backend]
}

module "web2" {
  source       = "./modules/puppet_node"
  name         = "${local.prefix}-web2"
  alias        = "web2"
  role         = "web"
  image        = docker_image.puppet_node.image_id
  network      = docker_network.main.name
  puppet_dir   = "${local.root}/puppet"
  frontend_dir = "${local.root}/app/frontend"
  env          = ["FACTER_backend_host=backend2"]

  depends_on = [docker_container.backend]
}

module "lb" {
  source       = "./modules/puppet_node"
  name         = "${local.prefix}-lb"
  alias        = "lb"
  role         = "lb"
  image        = docker_image.puppet_node.image_id
  network      = docker_network.main.name
  puppet_dir   = "${local.root}/puppet"
  frontend_dir = "${local.root}/app/frontend"
  env          = ["FACTER_upstreams=web1,web2"]
  publish_port = local.ports.lb

  depends_on = [module.web1, module.web2]
}

# ---------- Monitoring ----------
resource "docker_container" "nagios" {
  name    = "${local.prefix}-nagios"
  image   = docker_image.nagios.image_id
  restart = "unless-stopped"

  env = [
    "NAGIOSADMIN_USER=nagiosadmin",
    "NAGIOSADMIN_PASS=${var.nagios_admin_password}",
  ]

  networks_advanced {
    name    = docker_network.main.name
    aliases = ["nagios"]
  }

  ports {
    internal = 80
    external = local.ports.nagios
  }

  volumes {
    host_path      = "${local.root}/nagios/conf.d"
    container_path = "/opt/nagios/etc/conf.d"
  }

  depends_on = [module.lb, docker_container.backend]
}
