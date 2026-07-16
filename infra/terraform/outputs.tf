output "app_url" {
  description = "Public HTTP URL for the deployed app."
  value       = "http://${aws_lb.app.dns_name}"
}

output "github_actions_variables" {
  description = "Repository variables used by .github/workflows/deploy.yml."
  value = {
    AWS_REGION                        = var.aws_region
    AWS_ROLE_ARN                      = aws_iam_role.github_deploy.arn
    ECR_REPOSITORY                    = aws_ecr_repository.app.name
    ECS_CLUSTER                       = aws_ecs_cluster.app.name
    ECS_SERVICE                       = aws_ecs_service.web.name
    ECS_TASK_FAMILY                   = aws_ecs_task_definition.placeholder.family
    ECS_TASK_CPU                      = tostring(var.container_cpu)
    ECS_TASK_MEMORY                   = tostring(var.container_memory)
    ECS_TASK_EXECUTION_ROLE_ARN       = aws_iam_role.task_execution.arn
    ECS_TASK_ROLE_ARN                 = aws_iam_role.task.arn
    ECS_SUBNET_IDS                    = join(",", aws_subnet.public[*].id)
    ECS_SECURITY_GROUP_ID             = aws_security_group.ecs.id
    ECS_LOG_GROUP                     = aws_cloudwatch_log_group.app.name
    DB_HOST                           = aws_db_instance.app.address
    DB_USERNAME                       = aws_db_instance.app.username
    DB_PASSWORD_SECRET_VALUE_FROM     = "${aws_db_instance.app.master_user_secret[0].secret_arn}:password::"
    SECRET_KEY_BASE_SECRET_VALUE_FROM = aws_secretsmanager_secret.secret_key_base.arn
    OPENAI_API_KEY_SECRET_VALUE_FROM  = aws_secretsmanager_secret.openai_api_key.arn
  }
}
