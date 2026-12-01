resource "aws_vpc" "custom_vpc" {
  cidr_block = var.vpc_cidr

  tags = {
    Name = "${var.prefix}-vpc"
  }
}

resource "aws_subnet" "custom_subnet" {
  vpc_id = aws_vpc.custom_vpc.id

  cidr_block        = var.sibnet_cidr
  availability_zone = var.avail_zone

  tags = {
    Name = "${var.prefix}-subnet"
  }
}

resource "aws_internet_gateway" "custom_igw" {
  vpc_id = aws_vpc.custom_vpc.id

  tags = {
    Name = "${var.prefix}-igw"
  }
}

resource "aws_default_route_table" "custom_default_rtb" {
  default_route_table_id = aws_vpc.custom_vpc.default_route_table_id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.custom_igw.id
  }

  tags = {
    Name = "${var.prefix}-default_rtb"
  }
}

resource "aws_security_group" "custom_sg" {
  name   = "custom_sg"
  vpc_id = aws_vpc.custom_vpc.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "TCP"
    cidr_blocks = var.my_ip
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
    protocol    = -1
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.prefix}-default_sg"
  }
}

resource "aws_key_pair" "ssh_key" {
  key_name   = "ssh_key"
  public_key = file(var.public_key)
}

data "aws_ami" "custom_ami" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = var.ami_image_id
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

resource "aws_instance" "custom_instance" {
  ami           = data.aws_ami.custom_ami.id
  instance_type = var.instance_type

  subnet_id                   = aws_subnet.custom_subnet.id
  vpc_security_group_ids      = [aws_security_group.custom_sg.id]
  associate_public_ip_address = true
  key_name                    = aws_key_pair.ssh_key.key_name

  tags = {
    Name = "${var.prefix}-custom_instance"
  }
}




