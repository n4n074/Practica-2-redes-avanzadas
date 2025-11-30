terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

resource "docker_volume" "redis_data" {
  name = "${var.environment}-redis-data"
}

resource "docker_image" "redis" {
  name = "redis:7-alpine"
  keep_locally = true
}

resource "docker_container" "redis" {
  image = docker_image.redis.image_id
  name = "${var.environment}-redis"

  
  
  volumes {
    volume_name = docker_volume.redis_data.name
    container_path = "/data"
  }
    networks_advanced {
        name = var.network_name
    }
}