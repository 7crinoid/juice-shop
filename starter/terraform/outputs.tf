output "public_ip" {
  description = "Public IP of the Swarm manager"
  value       = aws_instance.manager.public_ip
}

output "app_url" {
  description = "URL of the application"
  value       = "http://${aws_instance.manager.public_ip}:3000"
}
