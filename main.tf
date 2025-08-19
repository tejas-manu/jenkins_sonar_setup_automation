terraform {
  backend "s3" {
    bucket         = "my-terraform-state-bucket-personal"
    key            = "jenkins_sonar_setup_automation/terraform.tfstate"
    region         = "us-east-1" 
    encrypt        = true
  }
}

provider "aws" {
  region = "us-east-1"
}

module "security_group" {
  source = "git::git@github.com:tejas-manu/terraform_modules.git//modules/securityGroup_module?ref=v1.0.0"

  security_group_name = "jenkins_sonar_security_group"

  # Generate ingress rules based on the services defined in variables.tf
  # Modify the variable "services" in variables.tf to add or remove services.
  ingress_rules = [for s in var.services : {
    description = "Inbound traffic for ${s.name}"
    from_port   = s.port
    to_port     = s.port
    protocol    = s.protocol
    cidr_blocks = var.allowed_ips
  }]
}


# --- uncomment the following to specify security group rules directly ---
# module "security_group" {
#   source = "./securityGroup_module"

#   security_group_name = "jenkins_sonar_security_group"

#   ingress_rules = [
#     {
#       description = "Inbound traffic for ssh"
#       from_port   = 22
#       to_port     = 22
#       protocol    = "tcp"
#       cidr_blocks = ["73.134.57.152/32"]
#     },
#     {
#       description = "Inbound traffic for jenkins"
#       from_port   = 8080
#       to_port     = 8080
#       protocol    = "tcp"
#       cidr_blocks = ["73.134.57.152/32"]
#     },
#     {
#       description = "Inbound traffic for sonarqube"
#       from_port   = 9000
#       to_port     = 9000
#       protocol    = "tcp"
#       cidr_blocks = ["73.134.57.152/32"]
#     }
#   ]
# }

module "ec2_instance" {
  source = "git::git@github.com:tejas-manu/terraform_modules.git//modules/ec2_module?ref=v1.0.0"

  ami_id             = "ami-020cba7c55df1f615"
  instance_type      = "t2.micro"
  key_name           = var.key_pair_name
  security_group_ids = [module.security_group.security_group_id]
  user_data          = file("${path.module}/user_data.sh")
}