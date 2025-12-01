# Database Documentation

## Overview

This directory contains the PostgreSQL database schema and setup scripts for the **Perekonna Portfellihaldus** (Family Portfolio Management) system.

## Structure

```
database/
├── schema.sql              # Main database schema (tables, indexes, triggers)
├── views.sql               # Database views for reporting
├── init.sql                # Master initialization script
├── migrations/             # Future database migrations
└── seeds/
    ├── 01_reference_data.sql      # Reference data (currencies, types, etc.)
    └── 02_exchanges_and_brokers.sql  # Exchanges and brokers
```

## Quick Start

### Prerequisites

- PostgreSQL 12+ installed
- `psql` command-line tool available
- Database user with CREATE DATABASE privileges

### Setup on Linux/Mac

```bash
# Set environment variables
export DB_NAME=portfolio_db
export DB_USER=postgres
export DB_HOST=localhost
export DB_PORT=5432
export DB_PASSWORD=your_password

# Run setup script
chmod +x scripts/setup-database.sh
./scripts/setup-database.sh
```

### Setup on Windows (PowerShell)

```powershell
# Set environment variables
$env:DB_NAME = "portfolio_db"
$env:DB_USER = "postgres"
$env:DB_HOST = "localhost"
$env:DB_PORT = "5432"
$env:DB_PASSWORD = "your_password"

# Run setup script
.\scripts\setup-database.ps1
```

### Manual Setup

```bash
# Create database
createdb -U postgres portfolio_db

# Run initialization
psql -U postgres -d portfolio_db -f database/init.sql
```

## Database Schema

### Core Tables

- **Reference Data**: `valuuta`, `vara_tyyp`, `bors`, `maakler`
- **Financial Instruments**: `finantsvara`, `finantsvara_borsil`
- **Market Data**: `turuhind`, `valuutakurss`
- **Users**: `isik`, `kasutaja`
- **Portfolios**: `portfell`, `finantsvara_portfellis`
- **Transactions**: `tehing`, `transaktsiooniseos`
- **Income & Taxes**: `tulu`, `maksustatud_tulu`
- **Permissions**: `kasutajagrupp`, `kasutaja_grupis`, `tegevus`

### Views

- `v_viimased_hinnad` - Latest market prices
- `v_avatud_positsioonid` - Open positions with market value
- `v_portfelli_kokkuvote` - Portfolio summaries
- `v_perekonna_varandus` - Total family wealth
- `v_tehingute_ajalugu` - Transaction history

## Configuration

1. Copy `config/database.example.yml` to `config/database.yml`
2. Fill in your database credentials
3. **Never commit `database.yml` to version control!**

For production, use environment variables:

```bash
export DB_HOST=your_server_ip
export DB_PORT=5432
export DB_NAME=portfolio_prod
export DB_USER=portfolio_user
export DB_PASSWORD=your_secure_password
```

## Deployment on Server/VM

1. **Install PostgreSQL** on your server
2. **Clone the repository** to your server
3. **Set environment variables** with production credentials
4. **Run the setup script** to initialize the database
5. **Configure your web app** to use the database connection

Example deployment:

```bash
# On your server
git clone your-repo-url
cd your-repo-name

# Set production environment variables
export DB_HOST=localhost
export DB_NAME=portfolio_prod
export DB_USER=portfolio_user
export DB_PASSWORD=$(openssl rand -base64 32)

# Initialize database
./scripts/setup-database.sh
```

## Maintenance

### Backup

```bash
pg_dump -U postgres -d portfolio_db > backup_$(date +%Y%m%d).sql
```

### Restore

```bash
psql -U postgres -d portfolio_db < backup_20241121.sql
```

## Notes

- The schema uses UUIDs for all primary keys
- Automatic `updated_at` triggers are set up for relevant tables
- Seed data is idempotent (safe to run multiple times)
- All views are replaceable (can be updated without dropping)

