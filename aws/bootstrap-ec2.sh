#!/bin/bash
set -euo pipefail
exec > >(tee /var/log/cloud-project-bootstrap.log) 2>&1

dnf install -y docker git
systemctl enable --now docker
mkdir -p /opt/cloud-project
git clone https://github.com/SehajdeepSinghNibber/cloud-project.git /opt/cloud-project/app
cd /opt/cloud-project/app

cat > /opt/cloud-project/app/.env <<EOF
NODE_ENV=production
PORT=5000
MONGO_URI=mongodb://cloud-project-mongo:27017/mern-ecommerce
ACCESS_TOKEN_SECRET=$(openssl rand -hex 32)
REFRESH_TOKEN_SECRET=$(openssl rand -hex 32)
CLOUDINARY_CLOUD_NAME=
CLOUDINARY_API_KEY=
CLOUDINARY_API_SECRET=
STRIPE_SECRET_KEY=sk_test_placeholder
CLIENT_URL=https://d1bzak631c64ps.cloudfront.net
EOF
chmod 600 /opt/cloud-project/app/.env

docker build -t cloud-project-backend .
docker volume create cloud-project-mongo-data
docker network create cloud-project-net
docker run -d --name cloud-project-mongo --restart unless-stopped \
  --network cloud-project-net \
  -v cloud-project-mongo-data:/data/db \
  mongo:7 --wiredTigerCacheSizeGB 0.25
docker run -d --name cloud-project-backend --restart unless-stopped \
  --network cloud-project-net -p 5000:5000 \
  --env-file /opt/cloud-project/app/.env \
  cloud-project-backend
