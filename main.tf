
resource "aws_vpc" "UAT_vpc" {
  cidr_block = var.UAT_vpc

  tags = {
    Name = "UAT_VPC"
  }
}

module "UAT_subnet" {
  source                 = "/Users/eswarkumar/Terraform_Nov26/modules/subnets"
  cidr_subnet            = var.cidr_subnet
  avail_zone             = var.avail_zone
  env-prefix             = var.env-prefix
  UAT_vpc                = aws_vpc.UAT_vpc.id
  default_route_table_id = aws_vpc.UAT_vpc.default_route_table_id

}

module "UAT_Instance" {
  source = "/Users/eswarkumar/Terraform_Nov26/modules/ec2"

  UAT_vpc       = aws_vpc.UAT_vpc.id
  my_ip         = var.my_ip
  key_name      = var.key_name
  key_location  = var.key_location
  env-prefix    = var.env-prefix
  owner_name    = var.owner_name
  image_name    = var.image_name
  arch_type     = var.arch_type
  instance_type = var.instance_type
  cidr_subnet   = module.UAT_subnet.subnet.id
  avail_zone    = var.avail_zone
}

