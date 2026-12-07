
resource "aws_subnet" "UAT_subnet" {
  vpc_id = var.UAT_vpc

  cidr_block        = var.cidr_subnet
  availability_zone = var.avail_zone

  tags = {
    Name = "${var.env-prefix}-subnet"
  }
}

resource "aws_internet_gateway" "UAT_igw" {
  vpc_id = var.UAT_vpc

  tags = {
    Name = "${var.env-prefix}-igw"
  }
}

resource "aws_default_route_table" "UAT_drtb" {
  default_route_table_id = var.default_route_table_id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.UAT_igw.id
  }

  tags = {
    Name = "${var.env-prefix}-drtb"
  }
}

resource "aws_route_table_association" "UAT_rta" {
  subnet_id      = aws_subnet.UAT_subnet.id
  route_table_id = var.default_route_table_id
}

