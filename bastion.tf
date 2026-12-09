resource "aws_instance" "bastion" {
  ami                         = data.aws_ami.rhel9.id
  instance_type               = "t3.micro"
  key_name                    = aws_key_pair.bankapp.key_name
  subnet_id                   = aws_subnet.public_a.id
  vpc_security_group_ids      = [aws_security_group.bastion-host.id]
  associate_public_ip_address = true

  tags = {
    Name = "bankapp-bastion-host"
  }

}