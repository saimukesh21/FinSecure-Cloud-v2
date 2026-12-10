
import json
import logging
import os
from datetime import datetime, timezone

import boto3
from botocore.exceptions import ClientError

logger = logging.getLogger()
logger.setLevel(logging.INFO)

table = boto3.resource("dynamodb").Table(os.environ["TABLE_NAME"])


def log_event(level, message, correlation_id, **fields):
    record = {
        "message": message,
        "correlation_id": correlation_id,
        "timestamp": datetime.now(timezone.utc).isoformat(),
        **fields,
    }
    logger.log(level, json.dumps(record, default=str))


def process_record(record):
    body = json.loads(record["body"])

    required = [
        "event_id",
        "event_type",
        "transaction_id",
        "idempotency_key",
        "correlation_id",
        "amount",
        "currency",
    ]

    for field in required:
        if field not in body or body[field] in (None, ""):
            raise ValueError(f"Missing required field: {field}")

    correlation_id = str(body["correlation_id"])
    idempotency_key = str(body["idempotency_key"])

    if len(idempotency_key) > 200:
        raise ValueError("Idempotency key is too long")

    log_event(
        logging.INFO,
        "Transaction event received",
        correlation_id,
        event_id=body["event_id"],
        transaction_id=body["transaction_id"],
    )

    # Test hook: deliberate failure to demonstrate SQS retries and DLQ.
    # This happens before the idempotency record is written.
    if body.get("force_failure") is True:
        log_event(
            logging.ERROR,
            "Deliberate test failure requested",
            correlation_id,
            event_id=body["event_id"],
        )
        raise RuntimeError("Deliberate Day 8 DLQ test failure")

    record_id = f"DAY8#{idempotency_key}"

    item = {
        "record_id": record_id,
        "event_type": str(body["event_type"]),
        "event_id": str(body["event_id"]),
        "transaction_id": str(body["transaction_id"]),
        "idempotency_key": idempotency_key,
        "correlation_id": correlation_id,
        "amount": str(body["amount"]),
        "currency": str(body["currency"]),
        "status": "PROCESSED",
        "processed_at": datetime.now(timezone.utc).isoformat(),
        "payload_json": json.dumps(body, separators=(",", ":")),
    }

    try:
        table.put_item(
            Item=item,
            ConditionExpression="attribute_not_exists(record_id)",
        )

        log_event(
            logging.INFO,
            "Transaction event processed successfully",
            correlation_id,
            event_id=body["event_id"],
            transaction_id=body["transaction_id"],
            record_id=record_id,
        )

    except ClientError as exc:
        if exc.response.get("Error", {}).get("Code") == "ConditionalCheckFailedException":
            log_event(
                logging.INFO,
                "Duplicate event ignored",
                correlation_id,
                event_id=body["event_id"],
                record_id=record_id,
            )
            return

        raise


def lambda_handler(event, context):
    records = event.get("Records", [])

    for record in records:
        process_record(record)

    return {
        "status": "success",
        "records_received": len(records),
    }
