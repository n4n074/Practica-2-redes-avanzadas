output "minio_endpoint" {
  value = "${var.environment}-minio:9000"
}

output "minio_port" {
  description = "Puerto de MinIO"
  value = var.minio_port
}

output "minio_console_url" {
  description = "URL de la consola web de MinIO"
  value = "http://localhost:${var.minio_port + 1}"
}