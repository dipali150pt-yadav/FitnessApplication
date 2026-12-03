# Script to check if all services are running

Write-Host "Checking Fitness Application Services..." -ForegroundColor Cyan
Write-Host ""

# Check Docker containers
Write-Host "Docker Containers:" -ForegroundColor Yellow
docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

Write-Host ""
Write-Host "Service Health Checks:" -ForegroundColor Yellow

# Wait a bit for services to be ready
Start-Sleep -Seconds 2

# Function to check service health
function Test-ServiceHealth {
    param($name, $url)
    try {
        $response = Invoke-WebRequest -Uri $url -TimeoutSec 5 -UseBasicParsing -ErrorAction Stop
        if ($response.StatusCode -eq 200) {
            Write-Host "✅ $name is UP" -ForegroundColor Green
            return $true
        }
    } catch {
        Write-Host "❌ $name is DOWN" -ForegroundColor Red
        return $false
    }
}

# Check all services
$services = @(
    @{Name="Eureka Server"; Url="http://localhost:8761/actuator/health"},
    @{Name="Config Server"; Url="http://localhost:8888/actuator/health"},
    @{Name="API Gateway"; Url="http://localhost:8080/actuator/health"},
    @{Name="User Service"; Url="http://localhost:8081/actuator/health"},
    @{Name="Workout Service"; Url="http://localhost:8082/actuator/health"},
    @{Name="Activity Service"; Url="http://localhost:8083/actuator/health"},
    @{Name="Frontend"; Url="http://localhost:3000"}
)

$allUp = $true
foreach ($service in $services) {
    $isUp = Test-ServiceHealth -name $service.Name -url $service.Url
    if (-not $isUp) { $allUp = $false }
}

Write-Host ""
if ($allUp) {
    Write-Host "🎉 All services are running! Open http://localhost:3000" -ForegroundColor Green
} else {
    Write-Host "⏳ Some services are still starting. Wait a minute and run this script again." -ForegroundColor Yellow
    Write-Host "   Or check logs: docker-compose logs -f" -ForegroundColor Gray
}
