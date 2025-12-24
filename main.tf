terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0.1"
    }
  }
}

provider "docker" {
  host    = "npipe:////.//pipe//docker_engine"
}

# Docker network
resource "docker_network" "wp_network" {
  name = "wordpress_network"
}

# MySQL docker image
resource "docker_image" "mysql" {
  name = "mysql:8.0"
}

# MySQL docker container
resource "docker_container" "mysql" {
  name  = "mysql-db"
  image = docker_image.mysql.image_id

  networks_advanced {
    name = docker_network.wp_network.name
  }

  env = [
    "MYSQL_USER=${var.mysql_user}",
    "MYSQL_ROOT_PASSWORD=${var.mysql_root_password}",
    "MYSQL_DATABASE=${var.mysql_database}",
    "MYSQL_PASSWORD=${var.mysql_password}"
  ]

  ports {
    internal = 3306
    external = 3307
  }
}

# WordPress docker image
resource "docker_image" "wordpress" {
  name = "wordpress:latest"
}

# WordPress docker container
resource "docker_container" "wordpress" {
  name  = "wordpress"
  image = docker_image.wordpress.image_id

  networks_advanced {
    name = docker_network.wp_network.name
  }

  env = [
    "WORDPRESS_DB_HOST=mysql-db:3306",
    "WORDPRESS_DB_NAME=${var.mysql_database}",
    "WORDPRESS_DB_USER=${var.mysql_user}",
    "WORDPRESS_DB_PASSWORD=${var.mysql_password}"
  ]

  ports {
    internal = 80
    external = 8080
  }

  depends_on = [docker_container.mysql]
}
