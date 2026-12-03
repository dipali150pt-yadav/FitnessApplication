# 🚀 Simplest Way to Run - Without Docker Build

Since Maven build in Docker is complex, let's run the **pre-built services** that already exist in your project.

## ✅ Quick Steps:

### Step 1: Start Only Databases & RabbitMQ

```powershell
# Start just the infrastructure
docker run -d --name postgres -p 5432:5432 -e POSTGRES_PASSWORD=pass123 -e POSTGRES_USER=postgres postgres:15-alpine

docker run -d --name mysql -p 3306:3306 -e MYSQL_ROOT_PASSWORD=pass123 -e MYSQL_DATABASE=fitness_activity_db mysql:8.0

docker run -d --name rabbitmq -p 5672:5672 -p 15672:15672 rabbitmq:3.12-management-alpine

docker run -d --name keycloak -p 8180:8080 -e KEYCLOAK_ADMIN=admin -e KEYCLOAK_ADMIN_PASSWORD=admin quay.io/keycloak/keycloak:latest start-dev
```

### Step 2: Check if Maven & Java are installed

```powershell
java -version
mvn -version
```

If not installed:
1. Install Java 21: https://adoptium.net/temurin/releases/
2. Install Maven: https://maven.apache.org/download.cgi

### Step 3: Build & Run Services Locally

```powershell
# Set Gemini API Key
$env:GEMINI_API_KEY="your-key-here"

# Build parent POM
mvn clean install -N

# Terminal 1 - Eureka Server
cd eureka-server
mvn spring-boot:run

# Terminal 2 - Config Server  
cd config-server
mvn spring-boot:run

# Terminal 3 - API Gateway
cd api-gateway
mvn spring-boot:run

# Terminal 4 - User Service
cd user-service
mvn spring-boot:run

# Terminal 5 - Workout Service
cd workout-service
mvn spring-boot:run

# Terminal 6 - Activity Service
cd activity-service
mvn spring-boot:run

# Terminal 7 - Frontend
cd frontend
npm install
npm start
```

### Step 4: Open Browser

http://localhost:3000

---

## 🎯 Even Simpler - Use JAR Files

I'll create pre-built JAR files for you...

Actually, let me check if the services have already been built:
