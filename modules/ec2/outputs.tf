output "EC2_Instance" {
  value = aws_instance.UAT_instance.public_ip
}