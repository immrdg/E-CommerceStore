output "vpc_id" {
  value = aws_vpc.main.id
}
output "public_subnet_id" {
  value = aws_subnet.public.id
}
output "security_group_id" {
  value = aws_security_group.app.id
}
output "instance_id" {
  value = aws_instance.app.id
}
output "public_ip" {
  value = aws_instance.app.public_ip
}
output "public_dns" {
  value = aws_instance.app.public_dns
}
output "frontend_url" {
  value = "http://${aws_instance.app.public_ip}"
}
