resource "aws_vpc" "custom_vpc" {
  cidr_block = var.custom_vpc_cidr_block

  tags = {
    Name = "${var.env_prefix}-vpc"
  }
}

resource "aws_subnet" "custom_subnet" {
  vpc_id = aws_vpc.custom_vpc.id

  cidr_block        = var.subnet_cidr_block
  availability_zone = var.avail_zone

  tags = {
    Name = "${var.env_prefix}-subnet"
  }
}

resource "aws_internet_gateway" "custom_igw" {
  vpc_id = aws_vpc.custom_vpc.id

  tags = {
    Name = "${var.env_prefix}-igw"
  }
}

resource "aws_default_route_table" "custom_default_rtb" {
  default_route_table_id = "aws_vpc.custom_vpc.id.default_route_table.id"

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.custom_igw.id
  }

  tags = {
    Name = "${var.env_prefix}-default_rtb"
  }
}

resource "aws_route_table_association" "custom_rtba" {
  subnet_id      = aws_subnet.custom_subnet.id
  route_table_id = "aws_vpc.custom_vpc.id.default_route_table.id"
}

resource "aws_default_security_group" "custom_sg" {
  vpc_id = aws_vpc.custom_vpc.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "TCP"
    cidr_blocks = [var.my_ip]
  }

  ingress {
    from_port   = 8080
    to_port     = 8080
    protocol    = "TCP"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.env_prefix}-sg"
  }
}

data "aws_ami" "custom_app_image" {
  most_recent = true
  owners      = var.image_owners

  filter {
    name   = "name"
    values = [var.image_name]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

resource "aws_key_pair" "ssh_key" {
  key_name   = "ssh_key"
  public_key = file(var.key_location)

  tags = {
    Name = "${var.env_prefix}-key"
  }
}

resource "aws_instance" "custom_server" {
  ami           = data.aws_ami.custom_app_image.id
  instance_type = "var.instance_type"

  subnet_id              = aws_subnet.custom_subnet.id
  vpc_security_group_ids = [aws_default_security_group.custom_sg.id]
  availability_zone      = var.avail_zone
  key_name               = aws_key_pair.ssh_key.key_name

  tags = {
    Name = "${var.env_prefix}-server"
  }
}