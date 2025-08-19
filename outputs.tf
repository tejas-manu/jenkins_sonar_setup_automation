output "instance_public_ip" {
  description = "The public IP address to access Jenkins (port 8080) and SonarQube (port 9000)."
  value       = module.ec2_instance.public_ip
}
