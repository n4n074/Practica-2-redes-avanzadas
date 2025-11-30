terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

resource "docker_volume" "postgres_data" {
  name = "${var.environment}-postgres-data"
}

resource "docker_image" "postgres" {
    name = "postgres:15-alpine"
    keep_locally = true
  
}

resource "docker_container" "postgres" {
    image = docker_image.postgres.image_id
    name = "${var.environment}-postgres"

    env = [ 
        "POSTGRES_DB=${var.db_name}",
        "POSTGRES_USER=${var.db_user}",
        "POSTGRES_PASSWORD=${var.db_password}",
        
    ]

    

   

    volumes {
    volume_name = docker_volume.postgres_data.name
    container_path = "/var/lib/postgresql/data"
  }
    networks_advanced {
        name = var.network_name
    }
}