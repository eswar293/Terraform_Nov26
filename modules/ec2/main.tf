resource "aws_default_security_group" "UAT_SDG" {
  vpc_id = var.UAT_vpc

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
    Name = "${var.env-prefix}-dsg"
  }
}

resource "aws_key_pair" "ssh_key" {
  key_name   = var.key_name
  public_key = file(var.key_location)

  tags = {
    Name = "${var.env-prefix}-key"
  }
}

data "aws_ami" "UAT_image" {
  most_recent = true
  owners      = [var.owner_name]

  filter {
    name   = "name"
    values = [var.image_name]
  }

  filter {
    name   = "architecture"
    values = [var.arch_type]
  }
}

resource "aws_instance" "UAT_instance" {
  ami           = data.aws_ami.UAT_image.id
  instance_type = var.instance_type

  subnet_id                   = var.cidr_subnet
  vpc_security_group_ids      = [aws_default_security_group.UAT_SDG.id]
  availability_zone           = var.avail_zone
  key_name                    = var.key_name
  associate_public_ip_address = true

}