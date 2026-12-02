# 🚀 Deployment Guide - Fitness Application

This guide covers multiple deployment options for the Fitness Application.

---

## 📋 Table of Contents

1. [Cloud Deployment Options](#cloud-deployment-options)
2. [AWS Deployment](#aws-deployment)
3. [Azure Deployment](#azure-deployment)
4. [Google Cloud Platform](#gcp-deployment)
5. [Kubernetes Deployment](#kubernetes-deployment)
6. [Docker Swarm](#docker-swarm)
7. [Heroku Deployment](#heroku-deployment)

---

## 🌐 Cloud Deployment Options

### Option 1: AWS (Recommended for Production)
- **ECS/EKS**: Container orchestration
- **RDS**: Managed PostgreSQL and MySQL
- **Amazon MQ**: Managed RabbitMQ
- **Route 53**: DNS management
- **CloudFront**: CDN for frontend
- **Cost**: ~$200-500/month

### Option 2: Azure
- **AKS**: Azure Kubernetes Service
- **Azure Database**: Managed databases
- **Azure Service Bus**: Alternative to RabbitMQ
- **Cost**: ~$200-500/month

### Option 3: Google Cloud Platform
- **GKE**: Google Kubernetes Engine
- **Cloud SQL**: Managed databases
- **Cloud Pub/Sub**: Messaging
- **Cost**: ~$200-500/month

### Option 4: DigitalOcean (Budget-Friendly)
- **Kubernetes**: Managed Kubernetes
- **Managed Databases**: PostgreSQL, MySQL
- **Cost**: ~$50-150/month

---

## 🔥 AWS Deployment (Detailed Guide)

### Prerequisites
```bash
# Install AWS CLI
# Windows: https://aws.amazon.com/cli/
# Mac: brew install awscli
# Linux: sudo apt install awscli

# Configure AWS CLI
aws configure
# Enter: Access Key ID, Secret Access Key, Region (us-east-1), Format (json)

# Install eksctl (for EKS)
# Windows: choco install eksctl
# Mac: brew install eksctl
# Linux: curl --silent --location "https://github.com/weaveworks/eksctl/releases/latest/download/eksctl_$(uname -s)_amd64.tar.gz" | tar xz -C /tmp
```

### Step 1: Create ECR Repositories
```bash
# Create repositories for each service
aws ecr create-repository --repository-name fitness/eureka-server --region us-east-1
aws ecr create-repository --repository-name fitness/config-server --region us-east-1
aws ecr create-repository --repository-name fitness/api-gateway --region us-east-1
aws ecr create-repository --repository-name fitness/user-service --region us-east-1
aws ecr create-repository --repository-name fitness/workout-service --region us-east-1
aws ecr create-repository --repository-name fitness/activity-service --region us-east-1
aws ecr create-repository --repository-name fitness/frontend --region us-east-1
```

### Step 2: Build and Push Docker Images
```bash
# Login to ECR
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com

# Build and tag images
docker-compose build

# Tag images
docker tag eureka-server:latest YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/fitness/eureka-server:latest
docker tag config-server:latest YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/fitness/config-server:latest
docker tag api-gateway:latest YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/fitness/api-gateway:latest
docker tag user-service:latest YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/fitness/user-service:latest
docker tag workout-service:latest YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/fitness/workout-service:latest
docker tag activity-service:latest YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/fitness/activity-service:latest
docker tag frontend:latest YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/fitness/frontend:latest

# Push images
docker push YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/fitness/eureka-server:latest
docker push YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/fitness/config-server:latest
docker push YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/fitness/api-gateway:latest
docker push YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/fitness/user-service:latest
docker push YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/fitness/workout-service:latest
docker push YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/fitness/activity-service:latest
docker push YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/fitness/frontend:latest
```

### Step 3: Create RDS Databases
```bash
# Create PostgreSQL instance
aws rds create-db-instance \
  --db-instance-identifier fitness-postgres \
  --db-instance-class db.t3.micro \
  --engine postgres \
  --engine-version 15.3 \
  --master-username postgres \
  --master-user-password YourSecurePassword123 \
  --allocated-storage 20 \
  --vpc-security-group-ids sg-xxxxx \
  --publicly-accessible

# Create MySQL instance
aws rds create-db-instance \
  --db-instance-identifier fitness-mysql \
  --db-instance-class db.t3.micro \
  --engine mysql \
  --engine-version 8.0 \
  --master-username admin \
  --master-user-password YourSecurePassword123 \
  --allocated-storage 20 \
  --vpc-security-group-ids sg-xxxxx \
  --publicly-accessible
```

### Step 4: Create Amazon MQ (RabbitMQ)
```bash
# Create RabbitMQ broker
aws mq create-broker \
  --broker-name fitness-rabbitmq \
  --engine-type RABBITMQ \
  --engine-version 3.11 \
  --host-instance-type mq.t3.micro \
  --deployment-mode SINGLE_INSTANCE \
  --users Username=admin,Password=YourSecurePassword123 \
  --publicly-accessible
```

### Step 5: Create EKS Cluster
```bash
# Create EKS cluster (takes 15-20 minutes)
eksctl create cluster \
  --name fitness-cluster \
  --region us-east-1 \
  --nodegroup-name fitness-nodes \
  --node-type t3.medium \
  --nodes 3 \
  --nodes-min 2 \
  --nodes-max 4 \
  --managed

# Update kubeconfig
aws eks update-kubeconfig --region us-east-1 --name fitness-cluster
```

### Step 6: Deploy to Kubernetes
```bash
# Create namespace
kubectl create namespace fitness-app

# Create secrets
kubectl create secret generic fitness-secrets \
  --from-literal=GEMINI_API_KEY=your-api-key \
  --from-literal=POSTGRES_PASSWORD=YourSecurePassword123 \
  --from-literal=MYSQL_ROOT_PASSWORD=YourSecurePassword123 \
  --from-literal=RABBITMQ_PASSWORD=YourSecurePassword123 \
  -n fitness-app

# Apply Kubernetes manifests
kubectl apply -f k8s/ -n fitness-app

# Check deployment status
kubectl get pods -n fitness-app
kubectl get services -n fitness-app
```

### Step 7: Setup Load Balancer
```bash
# Install NGINX Ingress Controller
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.8.1/deploy/static/provider/aws/deploy.yaml

# Apply ingress
kubectl apply -f k8s/ingress.yaml
```

### Step 8: Configure DNS
```bash
# Get Load Balancer URL
kubectl get ingress -n fitness-app

# Create Route 53 record pointing to Load Balancer
aws route53 change-resource-record-sets \
  --hosted-zone-id YOUR_ZONE_ID \
  --change-batch file://dns-record.json
```

---

## ☁️ Azure Deployment

### Step 1: Create AKS Cluster
```bash
# Login to Azure
az login

# Create resource group
az group create --name fitness-rg --location eastus

# Create AKS cluster
az aks create \
  --resource-group fitness-rg \
  --name fitness-aks \
  --node-count 3 \
  --enable-addons monitoring \
  --generate-ssh-keys

# Get credentials
az aks get-credentials --resource-group fitness-rg --name fitness-aks
```

### Step 2: Create Azure Databases
```bash
# PostgreSQL
az postgres flexible-server create \
  --resource-group fitness-rg \
  --name fitness-postgres \
  --location eastus \
  --admin-user postgres \
  --admin-password YourPassword123 \
  --sku-name Standard_B1ms \
  --version 15

# MySQL
az mysql flexible-server create \
  --resource-group fitness-rg \
  --name fitness-mysql \
  --location eastus \
  --admin-user admin \
  --admin-password YourPassword123 \
  --sku-name Standard_B1ms \
  --version 8.0
```

### Step 3: Deploy Services
```bash
# Same as AWS Step 6
kubectl apply -f k8s/ -n fitness-app
```

---

## 🌍 Google Cloud Platform Deployment

### Step 1: Create GKE Cluster
```bash
# Login
gcloud auth login

# Set project
gcloud config set project YOUR_PROJECT_ID

# Create GKE cluster
gcloud container clusters create fitness-cluster \
  --zone us-central1-a \
  --num-nodes 3 \
  --machine-type n1-standard-2

# Get credentials
gcloud container clusters get-credentials fitness-cluster --zone us-central1-a
```

### Step 2: Create Cloud SQL Instances
```bash
# PostgreSQL
gcloud sql instances create fitness-postgres \
  --database-version=POSTGRES_15 \
  --tier=db-f1-micro \
  --region=us-central1

# MySQL
gcloud sql instances create fitness-mysql \
  --database-version=MYSQL_8_0 \
  --tier=db-f1-micro \
  --region=us-central1
```

---

## 🐳 Simple Docker Deployment (VPS)

For deployment on a simple VPS (DigitalOcean, Linode, Vultr):

### Step 1: Provision VPS
- **Specs**: 8GB RAM, 4 vCPUs, 160GB Storage
- **OS**: Ubuntu 22.04 LTS

### Step 2: Install Docker
```bash
# SSH into VPS
ssh root@your-server-ip

# Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sh get-docker.sh

# Install Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose
```

### Step 3: Deploy Application
```bash
# Clone repository
git clone https://github.com/YOUR_USERNAME/fitness-application.git
cd fitness-application

# Create .env file
nano .env
# Add: GEMINI_API_KEY=your_key

# Start services
docker-compose up -d

# Check status
docker-compose ps
```

### Step 4: Setup NGINX Reverse Proxy
```bash
# Install NGINX
sudo apt update
sudo apt install nginx

# Configure NGINX
sudo nano /etc/nginx/sites-available/fitness

# Add configuration:
server {
    listen 80;
    server_name yourdomain.com;

    location /api {
        proxy_pass http://localhost:8080;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }

    location / {
        proxy_pass http://localhost:3000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}

# Enable site
sudo ln -s /etc/nginx/sites-available/fitness /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl restart nginx
```

### Step 5: Setup SSL with Let's Encrypt
```bash
# Install Certbot
sudo apt install certbot python3-certbot-nginx

# Get certificate
sudo certbot --nginx -d yourdomain.com

# Auto-renewal is configured automatically
```

---

## 🔒 Security Best Practices

### 1. Environment Variables
- Never commit secrets to Git
- Use secrets management (AWS Secrets Manager, Azure Key Vault)
- Rotate credentials regularly

### 2. Network Security
- Use private subnets for databases
- Configure security groups/firewalls
- Enable VPC peering for microservices

### 3. Database Security
- Enable SSL/TLS connections
- Use strong passwords
- Regular backups
- Enable encryption at rest

### 4. Application Security
- Enable HTTPS only
- Implement rate limiting
- Use API authentication (Keycloak)
- Regular security updates

---

## 📊 Monitoring & Logging

### Setup Prometheus & Grafana
```bash
# Install Prometheus
kubectl apply -f https://raw.githubusercontent.com/prometheus-operator/prometheus-operator/main/bundle.yaml

# Install Grafana
kubectl apply -f grafana-deployment.yaml
```

### Setup ELK Stack (Elasticsearch, Logstash, Kibana)
```bash
# Add to docker-compose.yml for simple deployments
# Or use managed services: AWS OpenSearch, Azure Monitor
```

---

## 🔄 CI/CD Pipeline

### GitHub Actions Example
```yaml
# .github/workflows/deploy.yml
name: Deploy to Production

on:
  push:
    branches: [ main ]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
    - uses: actions/checkout@v3
    
    - name: Configure AWS credentials
      uses: aws-actions/configure-aws-credentials@v2
      with:
        aws-access-key-id: ${{ secrets.AWS_ACCESS_KEY_ID }}
        aws-secret-access-key: ${{ secrets.AWS_SECRET_ACCESS_KEY }}
        aws-region: us-east-1
    
    - name: Login to Amazon ECR
      id: login-ecr
      uses: aws-actions/amazon-ecr-login@v1
    
    - name: Build and push images
      run: |
        docker-compose build
        docker-compose push
    
    - name: Deploy to EKS
      run: |
        aws eks update-kubeconfig --region us-east-1 --name fitness-cluster
        kubectl apply -f k8s/ -n fitness-app
        kubectl rollout restart deployment -n fitness-app
```

---

## 💰 Cost Optimization

### AWS Cost Estimates
- **EKS Cluster**: $73/month (control plane)
- **EC2 Instances (3x t3.medium)**: ~$90/month
- **RDS PostgreSQL (db.t3.micro)**: ~$15/month
- **RDS MySQL (db.t3.micro)**: ~$15/month
- **Amazon MQ (mq.t3.micro)**: ~$36/month
- **Load Balancer**: ~$20/month
- **Data Transfer**: ~$10/month
- **Total**: ~$260/month

### Cost Reduction Tips
1. Use reserved instances (save 30-50%)
2. Auto-scaling for variable load
3. Use spot instances for non-critical workloads
4. Optimize database instance sizes
5. Enable CloudFront caching

---

## 🧪 Testing Deployment

```bash
# Check all pods are running
kubectl get pods -n fitness-app

# Test API Gateway
curl https://yourdomain.com/api/actuator/health

# Check service discovery
curl https://yourdomain.com/api/users

# Monitor logs
kubectl logs -f deployment/api-gateway -n fitness-app
```

---

## 🆘 Troubleshooting

### Pods Not Starting
```bash
kubectl describe pod POD_NAME -n fitness-app
kubectl logs POD_NAME -n fitness-app
```

### Database Connection Issues
```bash
# Test connection from pod
kubectl exec -it POD_NAME -n fitness-app -- /bin/sh
curl postgres-service:5432
```

### High Memory Usage
```bash
# Check resource usage
kubectl top pods -n fitness-app
kubectl top nodes
```

---

## 📋 Deployment Checklist

- [ ] Choose cloud provider
- [ ] Create accounts and configure CLI
- [ ] Build and push Docker images
- [ ] Create managed databases
- [ ] Setup message broker
- [ ] Deploy Kubernetes cluster
- [ ] Apply configurations and secrets
- [ ] Deploy microservices
- [ ] Configure ingress/load balancer
- [ ] Setup DNS
- [ ] Enable SSL/HTTPS
- [ ] Configure monitoring
- [ ] Setup CI/CD pipeline
- [ ] Test all endpoints
- [ ] Enable backups
- [ ] Document runbooks

---

## 🎉 Deployment Complete!

Your fitness application is now running in production. Monitor the health dashboard and set up alerts for critical metrics.
