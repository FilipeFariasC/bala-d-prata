#!/bin/sh
# Detect AWS/IaC stack signals. Read-only; no network; no installs.
# Usage: detect-aws-stack.sh [directory]

set -eu

usage() {
  echo "Usage: $0 [directory]" >&2
  exit 2
}

[ $# -le 1 ] || usage
root=${1:-.}
[ -d "$root" ] || { echo "Error: not a directory: $root" >&2; exit 2; }
cd "$root"

echo "== aws stack =="
for f in package.json pyproject.toml requirements.txt go.mod pom.xml build.gradle build.gradle.kts Gemfile cdk.json template.yaml template.yml samconfig.toml serverless.yml serverless.yaml Pulumi.yaml docker-compose.yml compose.yml; do
  [ -f "$f" ] && echo "config: $f"
done

find . -maxdepth 4 \( -name '*.tf' -o -name '*.tfvars' -o -name '*.tfvars.json' -o -name 'cdk.json' -o -name 'template.yaml' -o -name 'template.yml' -o -name 'serverless.yml' -o -name 'serverless.yaml' \) 2>/dev/null | head -n 60 | sed 's#^\./##' | while IFS= read -r f; do echo "iac: $f"; done

echo "== terraform/cdk signals =="
grep -RIn --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build --exclude-dir=vendor --exclude-dir=.venv -E 'provider "aws"|terraform-aws-modules|aws_cdk|@aws-cdk|from aws_cdk|AWS::|aws_lambda|aws_ecs|aws_eks|aws_s3_bucket|aws_db_instance|aws_vpc' . 2>/dev/null | head -n 60 || true

echo "== sdk/deps =="
if [ -f package.json ]; then
  node -e "const fs=require('fs');const p=JSON.parse(fs.readFileSync('package.json','utf8'));const d={...p.dependencies,...p.devDependencies};const pick=['aws-sdk','@aws-sdk/client-s3','@aws-sdk/client-dynamodb','@aws-sdk/client-lambda','aws-cdk-lib','constructs','@aws-cdk/aws-lambda'];for(const k of Object.keys(d||{})){if(pick.includes(k)||k.startsWith('@aws-sdk/')||k.startsWith('@aws-cdk/')) console.log('dep: '+k+'@'+d[k]);}" 2>/dev/null | head -n 60 || true
fi
if [ -f go.mod ]; then
  grep -E 'github.com/aws/aws-sdk-go|github.com/aws/aws-sdk-go-v2' go.mod 2>/dev/null | sed 's/^/go: /' | head -n 40 || true
fi
if [ -f requirements.txt ] || [ -f pyproject.toml ]; then
  grep -Ehi 'boto3|botocore|aws-cdk|awscli|moto' requirements.txt pyproject.toml 2>/dev/null | sed 's/^/python: /' | head -n 40 || true
fi

echo "== service signals =="
for pat in 'aws_vpc' 'aws_subnet' 'aws_security_group' 'aws_iam_' 'aws_s3_bucket' 'aws_cloudfront' 'aws_route53' 'aws_lb' 'aws_ecs' 'aws_eks' 'aws_lambda' 'aws_apigateway' 'aws_dynamodb' 'aws_rds' 'aws_db_instance' 'aws_sqs' 'aws_sns' 'aws_kinesis' 'aws_cloudtrail' 'aws_kms' 'aws_secretsmanager' 'AWS::S3' 'AWS::Lambda' 'AWS::IAM' 'AWS::ECS' 'AWS::EKS' 'AWS::DynamoDB'; do
  count=$(grep -RIn --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build --exclude-dir=vendor --exclude-dir=.venv -- "$pat" . 2>/dev/null | wc -l | tr -d '[:space:]')
  [ "$count" != "0" ] && echo "signal: $pat=$count"
done

echo "== risk signals (review manually) =="
for pat in 'AKIA[0-9A-Z]{16}' 'ASIA[0-9A-Z]{16}' 'aws_secret_access_key' '0\.0\.0\.0/0' '::/0' 'acl *= *"public-read"' 'force_destroy *= *true' 'deletion_protection *= *false' 'publicly_accessible *= *true' '"Effect":"Allow".*"Action":"\*"' 'AdministratorAccess' 'aws_iam_access_key' 'skip_final_snapshot *= *true'; do
  count=$(grep -RInE --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build --exclude-dir=vendor --exclude-dir=.venv -- "$pat" . 2>/dev/null | wc -l | tr -d '[:space:]')
  [ "$count" != "0" ] && echo "signal: $pat=$count"
done

echo "== tests/docs =="
grep -RIl --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build --exclude-dir=vendor --exclude-dir=.venv -E 'aws|terraform|cloudformation|cdk|lambda|eks|ecs|s3|iam' test tests spec e2e docs README.md 2>/dev/null | head -n 40 || echo "no aws test/doc files found"

echo "== done =="
