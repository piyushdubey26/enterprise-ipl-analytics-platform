output "vpc_id" {
  value       = aws_vpc.ipl_vpc.id
  description = "Assigned ID of the VPC"
}

output "rds_endpoint" {
  value       = aws_db_instance.postgres.endpoint
  description = "Connection endpoint URL for Postgres RDS database"
}

output "redis_primary_endpoint" {
  value       = aws_elasticache_replication_group.redis.primary_endpoint_address
  description = "Connection address for primary Redis cache node"
}
