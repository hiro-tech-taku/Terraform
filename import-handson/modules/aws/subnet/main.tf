
resource "aws_subnet" "private_subnet_1a" {
  cidr_block                                     = "172.31.48.0/25"
  private_dns_hostname_type_on_launch            = "ip-name"
  tags = {
    Name = "RDS-Pvt-subnet-${var.env}"
  }
  vpc_id = "${var.vpc_id}"
}

resource "aws_subnet" "private_subnet_1c" {
  cidr_block                                     = "172.31.48.128/25"
  private_dns_hostname_type_on_launch            = "ip-name"
  tags = {
    Name = "RDS-Pvt-subnet-${var.env}"
  }
  vpc_id = "${var.vpc_id}"
}

resource "aws_subnet" "private_subnet_1d" {
  cidr_block                                     = "172.31.49.0/25"
  private_dns_hostname_type_on_launch            = "ip-name"
  tags = {
    Name = "RDS-Pvt-subnet-${var.env}"
  }
  vpc_id = "${var.vpc_id}"
}
