# AWS Lambda Deployment

## Overview
This directory contains the AWS Lambda handler for the trip booking API.

## Prerequisites
- AWS CLI configured
- AWS SAM CLI (optional, for local testing)
- Maven installed

## Building the Lambda Function

```bash
cd aws/lambda
mvn clean package
```

This creates a JAR file in the `target` directory that can be deployed to AWS Lambda.

## Deployment Options

### Option 1: Deploy via AWS Console
1. Go to AWS Lambda Console
2. Create a new function
3. Upload the JAR file from `target/ubermark-lambda-1.0.0.jar`
4. Set handler to: `com.ubermark.lambda.TripHandler::handleRequest`
5. Configure API Gateway trigger

### Option 2: Deploy via AWS CLI
```bash
aws lambda create-function \
  --function-name ubermark-trip-handler \
  --runtime java17 \
  --role arn:aws:iam::YOUR_ACCOUNT:role/lambda-execution-role \
  --handler com.ubermark.lambda.TripHandler::handleRequest \
  --zip-file fileb://target/ubermark-lambda-1.0.0.jar
```

### Option 3: Deploy via AWS SAM
Create a `template.yaml` file and use SAM CLI to deploy.

## Environment Variables
Set these in Lambda configuration:
- `DB_HOST`: Database host
- `DB_NAME`: Database name
- `DB_USER`: Database user
- `DB_PASSWORD`: Database password (use AWS Secrets Manager for production)

## Note
This is a simplified Lambda handler. For production, consider:
- Integrating with RDS for database access
- Using API Gateway for HTTP endpoints
- Implementing proper error handling and logging
- Adding authentication/authorization

