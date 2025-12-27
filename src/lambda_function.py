"""
AWS Lambda Handler - Hello World
Minimal Lambda function with structured logging
"""

import json
import logging
from datetime import datetime

# Configure structured logging
logger = logging.getLogger()
logger.setLevel(logging.INFO)


def lambda_handler(event, context):
    """
    Main Lambda handler function
    
    Args:
        event: Lambda event object
        context: Lambda context object
        
    Returns:
        dict: Response with statusCode and body
    """
    
    # Log the incoming event
    logger.info(json.dumps({
        "message": "Lambda invoked",
        "timestamp": datetime.utcnow().isoformat(),
        "request_id": context.aws_request_id,
        "function_arn": context.invoked_function_arn,
        "memory_limit_mb": context.memory_limit_in_mb,
        "remaining_time_ms": context.get_remaining_time_in_millis()
    }))
    
    # Process the event
    try:
        response_body = {
            "message": "Hello World from AWS Lambda!",
            "timestamp": datetime.utcnow().isoformat(),
            "request_id": context.aws_request_id,
            "event": event
        }
        
        logger.info(json.dumps({
            "message": "Lambda execution successful",
            "request_id": context.aws_request_id
        }))
        
        return {
            "statusCode": 200,
            "headers": {
                "Content-Type": "application/json"
            },
            "body": json.dumps(response_body)
        }
        
    except Exception as e:
        logger.error(json.dumps({
            "message": "Lambda execution failed",
            "error": str(e),
            "request_id": context.aws_request_id
        }))
        
        return {
            "statusCode": 500,
            "headers": {
                "Content-Type": "application/json"
            },
            "body": json.dumps({
                "message": "Internal server error",
                "error": str(e),
                "request_id": context.aws_request_id
            })
        }
