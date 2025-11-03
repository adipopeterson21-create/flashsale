

---
## Stripe Webhook setup
1. Create a webhook endpoint in the Stripe Dashboard pointing to: `https://yourdomain.com/webhook/stripe` or for local testing use `http://localhost:5000/webhook/stripe`.
2. Run `stripe listen --forward-to http://localhost:5000/webhook/stripe` locally to forward events during development.
3. Copy the webhook signing secret into `backend/.env` as `STRIPE_WEBHOOK_SECRET`.
4. The backend will verify signatures and update orders/donations when `checkout.session.completed` events arrive.

## S3 setup scripts
- Use `./setup_s3.sh <region> <bucket-name>` to create a bucket and an IAM user (requires AWS CLI configured locally).
- Or deploy `s3-stack.yaml` via CloudFormation (AWS Console or `aws cloudformation deploy ...`).
- After provisioning, put credentials in `backend/.env`:
  - AWS_ACCESS_KEY_ID
  - AWS_SECRET_ACCESS_KEY
  - AWS_REGION
  - AWS_BUCKET_NAME
