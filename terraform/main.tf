# =========================
# S3 BUCKETS
# =========================
resource "aws_s3_bucket" "raw_events" {
  bucket = "${var.project_name}-raw-events-${random_id.suffix.hex}"
}

resource "aws_s3_bucket" "reports" {
  bucket = "${var.project_name}-daily-reports-${random_id.suffix.hex}"
}

# =========================
# IAM ROLE FOR LAMBDA
# =========================
resource "aws_iam_role" "lambda_role" {
  name = "${var.project_name}-lambda-role-${random_id.suffix.hex}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "basic_logs" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy_attachment" "s3_access" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3FullAccess"
}

# =========================
# INGEST LAMBDA
# =========================
resource "aws_lambda_function" "ingest" {
  function_name = "event-ingest-lambda-${random_id.suffix.hex}"
  filename      = "../lambda/ingest.zip"
  handler       = "ingest.lambda_handler"
  runtime       = "python3.10"
  role          = aws_iam_role.lambda_role.arn
}

# =========================
# DAILY REPORT LAMBDA
# =========================
resource "aws_lambda_function" "daily_report" {
  function_name = "daily-report-lambda-${random_id.suffix.hex}"
  filename      = "../lambda/daily_report.zip"
  handler       = "daily_report.lambda_handler"
  runtime       = "python3.10"
  role          = aws_iam_role.lambda_role.arn
}

# =========================
# EVENTBRIDGE SCHEDULER
# =========================
resource "aws_cloudwatch_event_rule" "daily_rule" {
  name                = "daily-report-scheduler-${random_id.suffix.hex}"
  schedule_expression = "cron(0 0 * * ? *)"
}

resource "aws_cloudwatch_event_target" "daily_target" {
  rule      = aws_cloudwatch_event_rule.daily_rule.name
  target_id = "daily-report"
  arn       = aws_lambda_function.daily_report.arn
}

resource "aws_lambda_permission" "allow_eventbridge" {
  statement_id  = "AllowEventBridgeInvoke-${random_id.suffix.hex}"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.daily_report.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.daily_rule.arn
}
