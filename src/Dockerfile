# Use the official AWS Lambda Python base image
FROM public.ecr.aws/lambda/python:3.12

# Copy the function code
COPY lambda_function.py ${LAMBDA_TASK_ROOT}

# Set the CMD to your handler (basename.method_name)
CMD [ "lambda_function.lambda_handler" ]
