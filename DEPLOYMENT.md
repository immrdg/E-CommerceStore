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

## Architecture diagram

```mermaid
flowchart LR
    user([User / Browser])
    hub[(Docker Hub<br/>dgireesh21/ecommerce-*)]
    tg["Terragrunt + Terraform<br/>(modules/app-stack)"]

    subgraph vpc["AWS us-east-1 · VPC 10.0.0.0/16 · Public subnet 10.0.1.0/24 · Internet Gateway"]
        subgraph ec2["EC2 Ubuntu 22.04 · Security group: 80/3000 public, 3001-3004 internal only"]
            fe["frontend (React + nginx)<br/>:80 / :3000"]
            subgraph net["Docker network: ecommerce-net"]
                us["user-service :3001"]
                ps["product-service :3002"]
                cs["cart-service :3003"]
                os["order-service :3004"]
                mongo[("MongoDB 6 :27017")]
            end
        end
    end

    tg -- "terragrunt apply" --> vpc
    hub -. "docker pull via user-data" .-> ec2
    user -- "HTTP :80" --> fe
    fe -- "/api/auth, /api/users" --> us
    fe -- "/api/products, /api/categories" --> ps
    fe -- "/api/cart" --> cs
    fe -- "/api/orders, /api/payments" --> os
    cs -- "product lookup" --> ps
    os -- "cart + stock" --> cs
    us --> mongo
    ps --> mongo
    cs --> mongo
    os --> mongo
```

![Architecture diagram](docs/architecture.png)

Only the frontend is exposed to the internet. nginx routes `/api/*` to the backends over the
Docker network, and the backends call each other by container name.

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

## Run `docker ps` on the EC2 instance

SSH is closed by default. Allow your IP by setting `ssh_cidr` in the `inputs` block of
`terragrunt.hcl` and applying:

```hcl
ssh_cidr = "<your-public-ip>/32"   # curl -s ifconfig.me
```

No EC2 key pair is needed. Use EC2 Instance Connect: generate a temporary key, push its public
half to the instance, then SSH within 60 seconds. The private key stays on your machine and
nothing is stored in Terraform.

```bash
ssh-keygen -t ed25519 -N "" -f /tmp/ec2key
aws ec2-instance-connect send-ssh-public-key \
  --instance-id <instance_id> --instance-os-user ubuntu \
  --ssh-public-key file:///tmp/ec2key.pub --region <region>
ssh -i /tmp/ec2key ubuntu@<public_ip>
```

On the instance (`sudo` is required for docker):

```bash
sudo docker ps
sudo docker logs user-service
sudo tail -n 30 /var/log/user-data.log
```

Repeat the `send-ssh-public-key` command before each new session. When done, set `ssh_cidr`
back to `null`, run `terragrunt apply`, and delete `/tmp/ec2key*`.

Alternatively, in the console: EC2 > Instances > Connect > EC2 Instance Connect (requires port 22
open to the AWS range for the region, e.g. `18.206.107.24/29` for us-east-1).

## Assumptions
- Images are built for `linux/amd64` (the EC2 architecture), so builds on Apple Silicon work.
- Region defaults to `us-east-1`; a new VPC is created rather than using the default VPC.
- `frontend/src/services/api.js` defaults to same-origin URLs so nginx can route API calls.
- Each service is reachable on its own port only from inside the security group.
