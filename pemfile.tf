resource "tls_private_key" "pem_file" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "pem_file" {
  key_name   = "pem_file"
  public_key = tls_private_key.pem_file.public_key_openssh
}

resource "local_file" "pem_file" {
  content         = tls_private_key.pem_file.private_key_pem
  filename        = "${path.module}/pem_file.pem"
  file_permission = "0400"
}