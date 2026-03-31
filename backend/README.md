# Backend

A FastAPI backend for the Item Manager application.

## Setup

1. Install Python dependencies:
```bash
# Windows
python -m venv venv
venv\Scripts\activate
pip install -r requirements.txt

# macOS/Linux
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

2. Copy the example environment file:
```bash
cp .env.example .env
```

3. Configure your database in `.env`:
```
DATABASE_URL=postgresql://user:password@host.neon.tech/database
```

You can get a free PostgreSQL database from [Neon](https://neon.tech).

## Running the Server

Start the development server:
```bash
uvicorn app.main:app --reload
```

The API will be available at http://localhost:8000

### API Documentation

- Swagger UI: http://localhost:8000/docs
- ReDoc: http://localhost:8000/redoc

## Project Structure

- `/app/main.py` - FastAPI application
- `/app/models/item.py` - SQLAlchemy database models
- `/app/schemas/item.py` - Pydantic request/response schemas
- `/app/db/database.py` - Database connection setup
- `/app/routers/items.py` - Item endpoints

## Endpoints

- `GET /` - Health check
- `GET /health` - Server status
- `POST /items` - Create a new item
- `GET /items` - List all items
- `GET /items/{id}` - Get a specific item
- `DELETE /items/{id}` - Delete an item
