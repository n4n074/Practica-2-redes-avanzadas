terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

resource "docker_image" "web_app" {
  name = "flask-app:latest"
  build {
    context = "${path.module}/../../app"
    dockerfile = "Dockerfile"
  }
  keep_locally = true
}

resource "docker_container" "web_app" {
    count = var.app_instances
    image = docker_image.web_app.image_id
    name = "${var.environment}-web-app-${count.index + 1}"

    env = [
        "DB_HOST=${var.db_host}",
        "DB_PORT=${var.db_port}",
        "DB_NAME=${var.db_name}",
        "DB_USER=${var.db_user}",
        "DB_PASSWORD=${var.db_password}",
        "REDIS_HOST=${var.redis_host}",
        "REDIS_PORT=${var.redis_port}",
        "MINIO_ENDPOINT=${var.minio_endpoint}",
        "MINIO_USER=${var.minio_user}",
        "MINIO_PASSWORD=${var.minio_password}",
        "MINIO_PUBLIC_PORT=${var.minio_public_port}",
        "ENVIRONMENT=${var.environment}",
        "LB_HOST=${var.lb_host}",
        "LB_PORT=${var.lb_port}"
    ]

    ports {
      internal = 80
      external = var.app_port + count.index
    }

    volumes {
      host_path = "/tmp/app-${var.environment}-${count.index + 1}/logs"
      container_path =  "/app/logs"
    }
    networks_advanced {
      name = var.network_name
    }
  
}