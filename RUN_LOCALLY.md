# 🚀 Run Fitness Application on Localhost

## Quick Start (Easiest Way - Using Docker)

### Prerequisites Check

Before starting, make sure you have installed:

#### 1. **Docker Desktop**
```bash
# Check if Docker is installed
docker --version
docker-compose --version
```

If not installed:
- Download from: https://www.docker.com/products/docker-desktop/
- Install and start Docker Desktop
- Wait for Docker Desktop to show "Running" status

#### 2. **Get Google Gemini API Key** (for AI Workout Recommendations)
1. Go to: https://makersuite.google.com/app/apikey
2. Click "Create API Key"
3. Copy the key (you'll need it in next step)

---

## 🎯 Step-by-Step Instructions

### Step 1: Create .env File

```bash
# Copy the example file
copy .env.example .env
```

Now edit the `.env` file and add your Gemini API key:
```env
GEMINI_API_KEY=your_actual_gemini_api_key_here
POSTGRES_PASSWORD=pass123
MYSQL_ROOT_PASSWORD=pass123
RABBITMQ_PASSWORD=guest
```

### Step 2: Start All Services with Docker

```bash
# Build and start all services (first time takes 10-15 minutes)
docker-compose up -d
```

This will start:
- ✅ PostgreSQL (database for users & workouts)
- ✅ MySQL (database for activities)
- ✅ RabbitMQ (message broker)
- ✅ Keycloak (authentication - optional)
- ✅ Eureka Server (service discovery)
- ✅ Config Server (configuration)
- ✅ API Gateway (routing)
- ✅ User Service
- ✅ Workout Service (with AI)
- ✅ Activity Service
- ✅ React Frontend

### Step 3: Monitor Services Starting

```bash
# Watch the logs (wait until all services say "Started")
docker-compose logs -f
```

Look for messages like:
- "Started EurekaServerApplication"
- "Started ConfigServerApplication"
- "Started ApiGatewayApplication"
- "Started UserServiceApplication"
- "Started WorkoutServiceApplication"
- "Started ActivityServiceApplication"

**This takes about 2-3 minutes**

Press `Ctrl+C` to stop watching logs.

### Step 4: Check Service Status

```bash
# Check if all containers are running
docker-compose ps
```

You should see all services with status "Up" or "Up (healthy)"

### Step 5: Open the Application

🎉 **Open your browser and go to:**

**Frontend Application:** http://localhost:3000

**Other URLs:**
- API Gateway: http://localhost:8080
- Eureka Dashboard: http://localhost:8761
- RabbitMQ Management: http://localhost:15672 (login: guest/guest)
- Keycloak Admin: http://localhost:8180 (login: admin/admin)

---

## 🧪 Test the Application

### 1. Register a User
1. Open http://localhost:3000
2. Click "Register"
3. Fill in the form:
   - Email: test@fitness.com
   - Password: password123
   - First Name: John
   - Last Name: Doe
   - Age: 30
   - Weight: 75 kg
   - Height: 175 cm
   - Gender: Male
   - Fitness Level: Beginner
   - Fitness Goal: "Build muscle and lose weight"
4. Click "Register"

### 2. Get AI Workout Recommendation
1. Click "AI Workouts" in navigation
2. Set duration: 30 minutes
3. Choose workout type: Mixed
4. Click "Get AI Recommendation"
5. Wait 2-5 seconds for AI to generate personalized workout

### 3. Log an Activity
1. Click "Activities" in navigation
2. Click "Log New Activity"
3. Fill in:
   - Name: Morning Run
   - Type: Running
   - Duration: 30 minutes
   - Intensity: Moderate
   - Date/Time: (select current time)
4. Click "Log Activity"
5. See your activity in the list with calculated calories!

### 4. View Dashboard
1. Click "Dashboard" in navigation
2. See your statistics:
   - Total activities
   - Total calories burned
   - Total duration
   - Total distance
   - Average stats

---

## 🛑 Stop the Application

```bash
# Stop all services
docker-compose down

# Stop and remove all data (databases will be cleared)
docker-compose down -v
```

---

## 🔧 Troubleshooting

### Problem: Docker Desktop not running
**Solution:**
- Open Docker Desktop application
- Wait for it to show "Running"
- Try the docker-compose command again

### Problem: Port already in use (e.g., 8080, 3000, 5432)
**Solution:**
```bash
# Windows - Find what's using the port
netstat -ano | findstr :8080

# Kill the process (replace PID with actual number)
taskkill /PID <PID> /F
```

### Problem: Services keep restarting
**Solution:**
```bash
# Check logs for specific service
docker logs fitness-user-service

# Check all logs
docker-compose logs

# Restart a specific service
docker-compose restart user-service
```

### Problem: "Cannot connect to database"
**Solution:**
```bash
# Check if PostgreSQL is running
docker ps | findstr postgres

# Restart database
docker-compose restart postgres

# Wait 30 seconds and try again
```

### Problem: AI Workout returns default workout (not personalized)
**Solution:**
- Check your `.env` file has the correct Gemini API key
- Restart workout service:
```bash
docker-compose restart workout-service
```

### Problem: Frontend shows "Cannot connect to API"
**Solution:**
```bash
# Check if API Gateway is running
docker ps | findstr gateway

# Check API Gateway health
curl http://localhost:8080/actuator/health

# Restart API Gateway
docker-compose restart api-gateway
```

---

## 📊 Service Health Checks

Check if all services are healthy:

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

All should return: `{"status":"UP"}`

---

## 🧪 Test API Directly (Optional)

### Register User via API
```bash
curl -X POST http://localhost:8080/api/users/register \
  -H "Content-Type: application/json" \
  -d "{\"email\":\"api-test@fitness.com\",\"password\":\"password123\",\"firstName\":\"API\",\"lastName\":\"Test\",\"age\":25,\"weight\":70,\"height\":170,\"gender\":\"MALE\",\"fitnessLevel\":\"BEGINNER\",\"fitnessGoal\":\"Get fit\"}"
```

### Get AI Workout Recommendation
```bash
# Replace USER_ID with the ID from registration response
curl -X POST http://localhost:8080/api/workouts/recommend \
  -H "Content-Type: application/json" \
  -d "{\"userId\":\"USER_ID\",\"durationMinutes\":30,\"preferredWorkoutType\":\"MIXED\",\"difficulty\":\"BEGINNER\"}"
```

### Log Activity
```bash
curl -X POST http://localhost:8080/api/activities \
  -H "Content-Type: application/json" \
  -d "{\"userId\":\"USER_ID\",\"name\":\"Morning Run\",\"activityType\":\"RUNNING\",\"durationMinutes\":30,\"intensity\":\"MODERATE\",\"activityDate\":\"2024-01-15T07:00:00\"}"
```

---

## 📁 View Service Logs

```bash
# View logs for a specific service
docker logs fitness-user-service -f
docker logs fitness-workout-service -f
docker logs fitness-activity-service -f

# View all logs
docker-compose logs -f

# View last 100 lines
docker-compose logs --tail=100
```

---

## 🔄 Restart Individual Service

If a service is not working:

```bash
# Stop the service
docker-compose stop user-service

# Start the service
docker-compose start user-service

# Or restart in one command
docker-compose restart user-service
```

---

## 💡 Tips

1. **First startup is slow** (10-15 minutes) - Docker needs to download images and build services
2. **Subsequent startups are fast** (1-2 minutes)
3. **Services start in order** - infrastructure first, then business services
4. **Use Eureka Dashboard** (http://localhost:8761) to see which services are registered
5. **Check RabbitMQ** (http://localhost:15672) to see activity events being published

---

## ✅ Success Checklist

- [ ] Docker Desktop is running
- [ ] `.env` file exists with Gemini API key
- [ ] All containers are running (`docker-compose ps`)
- [ ] Eureka dashboard shows all services (http://localhost:8761)
- [ ] Frontend loads at http://localhost:3000
- [ ] Can register a user
- [ ] Can get AI workout recommendation
- [ ] Can log an activity
- [ ] Dashboard shows statistics

---

## 🎉 You're All Set!

Your fitness application is now running on localhost!

**Next Steps:**
1. Play around with the application
2. Try different workout types
3. Log various activities
4. Watch your stats grow
5. Check out the AI recommendations with different parameters

**Need Help?**
- Check the logs: `docker-compose logs -f`
- Restart services: `docker-compose restart`
- Stop everything: `docker-compose down`

Enjoy your AI-powered fitness platform! 💪🏃‍♂️🚴‍♀️
