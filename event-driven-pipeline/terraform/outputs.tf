output "raw_events_bucket" {
  value = aws_s3_bucket.raw_events.bucket
}

output "reports_bucket" {
  value = aws_s3_bucket.reports.bucket
}

output "ingest_lambda_name" {
  value = aws_lambda_function.ingest.function_name
}

output "daily_report_lambda_name" {
  value = aws_lambda_function.daily_report.function_name
}
