
resource "tls_private_key" "bankapp" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "bankapp" {
  key_name   = "bankapp-key"
  public_key = tls_private_key.bankapp.public_key_openssh

  tags = {
    Name = "bankapp-key"
  }
}