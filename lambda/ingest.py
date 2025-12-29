import json
import boto3
from datetime import datetime

s3 = boto3.client("s3")
BUCKET = "event-raw-data-bucket-demo"

def lambda_handler(event, context):
    body = json.loads(event["body"])
    timestamp = datetime.utcnow().strftime("%Y-%m-%d-%H-%M-%S")
    key = f"events/{timestamp}.json"

    s3.put_object(
        Bucket=BUCKET,
        Key=key,
        Body=json.dumps(body)
    )

    return {
        "statusCode": 200,
        "body": "Event stored"
    }
