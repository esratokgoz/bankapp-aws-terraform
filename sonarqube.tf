resource "aws_instance" "sonarqube" {
  ami                         = data.aws_ami.rhel9.id
  instance_type               = "t3.small"
  key_name                    = aws_key_pair.bankapp.key_name
  vpc_security_group_ids      = [aws_security_group.sonarqube.id]
  subnet_id                   = aws_subnet.private_a.id
  associate_public_ip_address = false

  tags = {
    Name = "bankapp-sonarqube-server"
  }

}