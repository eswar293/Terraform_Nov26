output "custom_vpc" {
  value = aws_vpc.custom_vpc.id
}

output "custom_subnet" {
  value = aws_subnet.custom_subnet.id
}


output "custom_default_rtb" {
  value = aws_default_route_table.custom_default_rtb.id
}

output "custom_sg" {
  value = aws_security_group.custom_sg.id
}

output "associate_public_ip" {
    value = aws_instance.custom_instance.public_ip
}

