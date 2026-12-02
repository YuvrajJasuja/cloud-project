# E-Commerce Store

Live demo: https://d1bzak631c64ps.cloudfront.net/

A MERN e-commerce project with a React/Vite frontend, Express API, and MongoDB. It includes product categories, featured products, accounts, cart, coupons, an admin dashboard, and a Stripe checkout integration.

## Where the code is

- `frontend/src/`: React pages, components, and Zustand stores
- `backend/`: Express routes, controllers, models, and database connection
- `Dockerfile`: backend container build
- `aws/bootstrap-ec2.sh`: EC2 setup script
- `DEPLOYMENT.md`: current AWS resources and deployment status
- `PROJECT_GUIDE.md`: detailed project explanation and API reference

## AWS deployment

CloudFront serves the public HTTPS link. It reads the built frontend and category images from a private S3 bucket and forwards `/api/*` requests to the Express container on EC2. MongoDB runs in another Docker container on that EC2 instance. The S3 bucket and MongoDB port are not public.

The deployed sample catalog has seven products. Stripe checkout requires a Stripe test secret key. Cloudinary image upload requires Cloudinary credentials; those EC2 settings were still empty at the last check. Do not commit credentials to this repository.

See [DEPLOYMENT.md](DEPLOYMENT.md) for the current resource IDs, checks, and operational notes.
