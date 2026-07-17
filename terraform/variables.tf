variable "aws_region" {
  type        = string
  default     = "us-east-1"
  description = "Target AWS cloud hosting region"
}

variable "db_password" {
  type        = string
  sensitive   = true
  default     = "postgres_secure_pass"
  description = "Database master password credential"
}
