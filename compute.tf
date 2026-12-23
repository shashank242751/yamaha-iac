# ==============================================================================
# Compute Layer: ECR, Application Load Balancer (ALB), ECS Fargate
# ==============================================================================
# Planned resources:
# - aws_ecr_repository.backend
# - aws_ecs_cluster.main & aws_ecs_service.backend (launch_type = "FARGATE")
# - aws_ecs_task_definition.backend (injects DB, Redis, KMS, SQS, YMID, Cognito env vars & Secrets)
# - aws_lb.main & target groups routing /api/* to NestJS ECS Fargate tasks
