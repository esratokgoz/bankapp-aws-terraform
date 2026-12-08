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