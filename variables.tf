variable "key_pair_name" {
  type        = string
  description = "The name of the EC2 Key Pair for SSH access."
  default     = "my-ai-ssh-key"
}

variable "instance_type" {
  type        = string
  description = "The type of EC2 instance to launch."
  default     = "t2.large"
}

variable "allowed_ips" {
  type        = list(string)
  description = "A list of IP addresses that are allowed to access the instance."
  default     = ["73.134.57.152/32"]
}

# Define the services and their ports. You can easily add or remove services from this list.
variable "services" {
  type = list(object({
    name      = string
    port      = number
    protocol  = string
  }))
  default = [
    {
      name      = "ssh"
      port      = 22
      protocol  = "tcp"
    },
    {
      name      = "jenkins"
      port      = 8080
      protocol  = "tcp"
    },
    {
      name      = "sonarqube"
      port      = 9000
      protocol  = "tcp"
    }
  ]
}