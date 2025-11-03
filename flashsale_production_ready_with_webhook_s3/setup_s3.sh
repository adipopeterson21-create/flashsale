
#!/bin/bash
# setup_s3.sh - Create S3 bucket and IAM user for uploads.
# USAGE: ./setup_s3.sh af-south-1 my-bucket-name
REGION="$1"
BUCKET="$2"
if [ -z "$REGION" ] || [ -z "$BUCKET" ]; then
  echo "Usage: $0 <aws-region> <bucket-name>"
  echo "Example: $0 af-south-1 flashsale-media-$(date +%s)"
  exit 1
fi

echo "Creating S3 bucket $BUCKET in region $REGION..."
aws s3api create-bucket --bucket "$BUCKET" --region "$REGION" --create-bucket-configuration LocationConstraint="$REGION"
echo "Applying public-read policy (you may want to restrict this for production)..."
cat > /tmp/policy.json <<POL
{
  "Version":"2012-10-17",
  "Statement":[{
    "Sid":"PublicReadGetObject",
    "Effect":"Allow",
    "Principal":"*",
    "Action":["s3:GetObject"],
    "Resource":["arn:aws:s3:::%BUCKET%/*"]
  }]
}
POL
sed -i "s/%BUCKET%/$BUCKET/g" /tmp/policy.json
aws s3api put-bucket-policy --bucket "$BUCKET" --policy file:///tmp/policy.json --region "$REGION"
echo "Creating IAM user with programmatic access..."
aws iam create-user --user-name "${BUCKET}-uploader"
aws iam put-user-policy --user-name "${BUCKET}-uploader" --policy-name "${BUCKET}-policy" --policy-document '{
  "Version":"2012-10-17",
  "Statement":[{
    "Effect":"Allow",
    "Action":[
      "s3:PutObject",
      "s3:PutObjectAcl",
      "s3:GetObject"
    ],
    "Resource":"arn:aws:s3:::%BUCKET%/*"
  }]
}'
CREDENTIALS=$(aws iam create-access-key --user-name "${BUCKET}-uploader")
echo "=== Credentials ==="
echo "$CREDENTIALS"
echo "Store these values in backend/.env as AWS_ACCESS_KEY_ID and AWS_SECRET_ACCESS_KEY"
echo "Done."
