output "instance_ip" {
  description = "Elastic IP of the EC2 instance (stable across reboots)"
  value       = aws_eip.app.public_ip
}

output "instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.app.id
}
