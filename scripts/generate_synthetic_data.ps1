# Script to generate synthetic pilot data for development testing
# This script runs the generate_pilot_dataset.py tool through the docker API container

param(
    [string]$Seed = "42",
    [switch]$Help
)

if ($Help) {
    Write-Host "Generate Synthetic Pilot Data Script"
    Write-Host "===================================="
    Write-Host ""
    Write-Host "This script generates synthetic data for testing the SmartMatch platform."
    Write-Host "It runs through the docker API container to ensure all dependencies are available."
    Write-Host ""
    Write-Host "Usage:"
    Write-Host "  .\scripts\generate_synthetic_data.ps1 [options]"
    Write-Host ""
    Write-Host "Options:"
    Write-Host "  -Seed <string>    Random seed for reproducible data generation (default: '42')"
    Write-Host "  -Help             Show this help message"
    Write-Host ""
    Write-Host "Example:"
    Write-Host "  .\scripts\generate_synthetic_data.ps1"
    Write-Host "  .\scripts\generate_synthetic_data.ps1 -Seed '123'"
    Write-Host ""
    Write-Host "What it generates:"
    Write-Host "  - Synthetic professionals (speakers/hosts)"
    Write-Host "  - Synthetic students"
    Write-Host "  - Synthetic events and speaker requests"
    Write-Host "  - Match runs with scoring"
    Write-Host "  - Review items and decisions"
    Write-Host "  - Pipeline records (Matched -> Contacted -> Confirmed -> Attended)"
    Write-Host "  - Attendance records and point balances"
    Write-Host ""
    exit 0
}

Write-Host "Generating synthetic pilot data with seed: $Seed" -ForegroundColor Green
Write-Host ""

# Check if docker is running
try {
    $null = docker version
} catch {
    Write-Host "Error: Docker is not running. Please start Docker Desktop and try again." -ForegroundColor Red
    exit 1
}

# Check if the API container is running
$apiContainer = docker ps --filter "name=smartmatch-api-1" --format "{{.Names}}"
if (-not $apiContainer) {
    Write-Host "Error: API container is not running. Please start the stack with: docker compose up -d" -ForegroundColor Red
    exit 1
}

Write-Host "Running generate_pilot_dataset.py through docker container..." -ForegroundColor Yellow

# Run the tool using docker run with the API image, mounting the current directory
docker run --rm `
    --network smartmatch_default `
    -v "${PWD}:/src" `
    -w /src `
    -e SMARTMATCH_DATABASE_URL="postgresql+psycopg://smartmatch:smartmatch@db:5432/smartmatch" `
    -e SMARTMATCH_EDITION=dev `
    -e SMARTMATCH_USE_FIXTURE_PROVIDERS=true `
    smartmatch-api `
    python -c "
import sys
sys.path.insert(0, '/src/tools')
import generate_pilot_dataset
generate_pilot_dataset.main(['--api-base', 'http://api:8080', '--bearer-token', 'compose-api', '--seed', '$Seed'])
"

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "✅ Synthetic data generation completed successfully!" -ForegroundColor Green
    Write-Host ""
    Write-Host "You can now test the application with the generated data:"
    Write-Host "  - Frontend: http://localhost:5175"
    Write-Host "  - API: http://localhost:8080"
    Write-Host ""
    Write-Host "Login credentials (from .env file):"
    Write-Host "  - Coordinator: coordinator@test.local / 123412341234"
    Write-Host "  - Student: student@test.local / 123412341234"
    Write-Host "  - Admin: admin@test.local / 123412341234"
    Write-Host "  - Volunteer: volunteer@test.local / 123412341234"
} else {
    Write-Host ""
    Write-Host "❌ Synthetic data generation failed with exit code: $LASTEXITCODE" -ForegroundColor Red
    exit $LASTEXITCODE
}
