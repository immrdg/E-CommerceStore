#!/bin/bash
set -euxo pipefail
exec > >(tee /var/log/user-data.log) 2>&1

apt-get update -y
apt-get install -y ca-certificates curl
curl -fsSL https://get.docker.com | sh
systemctl enable --now docker

docker network create ecommerce-net || true

docker run -d --name mongo --restart unless-stopped --network ecommerce-net mongo:6

run_backend() { # name port db
  docker pull ${dockerhub_user}/ecommerce-$1:${image_tag}
  docker run -d --name $1 --restart unless-stopped --network ecommerce-net \
    -p $2:$2 -e PORT=$2 -e JWT_SECRET="$(openssl rand -hex 24)" \
    -e MONGODB_URI=mongodb://mongo:27017/$3 \
    -e USER_SERVICE_URL=http://user-service:3001 \
    -e PRODUCT_SERVICE_URL=http://product-service:3002 \
    -e CART_SERVICE_URL=http://cart-service:3003 \
    ${dockerhub_user}/ecommerce-$1:${image_tag}
}
run_backend user-service    3001 ecommerce_users
run_backend product-service 3002 ecommerce_products
run_backend cart-service    3003 ecommerce_carts
run_backend order-service   3004 ecommerce_orders

docker pull ${dockerhub_user}/ecommerce-frontend:${image_tag}
docker run -d --name frontend --restart unless-stopped --network ecommerce-net \
  -p 80:80 -p 3000:80 \
  ${dockerhub_user}/ecommerce-frontend:${image_tag}
