output "service_url" {
  value = "http://localhost:${random_integer.frontend_port_number.result}"
}