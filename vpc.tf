# Network: the VPC, plus public and private subnets in 2 Availability Zones (eu-west-3a and eu-west-3b)
resource "aws_vpc" "bankapp" {

  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true # reception desk ON: servers can find names
  enable_dns_hostnames = true # name plates ON: servers get a name

  tags = {
    Name = "bankapp-vpc"
  }

}

resource "aws_subnet" "public_a" {

  vpc_id            = aws_vpc.bankapp.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "eu-west-3a"

  tags = {
    Name = "bankapp-public-subnet-a"
  }
}


resource "aws_subnet" "public_b" {

  vpc_id            = aws_vpc.bankapp.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "eu-west-3b"

  tags = {
    Name = "bankapp-public-subnet-b"
  }
}


resource "aws_subnet" "private_a" {

  vpc_id            = aws_vpc.bankapp.id
  cidr_block        = "10.0.3.0/24"
  availability_zone = "eu-west-3a"

  tags = {
    Name = "bankapp-private-subnet-a"
  }
}


resource "aws_subnet" "private_b" {

  vpc_id            = aws_vpc.bankapp.id
  cidr_block        = "10.0.4.0/24"
  availability_zone = "eu-west-3b"

  tags = {
    Name = "bankapp-private-subnet-b"
  }
}

resource "aws_internet_gateway" "bankapp" {

  vpc_id = aws_vpc.bankapp.id

  tags = {
    Name = "bankapp-internet-gateway"
  }

}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.bankapp.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.bankapp.id
  }

  tags = {
    Name = "bankapp-public-route-table"
  }
}

resource "aws_route_table_association" "public_a" {

  subnet_id      = aws_subnet.public_a.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public_b" {

  subnet_id      = aws_subnet.public_b.id
  route_table_id = aws_route_table.public.id
}

resource "aws_eip" "bankapp" {

  domain = "vpc"
  tags = {
    Name = "bankapp-eip"
  }
}

resource "aws_nat_gateway" "bankapp" {

  allocation_id = aws_eip.bankapp.id
  subnet_id     = aws_subnet.public_a.id

  tags = {
    Name = "bankapp-nat-gateway"
  }

  depends_on = [aws_internet_gateway.bankapp] # ← here: build the gate first
}

resource "aws_route_table" "private" {

  vpc_id = aws_vpc.bankapp.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.bankapp.id
  }

  tags = {
    Name = "bankapp-private-route-table"
  }

}

resource "aws_route_table_association" "private_a" {

  subnet_id      = aws_subnet.private_a.id
  route_table_id = aws_route_table.private.id

}

resource "aws_route_table_association" "private_b" {

  subnet_id      = aws_subnet.private_b.id
  route_table_id = aws_route_table.private.id

}