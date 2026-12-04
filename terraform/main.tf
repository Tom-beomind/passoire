provider "aws" {
  region = "eu-west-3"
}

# VULN: bucket public, sans chiffrement, sans versioning, sans logs
resource "aws_s3_bucket" "uploads" {
  bucket = "passoire-uploads"
}

resource "aws_s3_bucket_acl" "uploads" {
  bucket = aws_s3_bucket.uploads.id
  acl    = "public-read-write"
}

resource "aws_s3_bucket_public_access_block" "uploads" {
  bucket                  = aws_s3_bucket.uploads.id
  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

# VULN: SSH et Postgres ouverts au monde entier
resource "aws_security_group" "web" {
  name        = "passoire-sg"
  description = "passoire"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# VULN: RDS public, non chiffré, mot de passe en dur, pas de backup
resource "aws_db_instance" "db" {
  identifier              = "passoire-db"
  engine                  = "postgres"
  engine_version          = "9.6"
  instance_class          = "db.t3.micro"
  allocated_storage       = 20
  username                = "admin"
  password                = "P@ssw0rd!"
  publicly_accessible     = true
  storage_encrypted       = false
  backup_retention_period = 0
  skip_final_snapshot     = true
  vpc_security_group_ids  = [aws_security_group.web.id]
}

# VULN: instance EC2 avec IMDSv1 et disque non chiffré
resource "aws_instance" "web" {
  ami                         = "ami-0123456789abcdef0"
  instance_type               = "t3.micro"
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.web.id]

  root_block_device {
    encrypted = false
  }

  metadata_options {
    http_tokens = "optional"
  }
}
