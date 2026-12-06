terraform {
  required_version = ">= 1.6.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.6"
    }
  }
}

provider "docker" {}

resource "docker_network" "validation" {
  name = "iac-validation-net"
}

resource "docker_image" "nginx" {
  name         = "iac-validation-web:local"
  keep_locally = false

}

resource "docker_image" "alpine" {
  name         = "alpine:3.20"
  keep_locally = false
}

resource "docker_container" "web" {
  name  = "web"
  image = docker_image.nginx.image_id

  networks_advanced {
    name = docker_network.validation.name
  }

  mounts {
    type      = "bind"
    source    = abspath("${path.module}/site")
    target    = "/usr/share/nginx/html"
    read_only = true
  }
}

resource "docker_container" "test_client" {
  name    = "test-client"
  image   = docker_image.alpine.image_id
  command = ["sh", "-c", "while true; do sleep 3600; done"]

  networks_advanced {
    name = docker_network.validation.name
  }
}

output "network_name" {
  value = docker_network.validation.name
}

output "test_command" {
  value = "docker exec test-client wget -qO- http://web/"
}
