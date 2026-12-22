# Synthetic Data Generation for Development

This directory contains scripts to generate synthetic pilot data for testing SmartMatch functionalities.

## Overview

The synthetic data generator creates realistic test data including:
- Synthetic professionals (speakers/hosts)
- Synthetic students
- Synthetic events and speaker requests
- Match runs with scoring
- Review items and decisions
- Pipeline records (Matched → Contacted → Confirmed → Attended)
- Attendance records and point balances

## Prerequisites

- Docker Desktop running
- SmartMatch stack started (`docker compose up -d`)
- Database migrated and seeded with base pilot data

## Quick Start

### Option 1: Basic Review Queue (Recommended for Testing)

The simplest way to get test data is to use the existing seed-review service that's already part of docker compose:

```bash
# The seed-review service runs automatically when you start the stack
# It creates a basic review queue with synthetic professionals
docker compose up -d
```

This creates:
- A small set of synthetic professionals for review
- Basic review items that coordinators can accept/reject
- Foundation data for testing the review workflow

### Option 2: Full Dataset Generator

For comprehensive testing across all features:

#### Windows (PowerShell)
```powershell
.\scripts\generate_synthetic_data.ps1
```

#### Linux/Mac (Bash)
```bash
./scripts/generate_synthetic_data.sh
```

#### With Custom Seed
```powershell
# Windows
.\scripts\generate_synthetic_data.ps1 -Seed "123"

# Linux/Mac
SEED=123 ./scripts/generate_synthetic_data.sh
```

## What Gets Generated

### Basic Review Queue (Option 1)
- Synthetic professionals for coordinator review
- Review items that can be accepted/rejected
- Foundation for testing the import and review workflow

### Full Dataset (Option 2)
The generator creates a comprehensive dataset that demonstrates all major platform features:

#### Phase A (Through HTTP API)
1. **Professional Imports**: 3 imports of synthetic professionals
2. **Review Decisions**: Accept/reject decisions on imported professionals
3. **Speaker Requests**: Real event rows with classification targets
4. **Match Runs**: Full scoring pipeline with candidate shortlists

#### Phase B (Through Repositories)
1. **Events**: Multiple synthetic events with different configurations
2. **Pipeline Records**: Complete funnel from Matched to Member Inquiry
3. **Attendance Records**: Real attendance with synthetic method
4. **Point Balances**: Attendance-derived student point balances

## Determinism

The generator is deterministic - using the same seed produces the same content across different databases. This makes testing reproducible and debugging easier.

## Re-runnable

The scripts can be safely re-run without duplicating data. All operations are idempotent by construction.

## Testing After Generation

Once data is generated, test the platform using these credentials:

| Role | Email | Password |
|------|-------|----------|
| Coordinator | coordinator@test.local | 123412341234 |
| Student | student@test.local | 123412341234 |
| Admin | admin@test.local | 123412341234 |
| Volunteer | volunteer@test.local | 123412341234 |

## Access Points

- **Frontend**: http://localhost:5175
- **API**: http://localhost:8080
- **API Health**: http://localhost:8080/api/health

## Troubleshooting

### Docker Not Running
```
Error: Docker is not running. Please start Docker Desktop and try again.
```
**Solution**: Start Docker Desktop

### API Container Not Running
```
Error: API container is not running. Please start the stack with: docker compose up -d
```
**Solution**: Start the stack with `docker compose up -d`

### Database Constraint Errors
The full dataset generator may encounter constraint violations if the database schema has changed. This is normal during active development. For reliable testing, use Option 1 (Basic Review Queue) which is more stable.

### Module Import Errors
If you see import errors when running the Python script directly, use the provided shell scripts instead - they handle the environment correctly through Docker.

## Advanced Usage

For more control over the generation process, you can run the Python script directly through Docker:

```bash
docker run --rm \
    --network smartmatch_default \
    -v "$(pwd):/src" \
    -w /src \
    -e SMARTMATCH_DATABASE_URL="postgresql+psycopg://smartmatch:smartmatch@db:5432/smartmatch" \
    -e SMARTMATCH_EDITION=dev \
    -e SMARTMATCH_USE_FIXTURE_PROVIDERS=true \
    smartmatch-api \
    python tools/generate_pilot_dataset.py --api-base http://api:8080 --bearer-token compose-api --seed 42
```

See the tool's documentation for more options:
```bash
docker run --rm \
    --network smartmatch_default \
    -v "$(pwd):/src" \
    -w /src \
    -e SMARTMATCH_DATABASE_URL="postgresql+psycopg://smartmatch:smartmatch@db:5432/smartmatch" \
    -e SMARTMATCH_EDITION=dev \
    -e SMARTMATCH_USE_FIXTURE_PROVIDERS=true \
    smartmatch-api \
    python tools/generate_pilot_dataset.py --help
```

## Related Tools

- `tools/seed_pilot.py` - Creates base pilot identity and unit
- `tools/seed_pilot_review.py` - Creates basic review queue (used by docker compose)
- `tools/seed_demo_pipeline.py` - Walks existing pipeline records
- `tools/seed_pilot_rewards.py` - Seeds rewards catalog

## Notes

- All generated data is clearly marked as synthetic
- No real personal information is used
- Data respects all database constraints and business rules
- Generator refuses to run unless `SMARTMATCH_EDITION=dev`
- Option 1 (Basic Review Queue) is more stable for ongoing development
- Option 2 (Full Dataset) may need updates as schema evolves
