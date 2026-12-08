resource "aws_vpc" "bankapp" {

  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true # reception desk ON: servers can find names
  enable_dns_hostnames = true # name plates ON: servers get a name

  tags = {
    Name = "bankapp-vpc"
  }

}