import boto3
import json

s3 = boto3.client("s3")
RAW_BUCKET = "event-raw-data-bucket-demo"
REPORT_BUCKET = "event-daily-reports-bucket-demo"

def lambda_handler(event, context):
    objects = s3.list_objects_v2(Bucket=RAW_BUCKET).get("Contents", [])
    total_events = len(objects)
    total_amount = 0

    for obj in objects:
        data = s3.get_object(Bucket=RAW_BUCKET, Key=obj["Key"])
        event_data = json.loads(data["Body"].read())
        total_amount += event_data.get("amount", 0)

    report = {
        "total_events": total_events,
        "total_amount": total_amount
    }

    s3.put_object(
        Bucket=REPORT_BUCKET,
        Key="daily-summary.json",
        Body=json.dumps(report)
    )

    return "Report Generated"
