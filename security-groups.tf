resource "aws_security_group" "alb" {

  name        = "bankapp-alb-sg"
  description = "Allow HTTP and HTTPS traffic to ALB"
  vpc_id      = aws_vpc.bankapp.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 443
    to_port     = 443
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
    Name = "bankapp-alb-sg"
  }
}

resource "aws_security_group" "bastion-host" {

  name        = "bankapp-bastion-host-sg"
  description = "Allow SSH traffic to Bastion Host"
  vpc_id      = aws_vpc.bankapp.id

  ingress {
    from_port   = 22
    to_port     = 22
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
    Name = "bankapp-bastion-host-sg"
  }
}

resource "aws_security_group" "docker-host" {

  name        = "bankapp-docker-host-sg"
  description = "Allow traffic to Docker Host"
  vpc_id      = aws_vpc.bankapp.id

  ingress {
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]

  }

  ingress {
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion-host.id]

  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "bankapp-docker-host-sg"
  }
}

resource "aws_security_group" "database" {

  name        = "bankapp-database-sg"
  description = "Allow traffic to Database"
  vpc_id      = aws_vpc.bankapp.id

  ingress {
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.docker-host.id]

  }

  tags = {
    Name = "bankapp-database-sg"
  }
}