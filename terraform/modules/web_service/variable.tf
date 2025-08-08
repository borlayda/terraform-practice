variable "service_name" {
  description = "Name of the service"
  type        = string
}

variable "backend_dir" {
  description = "The path to the backend service code"
  type        = string
}

variable "frontend_dir" {
  description = "The path to the frontend service code"
  type        = string
}

variable "backend_image" {
  description = "Used image for backend service"
  type        = string
  default     = "python:3.10"
}

variable "frontend_image" {
  description = "Used image for frontend service"
  type        = string
  default     = "python:3.10"
}

variable "database_image" {
  description = "Used image for database service"
  type        = string
  default     = "mysql:latest"
}