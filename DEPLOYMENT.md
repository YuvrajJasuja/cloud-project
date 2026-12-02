# AWS deployment (current)

**Public site:** https://d1bzak631c64ps.cloudfront.net

Deployed on 2 December 2026 to AWS account `638110165960`, region `ap-southeast-2` (Sydney). The old deployment was discarded; these are the current resources.

## Architecture

- CloudFront distribution `E261ZTCGBGWS4P` serves the React/Vite frontend from private S3 bucket `cloud-project-frontend-638110165960` using origin access control `E2B1Q2YXXRZI9M`.
- `/api/*` routes through CloudFront to EC2 instance `i-0c4fa5248153ba2ac`, a `t4g.micro` at `ec2-13-54-46-140.ap-southeast-2.compute.amazonaws.com:5000`.
- The EC2 instance runs separate Docker containers for Express and MongoDB 7. MongoDB uses persistent Docker volume `cloud-project-mongo-data` and has no public port.
- Security group `sg-0c193460df3efaa73` permits inbound TCP 5000 from CloudFront's origin-facing prefix list `pl-b8a742d1` only. No SSH port is open. The instance is managed by Systems Manager through IAM instance profile `cloud-project-ec2-profile`.
- CloudFront Function `cloud-project-spa-rewrite` rewrites frontend deep links to `/index.html`.

The site uses CloudFront HTTPS. The S3 bucket blocks public access; visitors access its files through CloudFront. The EC2 origin uses HTTP between CloudFront and the instance. Its public IP/DNS can change after stop/start; update the CloudFront origin if that happens.

## Current status

- Verified CloudFront deployment status `Deployed`.
- Verified `GET /api/products/featured` returns HTTP 200 and JSON through CloudFront.
- Seeded seven sample products in MongoDB and verified the live home page displays them.
- Verified a direct reload of `/category/jeans` displays the Jeans page and product.
- Checkout needs an official Stripe **test** secret key. Cloudinary upload is not operational because all three `CLOUDINARY_` values in the EC2 `.env` are still empty as of 2 December 2026. An attempted upload of the seven catalog images stopped before sending any image. The current catalog images remain served from S3 through CloudFront.
- AWS Free plan has usage limits. Running EC2, S3 storage, and CloudFront requests can incur charges beyond included allowances.

## Server configuration

The EC2 bootstrap source is [`aws/bootstrap-ec2.sh`](aws/bootstrap-ec2.sh). It clones the public GitHub repository, builds the backend container, creates random JWT secrets, and starts MongoDB and Express. The actual `.env` is stored on EC2 at `/opt/cloud-project/app/.env` with mode 600; do not commit it. The running instance had its MongoDB hostname corrected to `cloud-project-mongo`, and the local bootstrap source now matches.

The running EC2 instance was built from repository commit `79da3ab`. Changes to this local working tree are not automatically deployed. For frontend changes, build in CloudShell with `npm ci --prefix frontend` and `npm run build --prefix frontend`, sync `frontend/dist/` to the S3 bucket, then create a CloudFront invalidation. For backend changes, update the checkout on EC2 through Systems Manager, rebuild `cloud-project-backend`, and recreate its container. Preserve the MongoDB volume.

## Quick checks

```bash
aws cloudfront get-distribution --id E261ZTCGBGWS4P --query 'Distribution.Status' --output text
curl -i https://d1bzak631c64ps.cloudfront.net/api/products/featured
```

Open the public URL and visit a category page. The seven sample products are demo records. Stripe checkout and Cloudinary upload should be demonstrated only after their test credentials are configured.
