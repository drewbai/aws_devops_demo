import json
import logging
import os
from typing import Any, Dict

# Configure logging level via environment variable (default INFO)
LOG_LEVEL = os.getenv("LOG_LEVEL", "INFO").upper()
logging.basicConfig(level=getattr(logging, LOG_LEVEL, logging.INFO), format="%(message)s")
logger = logging.getLogger("aws-devops-demo")

SERVICE_NAME = os.getenv("SERVICE_NAME", "aws-devops-demo")


def _structured_log(level: int, message: str, **fields: Any) -> None:
    """Emit a structured JSON log line (minimal but production-friendly)."""
    payload: Dict[str, Any] = {
        "service": SERVICE_NAME,
        "message": message,
        "level": logging.getLevelName(level),
    }
    if fields:
        payload.update(fields)
    logger.log(level, json.dumps(payload))


def handler(event: Dict[str, Any], context: Any) -> Dict[str, Any]:
    """AWS Lambda handler for API Gateway HTTP API (payload v2)."""
    request_context = event.get("requestContext", {})
    http_info = request_context.get("http", {})
    headers = event.get("headers", {}) or {}

    request_id = getattr(context, "aws_request_id", None)
    correlation_id = headers.get("x-correlation-id") or headers.get("x-request-id")

    _structured_log(
        logging.INFO,
        "request_received",
        requestId=request_id,
        method=http_info.get("method"),
        path=http_info.get("path"),
        sourceIp=http_info.get("sourceIp"),
        userAgent=headers.get("user-agent"),
        correlationId=correlation_id,
    )

    body = {
        "service": SERVICE_NAME,
        "message": "Hello from Lambda",
        "requestId": request_id,
    }

    response = {
        "statusCode": 200,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps(body),
        "isBase64Encoded": False,
    }

    _structured_log(logging.INFO, "response_sent", requestId=request_id, statusCode=200)
    return response
