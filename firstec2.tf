# Variables
variable "key_name" {
  default = "my-key"
}

variable "pem_file_path" {
  default = "~/.ssh/my-key.pem"
}

# Security Group
resource "aws_security_group" "my_sg" {
  name        = "my-security-group"
  description = "Allow SSH and HTTP"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # restrict this in production
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "my-security-group"
  }
}



# EC2 Instance — attach both
resource "aws_instance" "my_ec2" {
  ami                    = "ami-091138d0f0d41ff90"
  instance_type          = "t3.micro"
  key_name               = aws_key_pair.pem_file.key_name # attach key pair
  vpc_security_group_ids = [aws_security_group.my_sg.id]  # attach security group

  tags = {
    Name = "my-instance"
  }
}






# ---------------- VPC ----------------

resource "aws_vpc" "rds_vpc" {
  cidr_block           = "10.0.0.0/22"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "my-rds-vpc"
  }
}

# ---------------- Internet Gateway ----------------

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.rds_vpc.id

  tags = {
    Name = "my-rds-igw"
  }
}

# ---------------- Route Table ----------------

resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.rds_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "public-route-table"
  }
}

# ---------------- Subnet 1 ----------------

resource "aws_subnet" "subnet_1" {
  vpc_id                  = aws_vpc.rds_vpc.id
  availability_zone       = "us-east-1a"
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true

  tags = {
    Name = "subnet-1"
  }
}

# ---------------- Subnet 2 ----------------

resource "aws_subnet" "subnet_2" {
  vpc_id                  = aws_vpc.rds_vpc.id
  availability_zone       = "us-east-1b"
  cidr_block              = "10.0.2.0/24"
  map_public_ip_on_launch = true

  tags = {
    Name = "subnet-2"
  }
}

# ---------------- Route Table Association ----------------

resource "aws_route_table_association" "subnet1_assoc" {
  subnet_id      = aws_subnet.subnet_1.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table_association" "subnet2_assoc" {
  subnet_id      = aws_subnet.subnet_2.id
  route_table_id = aws_route_table.public_rt.id
}

# ---------------- DB Subnet Group ----------------

resource "aws_db_subnet_group" "rds_subnet_group" {
  name = "rds-subnet-group"

  subnet_ids = [
    aws_subnet.subnet_1.id,
    aws_subnet.subnet_2.id
  ]

  tags = {
    Name = "rds-subnet-group"
  }
}

# ---------------- RDS Security Group ----------------

resource "aws_security_group" "rds_sg" {
  name        = "rds-sg"
  description = "Allow MySQL Access"
  vpc_id      = aws_vpc.rds_vpc.id

  ingress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "rds-security-group"
  }
}

# ---------------- RDS Instance ----------------

resource "aws_db_instance" "mysql" {
  identifier        = "my-rds-instance"
  engine            = "mysql"
  engine_version    = "8.0"
  instance_class    = "db.t3.micro"
  allocated_storage = 20
  storage_type      = "gp2"

  db_name  = "mydb"
  username = "dinesh"
  password = "Dinesh2003Pass"

  publicly_accessible = true
  skip_final_snapshot = true

  db_subnet_group_name   = aws_db_subnet_group.rds_subnet_group.name
  vpc_security_group_ids = [aws_security_group.rds_sg.id]

  tags = {
    Name = "my-rds-mysql"
  }
}

# ---------------- Output ----------------

output "rds_endpoint" {
  value = aws_db_instance.mysql.endpoint
}