from fastapi import FastAPI
from mangum import Mangum
from datetime import datetime
import logging
import os

# Set up logging
logger = logging.getLogger()
logger.setLevel(logging.INFO)

# Create FastAPI app
app = FastAPI(
    title="Lambda FastAPI with Mangum",
    description="Serverless API running on AWS Lambda Container",
    version="1.0.0"
)

@app.get("/")
def read_root():
    """Root endpoint for health check or greeting"""
    return {
        "message": "Hello from FastAPI on Lambda!",
        "timestamp": datetime.utcnow().isoformat(),
        "runtime": "Python 3.12 (Container Image)"
    }

@app.get("/hello/{name}")
def read_item(name: str):
    """Example dynamic route"""
    return {
        "message": f"Hello, {name}!",
        "timestamp": datetime.utcnow().isoformat()
    }

@app.get("/info")
def get_info():
    """Returns environment info"""
    return {
        "aws_region": os.environ.get("AWS_REGION", "local"),
        "function_name": os.environ.get("AWS_LAMBDA_FUNCTION_NAME", "local"),
        "log_group": os.environ.get("AWS_LAMBDA_LOG_GROUP_NAME", "local")
    }

# Wrap FastAPI app with Mangum for Lambda support
# 'handler' is what Lambda calls
lambda_handler = Mangum(app, lifespan="off")
