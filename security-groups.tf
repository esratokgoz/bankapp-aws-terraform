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
    security_groups = [aws_security_group.bastion-host.id, aws_security_group.ansible.id]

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

resource "aws_security_group" "ansible" {

  name        = "bankapp-ansible-sg"
  description = "Allow traffic to Ansible"
  vpc_id      = aws_vpc.bankapp.id

  ingress {
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion-host.id, aws_security_group.jenkins.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "bankapp-ansible-sg"
  }

}

resource "aws_security_group" "jenkins" {


  name        = "bankapp-jenkins-sg"
  description = "Allow traffic to Jenkins"
  vpc_id      = aws_vpc.bankapp.id

  ingress {
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion-host.id]
  }
  ingress {
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]

  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]

  }

  tags = {
    Name = "bankapp-jenkins-sg"
  }

}

resource "aws_security_group" "sonarqube" {

  name        = "bankapp-sonarqube-sg"
  description = "Allow traffic to SonarQube"
  vpc_id      = aws_vpc.bankapp.id

  ingress {
    from_port       = 9000
    to_port         = 9000
    protocol        = "tcp"
    security_groups = [aws_security_group.jenkins.id, aws_security_group.alb.id]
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
}

resource "aws_security_group" "nexus" {

  name        = "bankapp-nexus-sg"
  description = "Allow traffic to Nexus"
  vpc_id      = aws_vpc.bankapp.id

  ingress {
    from_port       = 8081
    to_port         = 8081
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id, aws_security_group.jenkins.id]
  }

  ingress {
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion-host.id]

  }

  ingress {
    from_port       = 8085
    to_port         = 8085
    protocol        = "tcp"
    security_groups = [aws_security_group.jenkins.id, aws_security_group.docker-host.id]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}