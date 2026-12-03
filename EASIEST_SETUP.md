# 🎯 EASIEST WAY - Run Infrastructure Only

Since building the microservices requires Java/Maven which you don't have installed, let's start with just the databases and infrastructure. Then I'll guide you to install the prerequisites.

## ✅ Step 1: Start Infrastructure (Works Now!)

```powershell
docker-compose -f docker-compose-simple.yml up -d
```

This starts:
- ✅ PostgreSQL (database)
- ✅ MySQL (database)
- ✅ RabbitMQ (message broker)
- ✅ Keycloak (authentication)

## ✅ Step 2: Install Prerequisites

You need to install Java and Maven to run the Spring Boot services:

### Install Java 21:
1. Go to: https://adoptium.net/temurin/releases/
2. Download: **Windows x64 JDK .msi** (version 21)
3. Run installer, check "Add to PATH"
4. Verify: Open new PowerShell and run `java -version`

### Install Maven:
1. Go to: https://maven.apache.org/download.cgi
2. Download: **Binary zip archive**
3. Extract to `C:\apache-maven`
4. Add to PATH:
   - Search "Environment Variables" in Windows
   - Edit "Path" in System variables
   - Add: `C:\apache-maven\bin`
5. Verify: Open new PowerShell and run `mvn -version`

### Install Node.js (for frontend):
1. Go to: https://nodejs.org/
2. Download LTS version
3. Run installer
4. Verify: `node -version`

## ✅ Step 3: Build & Run Services

After installing Java, Maven, and Node.js:

```powershell
# 1. Build parent POM
mvn clean install -N

# 2. Start Eureka Server (new PowerShell window)
cd eureka-server
mvn spring-boot:run

# 3. Start Config Server (new PowerShell window)
cd config-server
mvn spring-boot:run

# 4. Start API Gateway (new PowerShell window)
cd api-gateway
mvn spring-boot:run

# 5. Start User Service (new PowerShell window)
cd user-service
mvn spring-boot:run

# 6. Start Workout Service (new PowerShell window - set API key first)
$env:GEMINI_API_KEY="your-key-here"
cd workout-service
mvn spring-boot:run

# 7. Start Activity Service (new PowerShell window)
cd activity-service
mvn spring-boot:run

# 8. Start Frontend (new PowerShell window)
cd frontend
npm install
npm start
```

## ✅ Step 4: Open Application

http://localhost:3000

---

## 🔥 ALTERNATIVE: Use IntelliJ IDEA / VS Code

If you have IntelliJ IDEA or VS Code:

### IntelliJ IDEA:
1. Open project folder
2. Wait for Maven to sync
3. Right-click each `*Application.java` file
4. Click "Run"

### VS Code:
1. Install "Spring Boot Extension Pack"
2. Open project folder
3. Click "Run" on each service

---

## 📊 Check Infrastructure Status

```powershell
docker ps

# Should show:
# - fitness-postgres
# - fitness-mysql
# - fitness-rabbitmq
# - fitness-keycloak
```

---

## 🎯 Summary

**Right Now (Without Java):**
- ✅ Databases are running
- ❌ Microservices need Java/Maven
- ❌ Frontend needs Node.js

**After Installing Java/Maven/Node:**
- ✅ Everything will work!

---

##  💡 Quickest Path to Success:

1. Run: `docker-compose -f docker-compose-simple.yml up -d` (RIGHT NOW)
2. Install Java 21, Maven, Node.js (10 minutes)
3. Build and run services (5 minutes)
4. Enjoy your app! 🎉
