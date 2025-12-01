# ============================================================================
# Database Setup Script (PowerShell)
# ============================================================================
# This script sets up the PostgreSQL database for the portfolio management app
# ============================================================================

$ErrorActionPreference = "Stop"

# Default values
$DB_NAME = if ($env:DB_NAME) { $env:DB_NAME } else { "portfolio_db" }
$DB_USER = if ($env:DB_USER) { $env:DB_USER } else { "postgres" }
$DB_HOST = if ($env:DB_HOST) { $env:DB_HOST } else { "localhost" }
$DB_PORT = if ($env:DB_PORT) { $env:DB_PORT } else { "5432" }

Write-Host "========================================" -ForegroundColor Green
Write-Host "Portfolio Management Database Setup" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""

# Check if psql is available
$psqlPath = Get-Command psql -ErrorAction SilentlyContinue
if (-not $psqlPath) {
    Write-Host "Error: psql command not found. Please install PostgreSQL client tools." -ForegroundColor Red
    exit 1
}

# Get database password if not set
if (-not $env:DB_PASSWORD) {
    $securePassword = Read-Host "Enter PostgreSQL password for user '$DB_USER'" -AsSecureString
    $BSTR = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($securePassword)
    $env:DB_PASSWORD = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto($BSTR)
    $env:PGPASSWORD = $env:DB_PASSWORD
}

Write-Host "Creating database '$DB_NAME'..." -ForegroundColor Green

# Create database if it doesn't exist
$dbExists = psql -h $DB_HOST -p $DB_PORT -U $DB_USER -d postgres -tAc "SELECT 1 FROM pg_database WHERE datname='$DB_NAME'"
if ($dbExists -ne "1") {
    psql -h $DB_HOST -p $DB_PORT -U $DB_USER -d postgres -c "CREATE DATABASE $DB_NAME;"
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Database '$DB_NAME' created successfully" -ForegroundColor Green
    } else {
        Write-Host "Failed to create database" -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host "Database '$DB_NAME' already exists" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "Running database initialization..." -ForegroundColor Green

# Get the script directory
$SCRIPT_DIR = Split-Path -Parent $MyInvocation.MyCommand.Path
$PROJECT_ROOT = Split-Path -Parent $SCRIPT_DIR

# Run initialization script
$initScript = Join-Path $PROJECT_ROOT "database\init.sql"

# Note: The \i command in psql requires relative paths from where psql is run
# We'll need to run the SQL files individually or use a different approach
Write-Host "Running schema.sql..." -ForegroundColor Yellow
psql -h $DB_HOST -p $DB_PORT -U $DB_USER -d $DB_NAME -f (Join-Path $PROJECT_ROOT "database\schema.sql")

Write-Host "Running views.sql..." -ForegroundColor Yellow
psql -h $DB_HOST -p $DB_PORT -U $DB_USER -d $DB_NAME -f (Join-Path $PROJECT_ROOT "database\views.sql")

Write-Host "Running seed data..." -ForegroundColor Yellow
psql -h $DB_HOST -p $DB_PORT -U $DB_USER -d $DB_NAME -f (Join-Path $PROJECT_ROOT "database\seeds\01_reference_data.sql")
psql -h $DB_HOST -p $DB_PORT -U $DB_USER -d $DB_NAME -f (Join-Path $PROJECT_ROOT "database\seeds\02_exchanges_and_brokers.sql")

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "Database setup completed successfully!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "Database: $DB_NAME"
    Write-Host "Host: $DB_HOST:$DB_PORT"
    Write-Host "User: $DB_USER"
    Write-Host ""
    Write-Host "You can now connect to the database using:"
    Write-Host "  psql -h $DB_HOST -p $DB_PORT -U $DB_USER -d $DB_NAME"
} else {
    Write-Host "Database initialization failed!" -ForegroundColor Red
    exit 1
}

