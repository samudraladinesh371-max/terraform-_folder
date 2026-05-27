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
    cidr_blocks = ["0.0.0.0/0"]   # restrict this in production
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
  key_name               = aws_key_pair.pem_file.key_name          # attach key pair
  vpc_security_group_ids = [aws_security_group.my_sg.id]        # attach security group

  tags = {
    Name = "my-instance"
  }
}