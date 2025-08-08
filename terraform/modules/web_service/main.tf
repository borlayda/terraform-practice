# Provider definition
provider "docker" {
  host = "unix:///var/run/docker.sock"
}

locals {
  volumes = {
    "database" : "database_${var.service_name}",
    "backend" : "backend_${var.service_name}",
    "frontend" : "frontend_${var.service_name}"
  }
  networks = {
    "dmz" = {
      "name" : "internal_${var.service_name}",
      "internal" : true
    }
    "bridge" = {
      "name" : "external_${var.service_name}",
      "internal" : false
    }
  }
}

# Variables and data for the execution
resource "random_password" "db_password" {
  length           = 16
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

resource "random_integer" "backend_port_number" {
  min = 10080
  max = 18080
}

resource "random_integer" "frontend_port_number" {
  min = 8080
  max = 10000
}

# Docker image definitions
resource "docker_image" "database" {
  name = var.database_image
}

resource "docker_image" "backend_web_service" {
  name = var.backend_image
}

resource "docker_image" "frontend_web_service" {
  name = var.frontend_image
}

# Docker network definitions
resource "docker_network" "dmz" {
  name     = local.networks.dmz.name
  internal = local.networks.dmz.internal
}

resource "docker_network" "bridge" {
  name     = local.networks.bridge.name
  internal = local.networks.bridge.internal
}

# Docker volumes for the application
resource "docker_volume" "backend_volume" {
  name = local.volumes.backend
}

resource "docker_volume" "frontend_volume" {
  name = local.volumes.frontend
}

resource "docker_volume" "database_volume" {
  name = local.volumes.database
}

# Docker container definitions

# Startup container to have the source code separated in the containers (Not direct mount)
resource "docker_container" "startup_backend" {
  name    = "startup_backend_${var.service_name}"
  image   = docker_image.backend_web_service.image_id
  command = ["/bin/bash", "-c", "cp -R /source/* /mnt && mkdir -p /mnt/.python && python3 -m pip install -r /mnt/requirements.txt -t /mnt/.python"]
  volumes {
    container_path = "/mnt"
    volume_name    = local.volumes.backend
  }
  volumes {
    container_path = "/source"
    host_path      = var.backend_dir
  }
}

resource "docker_container" "startup_frontend" {
  name    = "startup_frontend_${var.service_name}"
  image   = docker_image.frontend_web_service.image_id
  command = ["/bin/bash", "-c", "cp -R /source/* /mnt && mkdir -p /mnt/.python && python3 -m pip install -r /mnt/requirements.txt -t /mnt/.python"]
  volumes {
    container_path = "/mnt"
    volume_name    = local.volumes.frontend
  }
  volumes {
    container_path = "/source"
    host_path      = var.frontend_dir
  }
}

# Docker containers for the application
resource "docker_container" "db" {
  name  = "db_${var.service_name}"
  image = docker_image.database.image_id

  env = ["MYSQL_ROOT_PASSWORD=${random_password.db_password.result}"]
  volumes {
    container_path = "/var/lib/mysql"
    volume_name    = local.volumes.database
  }

  networks_advanced {
    name = docker_network.dmz.name
  }
}

resource "docker_container" "service_backend" {
  name       = "backend_${var.service_name}"
  image      = docker_image.backend_web_service.image_id
  depends_on = [docker_container.db, docker_container.startup_backend]

  command = ["python3", "/mnt/main.py"]

  volumes {
    container_path = "/mnt"
    volume_name    = local.volumes.backend
  }

  env = [
    "MYSQL_ROOT_PASSWORD=${random_password.db_password.result}",
    "PYTHONPATH=/mnt/.python",
    "SERVICE_NAME=${var.service_name}"
  ]

  ports {
    internal = 5000
    external = random_integer.backend_port_number.result
  }

  networks_advanced {
    name = docker_network.dmz.name
  }
}

resource "docker_container" "service_frontend" {
  name       = "frontend_${var.service_name}"
  image      = docker_image.frontend_web_service.image_id
  depends_on = [docker_container.service_backend, docker_container.startup_frontend]

  command = ["python3", "/mnt/main.py"]

  env = [
    "PYTHONPATH=/mnt/.python",
    "SERVICE_NAME=${var.service_name}"
  ]

  volumes {
    container_path = "/mnt"
    volume_name    = local.volumes.frontend
  }

  networks_advanced {
    name = docker_network.dmz.name
  }
  networks_advanced {
    name = docker_network.bridge.name
  }

  ports {
    internal = 5000
    external = random_integer.frontend_port_number.result
  }
}