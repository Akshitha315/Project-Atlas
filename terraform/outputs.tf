output "instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.atlas_server.id
}

output "public_ip" {
  description = "Public IP address of the EC2 instance"
  value       = aws_instance.atlas_server.public_ip
}

output "application_url" {
  description = "Project Atlas application URL"
  value       = "http://${aws_instance.atlas_server.public_ip}:5001"
}

output "ssh_command" {
  description = "Command used to connect to the EC2 instance"
  value       = "ssh -i project-atlas-key.pem ec2-user@${aws_instance.atlas_server.public_ip}"
}