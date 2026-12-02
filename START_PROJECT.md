# 🚀 Quick Start Guide - Fitness Application

## Prerequisites Installation

### 1. Install Java 21
Download and install from: https://adoptium.net/temurin/releases/
```bash
java -version  # Should show version 21
```

### 2. Install Maven
Download from: https://maven.apache.org/download.cgi
```bash
mvn -version  # Should show Maven 3.8+
```

### 3. Install Docker Desktop
Download from: https://www.docker.com/products/docker-desktop/
```bash
docker --version
docker-compose --version
```

### 4. Install Node.js (for frontend)
Download from: https://nodejs.org/ (LTS version)
```bash
node --version  # Should show v18+
npm --version
```

### 5. Get Google Gemini API Key
1. Go to: https://makersuite.google.com/app/apikey
2. Click "Create API Key"
3. Copy the key

---

## 🎯 Option 1: Run with Docker (Easiest - Recommended)

### Step 1: Create .env file
```bash
# Copy the example file
cp .env.example .env

# Edit .env and add your Gemini API key
# GEMINI_API_KEY=your_actual_api_key_here
```

### Step 2: Build and Start All Services
```bash
# Build all services (first time only, takes 10-15 minutes)
docker-compose build

# Start all services
docker-compose up -d

# Check if services are running
docker-compose ps
```

### Step 3: Wait for Services to Start
```bash
# Monitor logs
docker-compose logs -f

# Wait until you see "Started [ServiceName]Application" for each service
# This may take 2-3 minutes
```

### Step 4: Access the Application

- **Frontend**: http://localhost:3000
- **API Gateway**: http://localhost:8080
- **Eureka Dashboard**: http://localhost:8761
- **RabbitMQ Management**: http://localhost:15672 (guest/guest)
- **Keycloak Admin**: http://localhost:8180 (admin/admin)

### Step 5: Test the Application

1. Open http://localhost:3000
2. Click "Register" and create an account
3. Go to "AI Workouts" and get a recommendation
4. Log activities in "Activities" section
5. View your stats in "Dashboard"

### Stop the Application
```bash
docker-compose down

# To remove volumes (database data)
docker-compose down -v
```

---

## 🛠️ Option 2: Run Locally (For Development)

### Step 1: Start Infrastructure Services

```bash
# Start databases and RabbitMQ
docker-compose up -d postgres mysql rabbitmq keycloak

# Wait for services to be healthy (30 seconds)
```

### Step 2: Set Environment Variable
```bash
# Windows PowerShell
$env:GEMINI_API_KEY="your_gemini_api_key_here"

# Windows CMD
set GEMINI_API_KEY=your_gemini_api_key_here

# Mac/Linux
export GEMINI_API_KEY="your_gemini_api_key_here"
```

### Step 3: Start Services in Order

**Terminal 1 - Eureka Server:**
```bash
cd eureka-server
mvn spring-boot:run
```
Wait until you see "Started EurekaServerApplication" (30 seconds)

**Terminal 2 - Config Server:**
```bash
cd config-server
mvn spring-boot:run
```
Wait until started (30 seconds)

**Terminal 3 - API Gateway:**
```bash
cd api-gateway
mvn spring-boot:run
```
Wait until started (30 seconds)

**Terminal 4 - User Service:**
```bash
cd user-service
mvn spring-boot:run
```

**Terminal 5 - Workout Service:**
```bash
cd workout-service
mvn spring-boot:run
```

**Terminal 6 - Activity Service:**
```bash
cd activity-service
mvn spring-boot:run
```

### Step 4: Start Frontend

**Terminal 7 - React Frontend:**
```bash
cd frontend
npm install
npm start
```

The application will open at http://localhost:3000

---

## 🧪 Testing the Application

### Test User Service
```bash
# Register a new user
curl -X POST http://localhost:8080/api/users/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@fitness.com",
    "password": "password123",
    "firstName": "John",
    "lastName": "Doe",
    "age": 30,
    "weight": 75,
    "height": 175,
    "gender": "MALE",
    "fitnessLevel": "BEGINNER",
    "fitnessGoal": "Lose weight and build muscle"
  }'
```

### Test Workout Recommendations (AI)
```bash
# Get AI workout recommendation
curl -X POST http://localhost:8080/api/workouts/recommend \
  -H "Content-Type: application/json" \
  -d '{
    "userId": "USER_ID_FROM_REGISTRATION",
    "durationMinutes": 30,
    "preferredWorkoutType": "MIXED",
    "difficulty": "BEGINNER"
  }'
```

