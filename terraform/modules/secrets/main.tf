###############################################################################
# Module: Secrets Manager
# Stores: DB credentials · Clerk secret key · JWT secret
# ECS task role reads these at container startup — nothing is hardcoded.
###############################################################################

# ── Database credentials ──────────────────────────────────────────────────────
resource "aws_secretsmanager_secret" "db" {
  name                    = "${var.project}/${var.environment}/db"
  description             = "PostgreSQL credentials for SmartPresence RDS"
  recovery_window_in_days = 7

  tags = { Name = "${var.project}-${var.environment}-db-secret" }
}

resource "aws_secretsmanager_secret_version" "db" {
  secret_id = aws_secretsmanager_secret.db.id
  secret_string = jsonencode({
    username = "spuser"
    password = var.db_password
  })
}

# ── Application secrets (Clerk + JWT) ─────────────────────────────────────────
resource "aws_secretsmanager_secret" "app" {
  name                    = "${var.project}/${var.environment}/app"
  description             = "Application secrets: Clerk key and JWT signing secret"
  recovery_window_in_days = 7

  tags = { Name = "${var.project}-${var.environment}-app-secret" }
}

resource "aws_secretsmanager_secret_version" "app" {
  secret_id = aws_secretsmanager_secret.app.id
  secret_string = jsonencode({
    CLERK_SECRET_KEY = var.clerk_secret_key
    JWT_SECRET       = var.jwt_secret
  })
}
