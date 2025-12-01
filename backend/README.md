# Backend API - Perekonna Portfellihaldus

FastAPI backend for the Family Portfolio Management System.

## Features

- **FastAPI** - Modern, fast web framework
- **SQLAlchemy ORM** - Object-relational mapping for PostgreSQL
- **Pydantic** - Data validation and serialization
- **Auto-generated API docs** - Swagger UI at `/docs`

## Setup

### Prerequisites

- Python 3.10+
- PostgreSQL database (see main README for setup)
- pip (Python package manager)

### Installation

1. **Create virtual environment:**
   ```bash
   cd backend
   python -m venv venv
   
   # Activate virtual environment
   # Windows:
   venv\Scripts\activate
   # Linux/Mac:
   source venv/bin/activate
   ```

2. **Install dependencies:**
   ```bash
   pip install -r requirements.txt
   ```

3. **Configure environment:**
   ```bash
   # Copy example env file
   cp .env.example .env
   
   # Edit .env with your database credentials
   ```

4. **Run the application:**
   ```bash
   uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
   ```

5. **Access API documentation:**
   - Swagger UI: http://localhost:8000/docs
   - ReDoc: http://localhost:8000/redoc

## Project Structure

```
backend/
├── app/
│   ├── api/              # API routes/endpoints
│   │   ├── portfolios.py
│   │   └── transactions.py
│   ├── core/             # Core configuration
│   │   ├── config.py     # Settings
│   │   └── database.py   # Database connection
│   ├── models/           # SQLAlchemy models (database objects)
│   │   ├── reference.py
│   │   ├── financial.py
│   │   ├── user.py
│   │   ├── portfolio.py
│   │   ├── transaction.py
│   │   └── income.py
│   ├── schemas/          # Pydantic schemas (API validation)
│   │   ├── portfolio.py
│   │   ├── transaction.py
│   │   └── user.py
│   └── main.py          # FastAPI application
├── requirements.txt
├── .env.example
└── README.md
```

## API Endpoints

### Portfolios

- `GET /portfolios/` - Get all portfolios
- `GET /portfolios/{id}` - Get portfolio by ID
- `POST /portfolios/` - Create new portfolio
- `PUT /portfolios/{id}` - Update portfolio
- `DELETE /portfolios/{id}` - Delete portfolio (soft delete)

### Transactions

- `GET /transactions/` - Get all transactions
- `GET /transactions/{id}` - Get transaction by ID
- `POST /transactions/` - Create new transaction
- `PUT /transactions/{id}` - Update transaction
- `DELETE /transactions/{id}` - Delete transaction

## Development

### Running in Development Mode

```bash
uvicorn app.main:app --reload
```

The `--reload` flag enables auto-reload on code changes.

### Database Models

All database models are in `app/models/`. They map directly to your PostgreSQL schema:

- `Portfell` - Portfolios
- `Tehing` - Transactions
- `Finantsvara` - Financial assets
- `Kasutaja` - Users
- And more...

### Adding New Endpoints

1. Create schema in `app/schemas/`
2. Create route in `app/api/`
3. Add router to `app/main.py`

Example:
```python
# app/api/new_endpoint.py
from fastapi import APIRouter
router = APIRouter(prefix="/new", tags=["new"])

@router.get("/")
def get_items():
    return {"items": []}
```

Then in `main.py`:
```python
from .api import new_endpoint
app.include_router(new_endpoint.router)
```

## Production Deployment

1. **Set environment variables** on your server
2. **Use production ASGI server:**
   ```bash
   uvicorn app.main:app --host 0.0.0.0 --port 8000 --workers 4
   ```

3. **Or use with reverse proxy** (nginx, etc.)

## Environment Variables

See `.env.example` for all available configuration options.

## Next Steps

- [ ] Add authentication/authorization
- [ ] Add more API endpoints (users, assets, etc.)
- [ ] Add data validation and error handling
- [ ] Add unit tests
- [ ] Add database migrations with Alembic

