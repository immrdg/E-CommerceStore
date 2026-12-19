# E-Commerce Microservices Application

A full-stack MERN e-commerce application built with microservices architecture, featuring 4 separate Node.js backend services and a React frontend.

## 🏗️ Architecture Overview

This application demonstrates modern microservices architecture with the following components:

```
Frontend (React) → API Gateway → Microservices
                                    ├── User Service (3001)
                                    ├── Product Service (3002)
                                    ├── Cart Service (3003)
                                    └── Order Service (3004)
```

### AWS Deployment Architecture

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

## 🔧 Technology Stack

### Backend
- **Runtime**: Node.js with Express.js
- **Database**: MongoDB with Mongoose ODM
- **Authentication**: JWT tokens
- **Architecture**: RESTful APIs with microservices

### Frontend
- **Framework**: React 18
- **Routing**: React Router
- **State Management**: React Query + Context API
- **HTTP Client**: Axios
- **Styling**: CSS3 with responsive design

## 📦 Microservices

### 1. User Service (Port 3001)
- User registration and authentication
- Profile management
- JWT token generation and validation
- User data persistence

**Endpoints:**
- `POST /api/auth/register` - User registration
- `POST /api/auth/login` - User authentication
- `GET /api/auth/me` - Get current user
- `GET /api/users/profile` - Get user profile
- `PUT /api/users/profile` - Update user profile

### 2. Product Service (Port 3002)
- Product catalog management
- Category management
- Product search and filtering
- Inventory tracking

**Endpoints:**
- `GET /api/products` - Get products with filtering/pagination
- `GET /api/products/:id` - Get single product
- `POST /api/products` - Create product (admin)
- `PUT /api/products/:id` - Update product (admin)
- `DELETE /api/products/:id` - Soft delete product (admin)
- `GET /api/categories` - Get all categories
- `POST /api/categories` - Create category (admin)

### 3. Cart Service (Port 3003)
- Shopping cart management
- Add/remove/update cart items
- Cart validation
- Integration with Product Service

**Endpoints:**
- `GET /api/cart/:userId` - Get user's cart
- `POST /api/cart/:userId/items` - Add item to cart
- `PUT /api/cart/:userId/items/:productId` - Update cart item
- `DELETE /api/cart/:userId/items/:productId` - Remove cart item
- `DELETE /api/cart/:userId` - Clear entire cart
- `POST /api/cart/:userId/validate` - Validate cart items

### 4. Order Service (Port 3004)
- Order creation and management
- Payment processing simulation
- Order status tracking
- Integration with Cart and Product Services

**Endpoints:**
- `GET /api/orders/user/:userId` - Get user's orders
- `GET /api/orders/:id` - Get single order
- `POST /api/orders` - Create new order
- `PUT /api/orders/:id/status` - Update order status
- `DELETE /api/orders/:id` - Cancel order
- `POST /api/payments/process` - Process payment
- `POST /api/payments/refund` - Process refund

## 🚀 Getting Started

### Prerequisites
- Node.js 16+ and npm
- MongoDB (local or cloud instance)

### Installation

1. **Clone the repository**
```bash
git clone <repository-url>
cd ecommerce-microservices
```

2. **Install dependencies for each service**
```bash

# Install User Service dependencies
cd backend/user-service && npm install

# Install Product Service dependencies
cd ../product-service && npm install

# Install Cart Service dependencies
cd ../cart-service && npm install

# Install Order Service dependencies
cd ../order-service && npm install

# Install Frontend dependencies
cd ../../frontend && npm install
```

3. **Set up environment variables**

Create `.env` files in each service directory:

**backend/user-service/.env:**
```env
PORT=3001
MONGODB_URI=mongodb://localhost:27017/ecommerce_users
JWT_SECRET=your-jwt-secret-key
```

**backend/product-service/.env:**
```env
PORT=3002
MONGODB_URI=mongodb://localhost:27017/ecommerce_products
```

**backend/cart-service/.env:**
```env
PORT=3003
MONGODB_URI=mongodb://localhost:27017/ecommerce_carts
PRODUCT_SERVICE_URL=http://localhost:3002
```

**backend/order-service/.env:**
```env
PORT=3004
MONGODB_URI=mongodb://localhost:27017/ecommerce_orders
CART_SERVICE_URL=http://localhost:3003
PRODUCT_SERVICE_URL=http://localhost:3002
USER_SERVICE_URL=http://localhost:3001
```

**frontend/.env:**
```env
REACT_APP_USER_SERVICE_URL=http://localhost:3001
REACT_APP_PRODUCT_SERVICE_URL=http://localhost:3002
REACT_APP_CART_SERVICE_URL=http://localhost:3003
REACT_APP_ORDER_SERVICE_URL=http://localhost:3004
```

### Running the Application


** Run services individually**

Terminal 1 - User Service:
```bash
cd backend/user-service && npm start
```

Terminal 2 - Product Service:
```bash
cd backend/product-service && npm start
```

Terminal 3 - Cart Service:
```bash
cd backend/cart-service && npm start
```

Terminal 4 - Order Service:
```bash
cd backend/order-service && npm start
```

Terminal 5 - Frontend:
```bash
cd frontend && npm start
```

The application will be available at:
- Frontend: http://localhost:3000
- User Service: http://localhost:3001
- Product Service: http://localhost:3002
- Cart Service: http://localhost:3003
- Order Service: http://localhost:3004

## 🎯 Features

### User Features
- **Authentication**: Register and login with JWT tokens
- **Product Browsing**: View products with search, filtering, and pagination
- **Shopping Cart**: Add, update, and remove items
- **Checkout Process**: Complete order placement with shipping and payment
- **Order Management**: View order history and track status
- **Profile Management**: Update personal information and addresses

