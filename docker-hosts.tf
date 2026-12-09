resource "aws_instance" "docker-host-stage" {

  ami                         = data.aws_ami.rhel9.id
  instance_type               = "t3.small"
  key_name                    = aws_key_pair.bankapp.key_name
  subnet_id                   = aws_subnet.private_a.id
  vpc_security_group_ids      = [aws_security_group.docker-host.id]
  associate_public_ip_address = false

  tags = {
    Name = "bankapp-docker-host-stage"
  }

}

resource "aws_instance" "docker-host-prod" {

  ami                         = data.aws_ami.rhel9.id
  instance_type               = "t3.small"
  key_name                    = aws_key_pair.bankapp.key_name
  subnet_id                   = aws_subnet.private_b.id
  vpc_security_group_ids      = [aws_security_group.docker-host.id]
  associate_public_ip_address = false

  tags = {
    Name = "bankapp-docker-host-prod"
  }

}