### Test Activity Logging
```bash
# Log an activity
curl -X POST http://localhost:8080/api/activities \
  -H "Content-Type: application/json" \
  -d '{
    "userId": "USER_ID_FROM_REGISTRATION",
    "name": "Morning Run",
    "activityType": "RUNNING",
    "durationMinutes": 30,
    "intensity": "MODERATE",
    "activityDate": "2024-01-15T07:00:00"
  }'
```

### Get Activity Statistics
```bash
# Get user stats
curl http://localhost:8080/api/activities/user/USER_ID/stats
```

---

## 📊 Service Health Checks

### Check All Services
```bash
# Eureka (Service Registry)
curl http://localhost:8761/actuator/health

# Config Server
curl http://localhost:8888/actuator/health

# API Gateway
curl http://localhost:8080/actuator/health

# User Service
curl http://localhost:8081/actuator/health

# Workout Service
curl http://localhost:8082/actuator/health

# Activity Service
curl http://localhost:8083/actuator/health
```

---

## 🐛 Troubleshooting

### Services Not Starting

**Issue**: Port already in use
```bash
# Windows - Find and kill process on port 8080
netstat -ano | findstr :8080
taskkill /PID <PID> /F

# Mac/Linux
lsof -ti:8080 | xargs kill -9
```

**Issue**: Database connection failed
```bash
# Check if PostgreSQL is running
docker ps | grep postgres

# Check logs
docker logs fitness-postgres

# Restart database
docker-compose restart postgres
```

**Issue**: Maven build fails
```bash
# Clean and rebuild
mvn clean install -DskipTests

# If still fails, delete .m2 cache
rm -rf ~/.m2/repository/*
```

### Docker Issues

**Issue**: Out of memory
```bash
# Increase Docker memory in Docker Desktop Settings
# Recommended: 8GB RAM, 4 CPUs
```

**Issue**: Services keep restarting
```bash
# Check logs for specific service
docker logs fitness-user-service

# Check all logs
docker-compose logs

# Restart specific service
docker-compose restart user-service
```

### Frontend Issues

**Issue**: API calls fail (CORS)
```bash
# Check if API Gateway is running on port 8080
curl http://localhost:8080/actuator/health

# Check browser console for CORS errors
# Verify .env or proxy settings in package.json
```

**Issue**: npm install fails
```bash
# Clear npm cache
npm cache clean --force

# Delete node_modules and reinstall
rm -rf node_modules package-lock.json
npm install
```

### Gemini API Issues

**Issue**: AI recommendations return default workout
```bash
# Verify API key is set
echo $GEMINI_API_KEY  # Should show your key

# Check workout service logs
docker logs fitness-workout-service | grep -i gemini

# Test API key manually
curl "https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent?key=YOUR_KEY" \
  -H "Content-Type: application/json" \
  -d '{"contents":[{"parts":[{"text":"Hello"}]}]}'
```

---

## 📈 Performance Tips

1. **First Startup**: Takes 10-15 minutes to download dependencies
2. **Subsequent Starts**: 2-3 minutes
3. **Development**: Use local mode (Option 2) for faster iteration
4. **Production**: Use Docker (Option 1) for consistency

---

## 🔄 Development Workflow

### Make Changes to a Service
```bash
# 1. Stop the service
docker-compose stop user-service

# 2. Make code changes

# 3. Rebuild and restart
docker-compose build user-service
docker-compose up -d user-service

# 4. Check logs
docker-compose logs -f user-service
```

### Database Management
```bash
# Access PostgreSQL
docker exec -it fitness-postgres psql -U postgres -d fitness_user_db

# Access MySQL
docker exec -it fitness-mysql mysql -u root -p
# Password: pass123

# Backup databases
docker exec fitness-postgres pg_dump -U postgres fitness_user_db > user_backup.sql
docker exec fitness-mysql mysqldump -u root -ppass123 fitness_activity_db > activity_backup.sql
```

---

## 🎓 Next Steps

1. ✅ **Set up Keycloak** (optional): See `KEYCLOAK_SETUP.md`
2. ✅ **Add more workouts**: Create custom workout plans
3. ✅ **Track progress**: Log daily activities
4. ✅ **Monitor services**: Use Eureka dashboard
5. ✅ **Check messages**: View RabbitMQ management UI

---

## 📚 Additional Resources

- **API Documentation**: Check each service's `/actuator` endpoints
- **Eureka Dashboard**: Monitor service health and registration
- **RabbitMQ Management**: View message queues and exchanges
- **Docker Logs**: `docker-compose logs [service-name]`

---

## 🆘 Getting Help

If you encounter issues:

1. Check service logs: `docker-compose logs [service-name]`
2. Verify all services are running: `docker-compose ps`
3. Check database connections
4. Verify environment variables
5. Review troubleshooting section above

---

## 🎉 You're All Set!

Your fitness application should now be running. Open http://localhost:3000 and start your fitness journey!
