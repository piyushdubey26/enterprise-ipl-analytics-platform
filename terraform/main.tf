# ==========================================
# IPL Analytics Platform: Terraform IaC main
# ==========================================

provider "aws" {
  region = var.aws_region
}

# 1. VPC & Networking Scaffolding
resource "aws_vpc" "ipl_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = {
    Name = "ipl-vpc"
  }
}

resource "aws_subnet" "public_1" {
  vpc_id            = aws_vpc.ipl_vpc.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "${var.aws_region}a"
  tags = {
    Name = "ipl-pub-subnet-1"
  }
}

resource "aws_subnet" "public_2" {
  vpc_id            = aws_vpc.ipl_vpc.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "${var.aws_region}b"
  tags = {
    Name = "ipl-pub-subnet-2"
  }
}

resource "aws_subnet" "private_1" {
  vpc_id            = aws_vpc.ipl_vpc.id
  cidr_block        = "10.0.3.0/24"
  availability_zone = "${var.aws_region}a"
  tags = {
    Name = "ipl-priv-subnet-1"
  }
}

resource "aws_subnet" "private_2" {
  vpc_id            = aws_vpc.ipl_vpc.id
  cidr_block        = "10.0.4.0/24"
  availability_zone = "${var.aws_region}b"
  tags = {
    Name = "ipl-priv-subnet-2"
  }
}

# Subnets group for DB
resource "aws_db_subnet_group" "db_subnets" {
  name       = "ipl-db-subnet-group"
  subnet_ids = [aws_subnet.private_1.id, aws_subnet.private_2.id]
}

# Subnets group for Redis Cache
resource "aws_elasticache_subnet_group" "redis_subnets" {
  name       = "ipl-redis-subnet-group"
  subnet_ids = [aws_subnet.private_1.id, aws_subnet.private_2.id]
}

# 2. Security Groups
resource "aws_security_group" "db_sg" {
  name        = "ipl-db-security-group"
  description = "Access control for RDS PostgreSQL instance"
  vpc_id      = aws_vpc.ipl_vpc.id

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = [aws_vpc.ipl_vpc.cidr_block]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "redis_sg" {
  name        = "ipl-redis-security-group"
  description = "Access control for ElastiCache Redis"
  vpc_id      = aws_vpc.ipl_vpc.id

  ingress {
    from_port   = 6379
    to_port     = 6379
    protocol    = "tcp"
    cidr_blocks = [aws_vpc.ipl_vpc.cidr_block]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# 3. RDS Multi-AZ Postgres database
resource "aws_db_instance" "postgres" {
  identifier             = "ipl-analytics-postgres"
  engine                 = "postgres"
  engine_version         = "16.1"
  instance_class         = "db.t4g.micro"
  allocated_storage      = 20
  max_allocated_storage  = 100
  db_name                = "ipl_analytics"
  username               = "postgres"
  password               = var.db_password
  db_subnet_group_name   = aws_db_subnet_group.db_subnets.name
  vpc_security_group_ids = [aws_security_group.db_sg.id]
  multi_az               = true
  skip_final_snapshot    = true
}

# 4. AWS ElastiCache Redis replication group
resource "aws_elasticache_replication_group" "redis" {
  replication_group_id        = "ipl-redis-cache"
  description                 = "Production Redis caching group"
  node_type                   = "cache.t4g.micro"
  num_cache_clusters          = 2
  parameter_group_name        = "default.redis7"
  port                        = 6379
  subnet_group_name           = aws_elasticache_subnet_group.redis_subnets.name
  security_group_ids          = [aws_security_group.redis_sg.id]
  automatic_failover_enabled  = true
}

# 5. ECS Cluster Scaffolding
resource "aws_ecs_cluster" "ecs_cluster" {
  name = "ipl-analytics-cluster"
}
