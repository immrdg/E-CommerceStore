# Deployment: Node.js E-commerce on AWS with Terraform and Docker

## Architecture
- One VPC (10.0.0.0/16), one public subnet, internet gateway and route table.
- One Ubuntu 22.04 `t3.small` EC2 instance, bootstrapped by Terraform `user_data`.
- On the instance, Docker runs 6 containers on a user-defined network `ecommerce-net`:

| Container | Image | Port |
|---|---|---|
| frontend (nginx) | `<user>/ecommerce-frontend` | 80 (also published on 3000) |
| user-service | `<user>/ecommerce-user-service` | 3001 |
| product-service | `<user>/ecommerce-product-service` | 3002 |
| cart-service | `<user>/ecommerce-cart-service` | 3003 |
| order-service | `<user>/ecommerce-order-service` | 3004 |
| mongo | `mongo:6` (official) | 27017, internal only |

The frontend is the React app in `frontend/`, built in a multi-stage Dockerfile and served by nginx.
nginx routes `/api/auth|users` to user-service, `/api/products|categories` to product-service,
`/api/cart` to cart-service and `/api/orders|payments` to order-service. The browser only talks to the
frontend address, so no public IP is baked into the build. `/live` returns "Frontend is Live" and
`/status/{user,products,cart,orders}` show each backend's sample response (e.g. `User Service Running`).
Each backend also has JSON on `/health`.

## Terraform layout (Terragrunt)
```
infrastructure/terraform/
  root.hcl                      # shared: generates the AWS provider, optional S3 backend
  modules/app-stack/            # reusable: VPC, subnet, IGW, SG, EC2 + user-data
  environments/dev/us-east-1/terragrunt.hcl    # source + inputs { ... }
  environments/prod/us-east-1/terragrunt.hcl
```
Each environment/region sets its values in the `inputs` block of its `terragrunt.hcl`.
To add a region or environment, copy a directory and edit `inputs`. Requires `terragrunt` and `terraform`.

## Security group
- 80 and 3000 from `0.0.0.0/0` (frontend).
- 3001-3004 only from members of the same security group (internal service traffic).
- SSH disabled unless `ssh_cidr` is set.

## Steps
1. Build, test and push images (needs `docker login`):
   ```
   export DOCKERHUB_USER=<your-user>
   ./scripts/build-push.sh --push
   ```
   Make the repositories public on Docker Hub.
2. Local test: run each image with `-e PORT=...` and `curl localhost:<port>/`.
3. Provision (needs AWS credentials, e.g. `aws sso login`):
   ```
   cd infrastructure/terraform/environments/dev/us-east-1
   export TF_VAR_dockerhub_user=$DOCKERHUB_USER
   terragrunt apply
   ```
4. Open the `frontend_url` output. Allow 2-3 minutes for user-data to finish.
5. Clean up: `terragrunt destroy`.

## Verification
- Browser: `http://<public_ip>` shows the store. `/live` returns "Frontend is Live"; `/status/user` etc. return `... Service Running`.
- On the instance (if SSH is enabled): `docker ps`, `cat /var/log/user-data.log`.

## Assumptions
- Images are built for `linux/amd64` (the EC2 architecture), so builds on Apple Silicon work.
- Region defaults to `us-east-1`; a new VPC is created rather than using the default VPC.
- `frontend/src/services/api.js` defaults to same-origin URLs so nginx can route API calls.
- Each service is reachable on its own port only from inside the security group.