### Admin Features (Future Enhancement)
- Product and category management
- Order status updates
- Inventory management
- User management

### Technical Features
- **Microservices Architecture**: Loosely coupled services
- **RESTful APIs**: Standard HTTP methods and status codes
- **Data Validation**: Input validation and error handling
- **Cross-Service Communication**: HTTP-based service interactions
- **Responsive Design**: Mobile-friendly user interface
- **Error Handling**: Comprehensive error management
- **Loading States**: User-friendly loading indicators

## 📁 Project Structure

```
ecommerce-microservices/
├── backend/
│   ├── user-service/
│   │   ├── models/
│   │   ├── routes/
│   │   ├── middleware/
│   │   ├── server.js
│   │   └── package.json
│   ├── product-service/
│   │   ├── models/
│   │   ├── routes/
│   │   ├── server.js
│   │   └── package.json
│   ├── cart-service/
│   │   ├── models/
│   │   ├── routes/
│   │   ├── server.js
│   │   └── package.json
│   └── order-service/
│       ├── models/
│       ├── routes/
│       ├── server.js
│       └── package.json
├── frontend/
│   ├── public/
│   ├── src/
│   │   ├── components/
│   │   ├── contexts/
│   │   ├── pages/
│   │   ├── services/
│   │   ├── App.js
│   │   └── index.js
│   └── package.json
├── package.json
└── README.md
```

## 🔧 API Testing

You can test the APIs using tools like Postman or curl:

```bash
# Health check for all services
curl http://localhost:3001/health
curl http://localhost:3002/health
curl http://localhost:3003/health
curl http://localhost:3004/health

# Register a new user
curl -X POST http://localhost:3001/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"firstName":"John","lastName":"Doe","email":"john@example.com","password":"password123"}'

# Get products
curl http://localhost:3002/api/products

# Get categories
curl http://localhost:3002/api/categories
```

## 🚀 Deployment

### Production Considerations

1. **Environment Variables**: Use proper environment variable management
2. **Database**: Use MongoDB Atlas or other managed database services
3. **Process Management**: Use PM2 or similar for process management
4. **Load Balancing**: Implement load balancing for high availability
5. **Monitoring**: Add logging and monitoring solutions
6. **Security**: Implement rate limiting, CORS, and other security measures

### Docker and AWS Deployment (Terraform + Terragrunt)

The 5 services are containerized and deployed to one EC2 instance. Full details are in
[DEPLOYMENT.md](DEPLOYMENT.md).

```bash
# 1. Build and push images (needs `docker login`)
export DOCKERHUB_USER=<your-user>
./scripts/build-push.sh --push

# 2. Provision the infrastructure and deploy the containers
cd infrastructure/terraform/environments/dev/us-east-1
export AWS_PROFILE=<profile> TF_VAR_dockerhub_user=$DOCKERHUB_USER
terragrunt apply            # prints frontend_url, public_ip, public_dns

# 3. Load sample products
node scripts/seed-products.js http://<public_ip>
```

Layout: `infrastructure/terraform/modules/app-stack` (VPC, subnet, security group, EC2 + user-data),
`infrastructure/terraform/environments/{env}/{region}/terragrunt.hcl` (per-environment `inputs`).

#### Run `docker ps` on the EC2 instance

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

#### Clean up

```bash
terragrunt destroy
```

## 📸 Deployment Walkthrough (Screenshots)

### 1. Dockerfiles, local images and Docker Hub
![Dockerfiles](docs/screenshots/DockerFilesList.png)
![Docker images](docs/screenshots/DockerImages.png)
![Docker Hub repositories](docs/screenshots/DockerHubRepos.png)

### 2. Terraform plan (7 resources)
![Plan 1](docs/screenshots/terragrunt-plan-1.png)
![Plan 2](docs/screenshots/terragrunt-plan-2.png)
![Plan 3](docs/screenshots/terragrunt-plan-3.png)
![Plan 4](docs/screenshots/terragrunt-plan-4.png)
![Plan 5](docs/screenshots/terragrunt-plan-5.png)
![Plan 6](docs/screenshots/terragrunt-plan-6.png)

### 3. Apply output, VPC and security group
![Terragrunt output](docs/screenshots/terragrunt-output.png)
![VPC](docs/screenshots/Vpc.png)
![EC2 networking and security group](docs/screenshots/Ec2NetworkSecurity.png)

### 4. EC2 with Docker and user-data
![EC2 user-data](docs/screenshots/Ec2UserData.png)
![user-data log](docs/screenshots/user-data-log.png)
![docker ps on EC2](docs/screenshots/DockerPs.png)

### 5. Public access and end-to-end flow
![Home page](docs/screenshots/AppHome.png)
![Products](docs/screenshots/ProductsPage.png)
![Add to cart](docs/screenshots/AddToCart.png)
![Cart](docs/screenshots/Cart.png)
![Order confirmation](docs/screenshots/OrderComfirmation.png)
![Order details](docs/screenshots/OrderDetails.png)

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## 📝 License

This project is licensed under the MIT License.

## 🆘 Support

For support and questions:
- Check the documentation
- Review API endpoints and expected payloads
- Ensure all services are running
- Verify database connections
- Check environment variables

## 🔮 Future Enhancements

- **API Gateway**: Centralized request routing and authentication
- **Docker Containerization**: Full containerization with docker-compose
- **Message Queues**: Async communication between services
- **Caching**: Redis caching for improved performance
- **Search Engine**: Elasticsearch for advanced product search
- **File Upload**: Image upload and management
- **Email Service**: Order confirmations and notifications
- **Admin Dashboard**: Administrative interface
- **Analytics**: Order and user analytics
- **Payment Integration**: Real payment gateway integration
