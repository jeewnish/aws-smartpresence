output "db_endpoint"         { value = aws_db_instance.postgres.endpoint }
output "db_instance_id"      { value = aws_db_instance.postgres.identifier }
output "rds_security_group"  { value = aws_security_group.rds.id }
