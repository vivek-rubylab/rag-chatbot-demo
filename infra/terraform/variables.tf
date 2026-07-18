variable "project_name" {
  description = "Name prefix for AWS resources."
  type        = string
  default     = "rag-chatbot-demo"
}

variable "aws_region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "eu-west-2"
}

variable "github_repository" {
  description = "GitHub repository allowed to deploy, in owner/repo form."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$", var.github_repository))
    error_message = "github_repository must be in owner/repo form, for example vivek-rubylab/rag-chatbot-demo. Do not use a full https://github.com/... URL."
  }
}

variable "github_branch" {
  description = "Git branch allowed to deploy."
  type        = string
  default     = "main"
}

variable "github_environment" {
  description = "GitHub environment allowed to deploy. Set to null to use branch-based OIDC subject claims instead."
  type        = string
  default     = "production"
}

variable "github_oidc_thumbprint" {
  description = "SHA-1 thumbprint for the GitHub Actions OIDC provider certificate chain."
  type        = string
  default     = "6938fd4d98bab03faadb97b34396831e3780aea1"
}

variable "container_cpu" {
  description = "Fargate task CPU units."
  type        = number
  default     = 256
}

variable "container_memory" {
  description = "Fargate task memory in MiB."
  type        = number
  default     = 512
}

variable "desired_count" {
  description = "Number of running web tasks."
  type        = number
  default     = 1
}

variable "db_name" {
  description = "Production database name. This app's database.yml expects tutor_chat_production unless changed."
  type        = string
  default     = "tutor_chat_production"
}

variable "db_instance_class" {
  description = "RDS instance class. db.t4g.micro is the small trial-friendly default."
  type        = string
  default     = "db.t4g.micro"
}

variable "db_engine_version" {
  description = "PostgreSQL major version for RDS."
  type        = string
  default     = "16"
}

variable "allowed_http_cidr_blocks" {
  description = "CIDR ranges allowed to reach the public load balancer."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "custom_domain_name" {
  description = "Optional custom subdomain for the app, for example chat.therubyshop.co.uk."
  type        = string
  default     = null
}

variable "enable_https" {
  description = "Enable the ALB HTTPS listener after the ACM certificate has been DNS-validated."
  type        = bool
  default     = false
}

variable "image_retention_count" {
  description = "Number of ECR images to keep."
  type        = number
  default     = 20
}
