# Deployment guide

## Prerequisites

Install Terraform >= 1.6, AWS CLI v2, `kubectl`, Helm v3 and Docker. Authenticate AWS CLI to an account where you are authorised to create the listed resources.

## AWS bootstrap

Terraform creates a VPC, private EKS worker nodes and an immutable ECR repository. It deliberately uses one NAT gateway in `dev` to control costs. For production, change this to a NAT gateway per availability zone and keep Terraform state in encrypted S3 with DynamoDB locking.

```bash
cd infra/terraform
cp terraform.tfvars.example terraform.tfvars
terraform init && terraform validate && terraform plan
terraform apply
aws eks update-kubeconfig --region ap-south-1 --name sentinel-dev
```

## Deploy

Build and push an immutable tag, then use that exact tag in Helm. Never deploy `latest`.

```bash
docker build -t <ECR_URL>:<GIT_SHA> .
docker push <ECR_URL>:<GIT_SHA>
helm upgrade --install sentinel ./helm/sentinel-api -n sentinel --create-namespace \
  --set image.repository=<ECR_URL> --set image.tag=<GIT_SHA> --atomic --timeout 5m
```

## GitHub Actions authentication

Create an IAM role trust policy for GitHub’s OIDC provider restricted to this repository and the `production` environment. Store only the role ARN as `AWS_DEPLOY_ROLE_ARN`; the workflow uses short-lived credentials. Add `AWS_REGION`, `EKS_CLUSTER_NAME` and `ECR_REPOSITORY` as repository variables.
