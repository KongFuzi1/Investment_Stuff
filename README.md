# Perekonna Portfellihaldus

Family Portfolio Management System - A web application for tracking investment portfolios for two people (you + spouse).

## Overview

This is a personal portfolio management system designed for small-scale use (10-100 transactions per year) that can be deployed on a home server or VM.

## Features

- **Multi-user support** - Track portfolios for multiple family members
- **Multiple portfolios** - Different accounts (LHV, Swedbank, etc.)
- **Transaction tracking** - Buy/sell transactions with broker information
- **Market prices** - Track market prices and calculate gains/losses
- **Multi-currency** - Support for EUR, USD, GBP, SEK, NOK
- **Tax tracking** - Track income and taxes (Estonian tax system)
- **Reporting views** - Pre-built views for portfolio summaries and transaction history

## Project Structure

```
.
├── database/              # Database schema and setup
│   ├── schema.sql        # Main database schema
│   ├── views.sql         # Database views
│   ├── init.sql         # Initialization script
│   ├── migrations/      # Database migrations
│   └── seeds/           # Seed data
├── config/               # Configuration files
│   ├── database.example.yml  # Database config template
│   └── database.example.env  # Environment variables template
├── scripts/              # Setup and utility scripts
│   ├── setup-database.sh     # Linux/Mac setup
│   └── setup-database.ps1    # Windows setup
└── README.md            # This file
```

## Quick Start

### Prerequisites

- PostgreSQL 12+ installed
- `psql` command-line tool
- (For web app) Your chosen web framework (Flask, Django, Node.js, etc.)

### Database Setup

1. **Copy configuration template:**
   ```bash
   cp config/database.example.yml config/database.yml
   # Edit config/database.yml with your credentials
   ```

2. **Set environment variables:**
   ```bash
   export DB_NAME=portfolio_db
   export DB_USER=postgres
   export DB_PASSWORD=your_password
   ```

3. **Run setup script:**
   ```bash
   # Linux/Mac
   chmod +x scripts/setup-database.sh
   ./scripts/setup-database.sh
   
   # Windows (PowerShell)
   .\scripts\setup-database.ps1
   ```

See [database/README.md](database/README.md) for detailed database documentation.

## Deployment on Server/VM

### Step 1: Prepare Your Server

```bash
# Install PostgreSQL
sudo apt update
sudo apt install postgresql postgresql-contrib

# Start PostgreSQL service
sudo systemctl start postgresql
sudo systemctl enable postgresql
```

### Step 2: Clone and Setup

```bash
# Clone your repository
git clone your-repo-url
cd your-repo-name

# Set production environment variables
export DB_HOST=localhost
export DB_NAME=portfolio_prod
export DB_USER=portfolio_user
export DB_PASSWORD=$(openssl rand -base64 32)

# Create database user (as postgres user)
sudo -u postgres psql -c "CREATE USER portfolio_user WITH PASSWORD 'your_password';"
sudo -u postgres psql -c "ALTER USER portfolio_user CREATEDB;"

# Initialize database
./scripts/setup-database.sh
```

### Step 3: Configure Your Web App

Your web application should read database configuration from environment variables:

```python
# Example (Python)
import os
import psycopg2

conn = psycopg2.connect(
    host=os.getenv('DB_HOST', 'localhost'),
    port=os.getenv('DB_PORT', '5432'),
    database=os.getenv('DB_NAME', 'portfolio_db'),
    user=os.getenv('DB_USER', 'postgres'),
    password=os.getenv('DB_PASSWORD')
)
```

## Database Schema

The database includes:

- **Reference Data**: Currencies, asset types, exchanges, brokers
- **Financial Instruments**: Securities with ISIN codes
- **Market Data**: Prices and FX rates
- **Users & Portfolios**: Multi-user support with portfolio management
- **Transactions**: Buy/sell transactions with FIFO cost basis tracking
- **Income & Taxes**: Dividend tracking and tax calculations
- **Permissions**: Role-based access control

See [database/README.md](database/README.md) for complete schema documentation.

## Security Notes

⚠️ **IMPORTANT**: Never commit database credentials to version control!

- Use environment variables for production
- Keep `config/database.yml` and `.env` files in `.gitignore`
- Use strong passwords for production databases
- Consider using SSL connections for production

## Development

### Adding Migrations

Future database changes should go in `database/migrations/`:

```
database/migrations/
├── 001_add_new_table.sql
├── 002_modify_existing_table.sql
└── ...
```

### Running Seeds

Seed data is idempotent and safe to run multiple times:

```bash
psql -U postgres -d portfolio_db -f database/seeds/01_reference_data.sql
```

## License

Private project for personal use.

## Support

For questions or issues, refer to the database documentation in `database/README.md`.

