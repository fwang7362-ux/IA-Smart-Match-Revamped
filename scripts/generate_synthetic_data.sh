#!/bin/bash
# Script to generate synthetic pilot data for development testing
# This script runs the generate_pilot_dataset.py tool through the docker API container

set -e

SEED="${SEED:-42}"

# Function to show help
show_help() {
    cat << EOF
Generate Synthetic Pilot Data Script
====================================

This script generates synthetic data for testing the SmartMatch platform.
It runs through the docker API container to ensure all dependencies are available.

Usage:
  ./scripts/generate_synthetic_data.sh [options]

Options:
  SEED=<string>    Random seed for reproducible data generation (default: '42')
  --help, -h       Show this help message

Example:
  ./scripts/generate_synthetic_data.sh
  SEED=123 ./scripts/generate_synthetic_data.sh

What it generates:
  - Synthetic professionals (speakers/hosts)
  - Synthetic students
  - Synthetic events and speaker requests
  - Match runs with scoring
  - Review items and decisions
  - Pipeline records (Matched -> Contacted -> Confirmed -> Attended)
  - Attendance records and point balances

EOF
}

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --help|-h)
            show_help
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            show_help
            exit 1
            ;;
    esac
done

echo "Generating synthetic pilot data with seed: $SEED"
echo ""

# Check if docker is running
if ! docker version > /dev/null 2>&1; then
    echo "Error: Docker is not running. Please start Docker and try again."
    exit 1
fi

# Check if the API container is running
if ! docker ps --filter "name=smartmatch-api-1" --format "{{.Names}}" | grep -q smartmatch-api-1; then
    echo "Error: API container is not running. Please start the stack with: docker compose up -d"
    exit 1
fi

echo "Running generate_pilot_dataset.py through docker container..."

# Run the tool using docker run with the API image, mounting the current directory
docker run --rm \
    --network smartmatch_default \
    -v "$(pwd):/src" \
    -w /src \
    -e SMARTMATCH_DATABASE_URL="postgresql+psycopg://smartmatch:smartmatch@db:5432/smartmatch" \
    -e SMARTMATCH_EDITION=dev \
    -e SMARTMATCH_USE_FIXTURE_PROVIDERS=true \
    smartmatch-api \
    python -c "
import sys
sys.path.insert(0, '/src/tools')
import generate_pilot_dataset
generate_pilot_dataset.main(['--api-base', 'http://api:8080', '--bearer-token', 'compose-api', '--seed', '$SEED'])
"

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ Synthetic data generation completed successfully!"
    echo ""
    echo "You can now test the application with the generated data:"
    echo "  - Frontend: http://localhost:5175"
    echo "  - API: http://localhost:8080"
    echo ""
    echo "Login credentials (from .env file):"
    echo "  - Coordinator: coordinator@test.local / 123412341234"
    echo "  - Student: student@test.local / 123412341234"
    echo "  - Admin: admin@test.local / 123412341234"
    echo "  - Volunteer: volunteer@test.local / 123412341234"
else
    echo ""
    echo "❌ Synthetic data generation failed"
    exit 1
fi
