#Preguntar si esto tiene sentido
terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

resource "docker_volume" "minio_data" {
  name = "${var.environment}-minio-data"
}

# Descargar imagen de MinIO
resource "docker_image" "minio" {
  name = "minio/minio:latest"
  keep_locally = true
}

# Crear contenedor de MinIO
resource "docker_container" "minio" {
  image = docker_image.minio.image_id
  name = "${var.environment}-minio"

  env = [
    "MINIO_ROOT_USER=${var.minio_user}",
    "MINIO_ROOT_PASSWORD=${var.minio_password}"
  ]

  ports {
    internal = 9000
    external = var.minio_port
  }

  # Puerto Console (web UI)
  ports {
    internal = 9001
    external = var.minio_console_port
  }
  

  volumes {
    volume_name = docker_volume.minio_data.name
    container_path = "/data"
  }

  networks_advanced {
    name = var.network_name
  }

  command = ["server", "/data", "--console-address", ":9001"]
}