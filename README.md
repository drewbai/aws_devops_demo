AWS DevOps Demo — Serverless Lambda + API Gateway (Terraform)
A fully reproducible, infrastructure‑as‑code demonstration that deploys an AWS Lambda function behind an API Gateway HTTP API using Terraform.
This project is designed as a DevOps interview‑ready artifact, showcasing cloud fundamentals, IaC discipline, and clean operational patterns.

🚀 Overview
This demo provisions a complete serverless application using Terraform:

AWS Lambda (Python 3.12)

API Gateway HTTP API with $default route

IAM execution role with least‑privilege policy

Lambda invoke permissions for API Gateway

Automatic deployment via API Gateway default stage

The result is a live, public HTTP endpoint returning a simple JSON response.

🧱 Architecture
Code
Client → API Gateway HTTP API → Lambda Function → CloudWatch Logs
Terraform manages:

IAM role + policy attachment

Lambda packaging + deployment

API Gateway creation

Integration + routing

Permissions

Outputs (invoke URL)

📁 Project Structure
Code
aws_devops_demo/
│
├── lambda_function.py      # Python Lambda handler
├── function.zip            # Packaged Lambda artifact
├── main.tf                 # Terraform configuration
└── README.md               # Project documentation
🧩 Lambda Function (Python)
python
def lambda_handler(event, context):
    return {
        "statusCode": 200,
        "body": "Hello from Drew's AWS Lambda!"
    }
🛠️ Terraform Configuration
The Terraform file (main.tf) includes:

AWS provider configuration

IAM role + policy

Lambda function resource

API Gateway HTTP API

Integration + route

Lambda permission

Output for the invoke URL

This ensures a single‑command deployment.

▶️ How to Deploy
1. Configure AWS CLI
Code
aws configure
Use your IAM user’s access key and secret key.

2. Initialize Terraform
Code
terraform init
3. Apply the Infrastructure
Code
terraform apply
Approve with:

Code
yes
Terraform will output:

Code
invoke_url = "https://xxxxx.execute-api.us-east-1.amazonaws.com"
4. Test the Endpoint
Code
curl https://xxxxx.execute-api.us-east-1.amazonaws.com
Expected:

Code
Hello from Drew's AWS Lambda!
🧹 Cleanup
To remove all resources:

Code
terraform destroy
Approve with:

Code
yes
🎯 What This Demo Demonstrates
Cloud fundamentals (IAM, Lambda, API Gateway)

Infrastructure as Code with Terraform

Least‑privilege IAM role design

Serverless deployment patterns

Reproducible, deterministic DevOps workflow

Clean separation of code + infrastructure

This is a strong portfolio artifact for DevOps, Cloud, and Platform Engineering roles.

📌 Future Enhancements (Optional)
Add CloudWatch log queries

Add environment variables

Add multiple routes

Add S3 integration

Add CI/CD pipeline (GitHub Actions)

Add local debugging via AWS SAM
