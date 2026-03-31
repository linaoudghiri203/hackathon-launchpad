# 🤖 Agent Development Blueprint

This document is a comprehensive guide for AI agents to understand and develop features in this project. It defines the exact architecture, file structure, and workflows for adding features to both the backend and frontend.

---

## 📋 Project Overview

**Project Name:** Hackathon Launchpad  
**Stack:** FastAPI (Backend) + Next.js (Frontend) + PostgreSQL (Database)  
**Purpose:** A full-stack platform for managing hackathon projects, resources, and documentation. Provides a dashboard for launching and tracking multiple features and components.

### Key Technologies
- **Backend:** FastAPI, SQLAlchemy ORM, Pydantic
- **Frontend:** Next.js 16, React 19, TypeScript, Tailwind CSS
- **Database:** PostgreSQL
- **API Communication:** Axios (HTTP client)

### ⚠️ Important Note About the Starter "Item" Module
The existing "Item" functionality (models, schemas, routers, and UI components) is **ONLY A DEMONSTRATION**. It is NOT part of your actual hackathon project requirements. Its sole purpose is to show AI agents and developers exactly how the app architecture works in a concrete, working example.

**When building your actual features:**
- Use the Item module as a reference template
- Follow its patterns and structure if needed
- Do NOT use Item entities in your final project

---

## 🏗️ Project Structure

```
launchpad/
├── backend/                    # FastAPI backend application
│   ├── app/
│   │   ├── main.py            # FastAPI app initialization & router setup
│   │   ├── db/
│   │   │   ├── database.py    # Database connection, Base definition, SessionLocal
│   │   │   └── init_schema.py # Schema initialization script (drop & create tables)
│   │   ├── models/            # SQLAlchemy ORM models
│   │   │   ├── __init__.py    # Exports Base and all models
│   │   │   └── item.py        # Item model definition
│   │   ├── schemas/           # Pydantic request/response models
│   │   │   ├── __init__.py    # Exports all schemas
│   │   │   └── item.py        # ItemCreate, ItemResponse schemas
│   │   └── routers/           # API endpoint handlers
│   │       ├── __init__.py
│   │       └── items.py       # Item CRUD endpoints
│   ├── requirements.txt        # Python dependencies
│   ├── .env.example           # Environment variables template
│   └── scripts/
│       ├── setup.sh           # macOS/Linux setup
│       ├── setup.bat          # Windows setup
│       ├── setup-db.sh        # macOS/Linux DB schema init
│       ├── setup-db.bat       # Windows DB schema init
│       ├── run.sh             # macOS/Linux run server
│       ├── run.bat            # Windows run server
│       ├── complete-setup.sh  # macOS/Linux complete setup (all 3 steps)
│       └── complete-setup.bat # Windows complete setup (all 3 steps)
│
└── frontend/                   # Next.js frontend application
    ├── app/
    │   ├── layout.tsx         # Root layout component
    │   ├── page.tsx           # Home page (main feature page)
    │   ├── components/        # Reusable React components
    │   │   ├── ItemForm.tsx   # Form for creating items
    │   │   └── ItemList.tsx   # List display for items
    │   ├── globals.css        # Global styles
    ├── lib/
    │   ├── api.ts             # Axios client & API calls
    │   ├── types.ts           # TypeScript interfaces
    │   └── utils.ts           # Utility functions
    ├── public/                # Static assets
    ├── package.json
    ├── tsconfig.json
    ├── next.config.ts
    └── .env.local.example     # Environment variables template
```

---

## 🔄 Data Flow Architecture

### Frontend → Backend Flow (Creating an Item)
```
User fills ItemForm
    ↓
Form submission calls createItem() [lib/api.ts]
    ↓
axios.post('/items', { title })
    ↓
Backend receives POST /items
    ↓
Router handler [routers/items.py] validates ItemCreate schema
    ↓
Creates Item model instance [models/item.py]
    ↓
Saves to PostgreSQL database
    ↓
Returns ItemResponse [schemas/item.py]
    ↓
Frontend receives data, updates state with setItems()
    ↓
ItemList component re-renders with new item
```

### Backend → Frontend Flow (Fetching Items)
```
Frontend loads (useEffect)
    ↓
Calls getItems() [lib/api.ts]
    ↓
axios.get('/items')
    ↓
Backend router [routers/items.py] queries Item model
    ↓
Fetches from PostgreSQL: Item.query().all()
    ↓
Returns list[ItemResponse] (Pydantic schema)
    ↓
Frontend receives JSON data
    ↓
Updates state: setItems(data)
    ↓
ItemList renders items from state
```

---

## 📦 Core Components Explained

### 1. DATABASE LAYER (`backend/app/db/`)

#### `database.py` - Database Connection & Session Management
```python
# What it does:
- Defines SQLAlchemy engine connection
- Creates declarative Base for all ORM models
- Provides SessionLocal for database sessions
- Dependency injection function get_db() for FastAPI

# Key exports:
- engine: SQLAlchemy engine instance
- Base: declarative_base() for model inheritance
- SessionLocal: Session factory
- get_db(): Dependency for routers

# When to modify:
- Change database URL handling OR
- Add database connection pooling OR
- Modify session configuration
```

#### `init_schema.py` - Schema Management
```python
# What it does:
- Loads .env file automatically
- Tests database connection
- Drops ALL existing tables
- Creates fresh tables from ORM models
- Shows what was created

# Usage (Windows):
scripts\setup-db.bat

# Usage (macOS/Linux):
./scripts/setup-db.sh

# When to run:
- Initial setup (creates schema)
- Reset database (drops & recreates)
- Testing with clean state
```

---

### 2. MODELS LAYER (`backend/app/models/`)

#### What are Models?
Models are SQLAlchemy ORM classes that represent database tables. They define:
- Table name
- Column definitions
- Data types
- Constraints (primary key, indexes, etc.)

#### `models/item.py` Example
```python
from sqlalchemy import Column, Integer, String, DateTime
from datetime import datetime
from app.db.database import Base  # ← MUST import Base from database

class Item(Base):
    __tablename__ = "items"  # ← Table name in database
    
    # ← Column definitions (automatically becomes table columns)
    id = Column(Integer, primary_key=True, index=True)
    title = Column(String(255), index=True)
    created_at = Column(DateTime, default=datetime.utcnow)
```

**Important Rules for Models:**
1. ALWAYS inherit from `Base` imported from `app.db.database`
2. ALWAYS define `__tablename__`
3. Use appropriate SQLAlchemy Column types
4. Add `index=True` for frequently queried columns
5. Add defaults for timestamp fields

#### `models/__init__.py` - Model Registry
```python
# Imports all models so they're registered with Base.metadata
from app.db.database import Base
from app.models.item import Item

__all__ = ["Item", "Base"]
```

**When adding a new model:**
1. Create file: `models/newmodel.py`
2. Define class inheriting from Base
3. Add import to `models/__init__.py`
4. Run database schema script to create table

---

### 3. SCHEMAS LAYER (`backend/app/schemas/`)

#### What are Schemas?
Schemas are Pydantic models that validate API requests and document responses. They:
- Validate incoming JSON data
- Define response structure
- Provide API documentation
- Are NOT database models (no table mapping)

#### `schemas/item.py` Example
```python
from pydantic import BaseModel
from datetime import datetime

class ItemCreate(BaseModel):
    """Used for POST requests - what client sends"""
    title: str  # ← Required field

class ItemResponse(BaseModel):
    """Used for responses - what API returns"""
    id: int
    title: str
    created_at: datetime

    class Config:
        from_attributes = True  # ← Maps SQLAlchemy model to Pydantic
```

**Schema Purpose:**
- `ItemCreate`: Validates POST requests (CREATE operations)
- `ItemResponse`: Defines API response format (READ operations)
- Add new schemas for each new operation with different data requirements

---

### 4. ROUTERS LAYER (`backend/app/routers/`)

#### What are Routers?
Routers are FastAPI endpoint handlers that:
- Receive HTTP requests
- Validate input (using Schemas)
- Query/modify database (using Models)
- Return responses

#### `routers/items.py` Example
```python
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from app.schemas import ItemCreate, ItemResponse
from app.models import Item
from app.db.database import get_db

router = APIRouter()  # ← Create router instance

@router.post("/", response_model=ItemResponse)  # ← POST endpoint
def create_item(
    item: ItemCreate,  # ← Validate request against ItemCreate schema
    db: Session = Depends(get_db)  # ← Get database session
):
    """Create a new item"""
    db_item = Item(title=item.title)  # ← Create ORM model instance
    db.add(db_item)  # ← Add to session
    db.commit()  # ← Save to database
    db.refresh(db_item)  # ← Get updated fields from DB
    return db_item  # ← Return gets converted to ItemResponse

@router.get("/", response_model=list[ItemResponse])  # ← GET endpoint
def get_items(db: Session = Depends(get_db)):
    """Get all items"""
    items = db.query(Item).order_by(Item.created_at.desc()).all()
    return items

@router.get("/{item_id}", response_model=ItemResponse)  # ← GET by ID
def get_item(item_id: int, db: Session = Depends(get_db)):
    """Get a specific item"""
    item = db.query(Item).filter(Item.id == item_id).first()
    if not item:
        raise HTTPException(status_code=404, detail="Item not found")
    return item

@router.delete("/{item_id}")  # ← DELETE endpoint
def delete_item(item_id: int, db: Session = Depends(get_db)):
    """Delete an item"""
    item = db.query(Item).filter(Item.id == item_id).first()
    if not item:
        raise HTTPException(status_code=404, detail="Item not found")
    db.delete(item)
    db.commit()
    return {"message": "Item deleted"}
```

**Endpoint Pattern:**
```
@router.METHOD("/path/{optional_param}", response_model=ResponseSchema)
def endpoint_name(schema_input: InputSchema, db: Session = Depends(get_db)):
    # 1. Query database with db.query(Model)
    # 2. Validate record exists (raise HTTPException if not)
    # 3. Do operation (create/read/update/delete)
    # 4. Commit changes (if modifying)
    # 5. Return response (converted to response_model)
```

#### Registering Router in Main App
In `app/main.py`:
```python
from app.routers import items
app.include_router(items.router, prefix="/items", tags=["items"])
# ↑ Registers all @router endpoints under /items path
```

---

### 5. MAIN APP (`backend/app/main.py`)

```python
from dotenv import load_dotenv
load_dotenv()  # Load .env file first (MUST be first!)

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.db.database import engine
from app.models import Base, Item
from app.routers import items

# Create all tables based on models
Base.metadata.create_all(bind=engine)

app = FastAPI(title="Item Manager API", version="1.0.0")

# Enable cross-origin requests (frontend can call backend)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Register router at prefix
app.include_router(items.router, prefix="/items", tags=["items"])

@app.get("/health")
def health_check():
    return {"status": "healthy"}
```

---

## 🎨 Frontend Layer

### `frontend/lib/api.ts` - API Client
```typescript
import axios from 'axios';

// ← Configuration
const API_URL = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:8000';

const api = axios.create({
  baseURL: API_URL,
  headers: {
    'Content-Type': 'application/json',
  },
});

// ← Export API functions
export const getItems = async () => {
  const response = await api.get('/items');
  return response.data;
};

export const createItem = async (title: string) => {
  const response = await api.post('/items', { title });
  return response.data;
};

export default api;
```

**When to add new API calls:**
1. Define new function: `export const newFunction = async () => { ... }`
2. Use `api.get()`, `api.post()`, `api.delete()`, etc.
3. Return response.data
4. Import and use in React components

### `frontend/lib/types.ts` - Type Definitions
```typescript
export interface Item {
  id: number;
  title: string;
  created_at: string;  # From backend response
}
```

**Keep types in sync with backend schemas!**

### `frontend/app/page.tsx` - Main Launchpad Page Component
```typescript
'use client';  // ← Required for React hooks in Next.js

import { useEffect, useState } from 'react';
import ItemForm from './components/ItemForm';
import ItemList from './components/ItemList';
import { getItems, createItem } from '@/lib/api';
import { Item } from '@/lib/types';

// Example: Main launchpad page that displays and manages features
// Replace "Items" with whatever you're managing (Projects, Resources, etc.)
export default function LaunchpadHome() {
  const [items, setItems] = useState<Item[]>([]);
  const [loading, setLoading] = useState(true);

  // Fetch items when component mounts
  const fetchItems = async () => {
    setLoading(true);
    try {
      const data = await getItems();  // API call
      setItems(data);  # Update state
    } catch (err) {
      console.error('Failed to fetch items:', err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchItems();  # Initial load
  }, []);

  return (
    <main>
      <h1>Hackathon Launchpad</h1>
      <ItemForm onSuccess={fetchItems} />  {/* Called after creating new item */}
      <ItemList items={items} loading={loading} />  {/* Displays all items */}
    </main>
  );
}
```

### Frontend Components Pattern
When building launchpad features, follow this component pattern:
- **Form Component** (e.g., ItemForm.tsx): Handles user input, calls API create/update, triggers refresh
- **List/Display Component** (e.g., ItemList.tsx): Displays data from props, handles delete/edit actions, etc.

---

## 🎯 Frontend UI/UX Design Guidelines

### ⚠️ DO NOT Copy the Item Manager Styling

The existing Item Manager UI is **basic and generic** — it was designed solely to demonstrate architecture. **DO NOT replicate its style** for your actual features. Instead, build **modern, distinctive, and polished** interfaces that are both simple and elegant.

### Modern UI Principles for This Launchpad

#### 1. **Loading States - Use Spinners & Skeletons**

Replace generic "Loading..." text with professional loading indicators:

```typescript
// ❌ DON'T: Basic text
if (loading) return <p>Loading...</p>;

// ✅ DO: Modern loading spinner
import { Loader2 } from 'lucide-react';

if (loading) return (
  <div className="flex items-center justify-center py-12">
    <Loader2 className="w-8 h-8 animate-spin text-blue-600" />
  </div>
);

// ✅ EVEN BETTER: Skeleton loader for anticipated layout
export function ItemListSkeleton() {
  return (
    <div className="space-y-3">
      {[...Array(3)].map((_, i) => (
        <div key={i} className="animate-pulse bg-gray-200 h-16 rounded-lg" />
      ))}
    </div>
  );
}
```

#### 2. **Error States - Professional & Helpful**

```typescript
// ❌ DON'T: Generic error
if (error) return <p>Error: {error}</p>;

// ✅ DO: Styled error with action
import { AlertCircle } from 'lucide-react';

if (error) return (
  <div className="bg-red-50 border border-red-200 rounded-lg p-4 flex items-start gap-3">
    <AlertCircle className="w-5 h-5 text-red-600 flex-shrink-0 mt-0.5" />
    <div>
      <h3 className="font-semibold text-red-900">Failed to load</h3>
      <p className="text-sm text-red-700 mt-1">{error}</p>
      <button onClick={() => retry()} className="mt-2 text-sm underline hover:no-underline text-red-700">
        Try again
      </button>
    </div>
  </div>
);
```

#### 3. **Empty States - Engaging & Clear**

```typescript
// ❌ DON'T: Empty message
if (items.length === 0) return <p>No items</p>;

// ✅ DO: Helpful empty state
import { Package } from 'lucide-react';

if (items.length === 0) return (
  <div className="text-center py-12">
    <Package className="w-12 h-12 text-gray-300 mx-auto mb-4" />
    <h3 className="text-lg font-semibold text-gray-700">No items yet</h3>
    <p className="text-gray-500 text-sm mt-1">Create your first item to get started</p>
  </div>
);
```

#### 4. **Modern Color Palette & Typography**

Use consistent, modern colors from Tailwind's palette:

```typescript
// ✅ Good color usage
<div className="bg-slate-50 border border-slate-200 rounded-lg p-4 shadow-sm hover:shadow-md transition-shadow">
  <h2 className="text-lg font-semibold text-slate-900">Title</h2>
  <p className="text-sm text-slate-600 mt-2">Subtitle or description</p>
  <button className="mt-4 px-4 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700 transition-colors">
    Action
  </button>
</div>
```

**Color Guide:**
- **Primary Actions:** Blue (`bg-blue-600`, `hover:bg-blue-700`)
- **Secondary Actions:** Gray (`bg-gray-200`, `hover:bg-gray-300`)
- **Danger Actions:** Red (`bg-red-600`, `hover:bg-red-700`)
- **Success:** Green (`bg-green-600`, `hover:bg-green-700`)
- **Backgrounds:** Slate (`bg-slate-50`, `bg-slate-100`)
- **Text:** Slate shades (`text-slate-900`, `text-slate-600`, `text-slate-500`)

#### 5. **Micro-interactions & Transitions**

Add smooth, subtle animations that enhance UX:

```typescript
// ✅ Smooth transitions
<div className="transition-all duration-200 hover:scale-105 hover:shadow-lg cursor-pointer">
  Content here
</div>

// ✅ Form transitions
<input className="rounded-md border border-slate-300 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent transition-all" />

// ✅ Button feedback
<button className="active:scale-95 transition-transform">
  Click me
</button>
```

#### 6. **Cards & Container Design**

```typescript
// ✅ Modern card pattern
<div className="bg-white rounded-lg border border-slate-200 shadow-sm p-6 hover:shadow-md transition-shadow">
  <div className="flex items-start justify-between">
    <div>
      <h3 className="font-semibold text-slate-900">Card Title</h3>
      <p className="text-sm text-slate-600 mt-1">Subtitle</p>
    </div>
    <button className="text-slate-400 hover:text-slate-600">
      {/* icon */}
    </button>
  </div>
</div>
```

#### 7. **Recommended Libraries for Professional UI**

Use these libraries for better UI components:
- **Icons:** `lucide-react` (modern, clean icons)
- **Combobox/Select:** `@headlessui/react` (accessible, polished)
- **Toasts/Notifications:** `sonner` or `react-hot-toast` (non-intrusive feedback)
- **Forms:** Built-in React + Tailwind (keep it simple)
- **Animations:** Tailwind's built-in

### UI/UX Checklist for Every Feature

- [ ] **Loading State:** Shows spinner or skeleton, not plain text
- [ ] **Error Handling:** Professional error message with retry option
- [ ] **Empty State:** Helpful message explaining what to do
- [ ] **Color Consistency:** Uses defined color palette (blues, grays, reds)
- [ ] **Spacing:** Consistent padding/margins using Tailwind scale (p-4, gap-2, etc.)
- [ ] **Typography:** Hierarchy clear (font sizes, weights, colors)
- [ ] **Hover/Active States:** Interactive elements have visual feedback
- [ ] **Accessibility:** Proper labels, semantic HTML, keyboard navigation
- [ ] **Responsive:** Works on mobile (consider mobile-first design)
- [ ] **No Generic AI Look:** Distinctly clean and intentional, not AI-generated default style

---

## 🚀 Step-by-Step: Adding a New Feature

### Example Workflow: Adding a Feature to the Launchpad

The Hackathon Launchpad allows you to build and add new features to manage different aspects of your hackathon. Below is an example workflow using an "Item Manager" feature (which could be extended to manage projects, resources, participants, etc.).

### Scenario: Add a "Category" field to Items (Example Feature)

### STEP 1: Modify Database Model
**File:** `backend/app/models/item.py`

```python
# ADD new column
from sqlalchemy import Column, Integer, String, DateTime
from datetime import datetime
from app.db.database import Base

class Item(Base):
    __tablename__ = "items"
    
    id = Column(Integer, primary_key=True, index=True)
    title = Column(String(255), index=True)
    category = Column(String(100), nullable=True)  # ← ADD THIS
    created_at = Column(DateTime, default=datetime.utcnow)
```

### STEP 2: Update Pydantic Schemas
**File:** `backend/app/schemas/item.py`

```python
# ADD category field to both schemas
from pydantic import BaseModel
from datetime import datetime

class ItemCreate(BaseModel):
    title: str
    category: str = None  # ← ADD THIS (optional field)

class ItemResponse(BaseModel):
    id: int
    title: str
    category: str = None  # ← ADD THIS
    created_at: datetime

    class Config:
        from_attributes = True
```

### STEP 3: Create Database Tables
**Command Line:**

Windows:
```bash
scripts\setup-db.bat
```

macOS/Linux:
```bash
./scripts/setup-db.sh
```

This drops all tables and recreates them with the new column.

### STEP 4: Update Frontend Type
**File:** `frontend/lib/types.ts`

```typescript
export interface Item {
  id: number;
  title: string;
  category?: string;  # ← ADD THIS
  created_at: string;
}
```

### STEP 5: Update Frontend Form Component
**File:** `frontend/app/components/ItemForm.tsx`

```typescript
// Add category input field alongside title input
<input
  name="category"
  placeholder="Category"
  value={formData.category}
  onChange={(e) => setFormData({ ...formData, category: e.target.value })}
/>
```

### STEP 6: Verify in ✅ API Docs
Start backend: `uvicorn app.main:app --reload`
Visit: http://localhost:8000/docs
See new `category` field in POST request schema

---

## 🔗 Key Patterns to Follow

### Pattern 1: Adding a CRUD Endpoint
```python
# 1. Create Schema for input validation
class NewSchemaCreate(BaseModel):
    field1: str
    field2: int

# 2. Create Schema for response
class NewSchemaResponse(BaseModel):
    id: int
    field1: str
    field2: int
    
    class Config:
        from_attributes = True

# 3. Add Model field (if new entity)
class NewModel(Base):
    __tablename__ = "newtable"
    id = Column(Integer, primary_key=True)
    field1 = Column(String)
    field2 = Column(Integer)

# 4. Add Router endpoint
@router.post("/", response_model=NewSchemaResponse)
def create_new(item: NewSchemaCreate, db: Session = Depends(get_db)):
    db_item = NewModel(**item.dict())
    db.add(db_item)
    db.commit()
    db.refresh(db_item)
    return db_item
```

### Pattern 2: Database Query Examples
```python
# Get all
items = db.query(Item).all()

# Get all ordered
items = db.query(Item).order_by(Item.created_at.desc()).all()

# Get by ID
item = db.query(Item).filter(Item.id == item_id).first()

# Get by condition
items = db.query(Item).filter(Item.category == "electronics").all()

# Update
item.title = "New Title"
db.commit()

# Delete
db.delete(item)
db.commit()
```

### Pattern 3: Frontend API Calls
```typescript
// In lib/api.ts
export const getItemsByCategory = async (category: string) => {
  const response = await api.get(`/items?category=${category}`);
  return response.data;
};

// In component
const items = await getItemsByCategory("electronics");
```

---

## 🔧 Development Workflow

### Starting Development

**Quick Start (Recommended for First Time Setup):**

Use the all-in-one complete-setup script (creates venv, initializes DB, and starts server):

Windows:
```bash
backend\scripts\complete-setup.bat
```

macOS/Linux:
```bash
./backend/scripts/complete-setup.sh
```

**Manual Setup (If Needed):**

**Backend Setup (First Time):**
```bash
cd backend
python -m venv venv
# Windows: venv\Scripts\activate
# macOS/Linux: source venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
# Edit .env with DATABASE_URL
scripts\setup-db.bat  # or ./scripts/setup-db.sh
uvicorn app.main:app --reload
```

**Frontend Setup (First Time):**
```bash
cd frontend
npm install
cp .env.local.example .env.local
# or set NEXT_PUBLIC_API_URL=http://localhost:8000
npm run dev
```

### ⚠️ Critical Discipline: Follow the Launchpad Architecture Strictly

To ensure your project stays organized and maintainable, **you MUST follow this architecture and pattern rigorously**:

1. **Every new entity follows the exact same 4-layer structure:**
   - Model → Schema → Router → Component (no shortcuts, no exceptions)
   
2. **Always reference the Item demo when uncertain** about how to structure something

3. **Review your code against the patterns** before committing:
   - Does your model inherit from Base?
   - Does your schema have from_attributes=True?
   - Is your router using dependency injection?
   - Is your component calling API correctly?

4. **Maintain consistent naming conventions:**
   - Singular model names: e.g. `Item`, `Project`, `Resource`
   - Plural router paths: e.g. `/items`, `/projects`, `/resources`
   - PascalCase for classes, camelCase for functions

5. **Keep things modular and separate:**
   - Don't add business logic to routers—put it in models/schemas
   - Don't hardcode values—use configuration/environment variables
   - Don't mix concerns—models only talk to schemas, routers only orchestrate

**Why this matters:** As your launchpad grows with more features, a disciplined architecture prevents "spaghetti code" where changes break unexpected places.

### Development Checklist
- [ ] Start backend: `uvicorn app.main:app --reload` (port 8000)
- [ ] Start frontend: `npm run dev` (port 3000)
- [ ] Check API docs: http://localhost:8000/docs
- [ ] Test frontend: http://localhost:3000
- [ ] All console errors checked
- [ ] Database schema verified: http://localhost:8000/docs

---

## 📍 File Location Reference

### Backend Files to Modify

| Task | File | What to Add |
|------|------|------------|
| Add new entity | `backend/app/models/newentity.py` | New Model class |
| Register model | `backend/app/models/__init__.py` | Import statement |
| Add request/response | `backend/app/schemas/newentity.py` | Pydantic classes |
| Add endpoints | `backend/app/routers/newentity.py` | @router decorators |
| Register router | `backend/app/main.py` | app.include_router() |

### Frontend Files to Modify

| Task | File | What to Add |
|------|------|------------|
| Add API call | `frontend/lib/api.ts` | export const function |
| Add type | `frontend/lib/types.ts` | export interface |
| Create form | `frontend/app/components/MyForm.tsx` | New component |
| Create list | `frontend/app/components/MyList.tsx` | New component |
| Add to page | `frontend/app/page.tsx` | Component imports & usage |

---

## � Quality Standards: Building Professional Software

This launchpad is designed to help you build **production-quality software**. That means:

### Backend Quality Standards
- **Reliability:** Proper error handling, validation, and edge case coverage
- **Performance:** Efficient database queries (add indexes, avoid N+1 queries), caching where appropriate
- **Security:** Input validation, SQL injection prevention (SQLAlchemy handles this), proper HTTPException usage
- **Maintainability:** Clear code structure, consistent naming, proper documentation in docstrings
- **Testing:** Each endpoint should be tested for success and failure cases

**Backend Code Should:**
```python
# ✅ DO: Proper error handling and validation
@router.get("/{item_id}", response_model=ItemResponse)
def get_item(item_id: int, db: Session = Depends(get_db)):
    """Get a specific item by ID."""
    if item_id <= 0:
        raise HTTPException(status_code=400, detail="Invalid ID")
    item = db.query(Item).filter(Item.id == item_id).first()
    if not item:
        raise HTTPException(status_code=404, detail="Item not found")
    return item

# ❌ DON'T: Careless coding
def get_item(item_id):
    item = db.query(Item).filter(Item.id == item_id).first()
    return item
```

### Frontend Quality Standards
- **User Experience:** Intuitive navigation, clear feedback (loading states, success/error messages)
- **Visual Design:** Consistent styling, appealing Tailwind layouts, proper spacing and typography
- **Accessibility:** Semantic HTML, proper labels, keyboard navigation support
- **Responsiveness:** Works on mobile, tablet, and desktop
- **Performance:** Efficient re-renders, lazy loading where appropriate

**Frontend Code Should:**
```typescript
// ✅ DO: Professional, user-friendly components
export default function ItemList({ items, loading }) {
  if (loading) return <div className="p-4">Loading items...</div>;
  if (items.length === 0) return <div className="p-4 text-gray-500">No items yet</div>;
  
  return (
    <div className="space-y-2">
      {items.map(item => (
        <div key={item.id} className="p-4 bg-white rounded-lg shadow hover:shadow-lg transition">
          <h3 className="font-semibold text-lg">{item.title}</h3>
          <p className="text-gray-600 text-sm">{item.category}</p>
        </div>
      ))}
    </div>
  );
}

// ❌ DON'T: Neglect UX
export default function ItemList({ items }) {
  return <div>{items.map(i => <div>{i.title}</div>)}</div>;
}
```

### API Design Quality
- **Consistent response format:** Always return proper HTTP status codes
- **Meaningful errors:** Return descriptive error messages, not just 500 errors
- **Documentation:** Use docstrings in endpoints; they appear in Swagger UI
- **Versioning consideration:** Plan for API evolution

```python
# ✅ DO: Meaningful error responses
@router.delete("/{item_id}")
def delete_item(item_id: int, db: Session = Depends(get_db)):
    """Delete an item by ID. Returns 404 if not found."""
    item = db.query(Item).filter(Item.id == item_id).first()
    if not item:
        raise HTTPException(status_code=404, detail=f"Item {item_id} not found")
    db.delete(item)
    db.commit()
    return {"message": f"Item {item_id} deleted successfully"}
```

---

## �🚨 Critical Rules

1. **ALWAYS load .env first** in `main.py`: `load_dotenv()` at very top
2. **ALWAYS import Base from database.py** not from anywhere else
3. **ALWAYS use dependency injection** `db: Session = Depends(get_db)`
4. **ALWAYS validate before operating**: Check if item exists before deleting
5. **ALWAYS export schemas** in `schemas/__init__.py`
6. **ALWAYS register routers** in `main.py`
7. **ALWAYS keep frontend types in sync** with backend schemas
8. **NEVER hardcode API URLs** - use `process.env.NEXT_PUBLIC_API_URL`

---

## 📚 Important References

### Backend Docs
- FastAPI: https://fastapi.tiangolo.com/
- SQLAlchemy: https://docs.sqlalchemy.org/
- Pydantic: https://docs.pydantic.dev/

### Frontend Docs
- Next.js: https://nextjs.org/docs
- React: https://react.dev/
- Axios: https://axios-http.com/

### API Testing
- Swagger UI: http://localhost:8000/docs (when backend running)
- ReDoc: http://localhost:8000/redoc

---

## ✅ Verification Checklist

After adding a feature, verify:

- [ ] Model defined in `models/`
- [ ] Model imported in `models/__init__.py`
- [ ] Schemas defined in `schemas/`
- [ ] Schemas imported/exported
- [ ] Router endpoint defined
- [ ] Router registered in `main.py`
- [ ] Database schema created: run `setup-db.bat/sh`
- [ ] Frontend type defined in `lib/types.ts`
- [ ] Frontend API call in `lib/api.ts`
- [ ] Component uses API call
- [ ] API docs show new endpoint: http://localhost:8000/docs
- [ ] Frontend works without errors
- [ ] Database persists data correctly

---

## 🧹 Frontend Cleanup: Disabling the Item Demo After First Feature

Once you've successfully added your **first real feature** to the frontend, the Item demo should be disabled to prevent it from running in your actual application. The Item components remain as reference templates for future development.

### ⚠️ IMPORTANT: What to Comment vs. What to Keep

**KEEP (Don't Delete):**
- ✅ `frontend/app/components/ItemForm.tsx` - Keep as template reference
- ✅ `frontend/app/components/ItemList.tsx` - Keep as template reference

**COMMENT OUT (Disable):**
- 🔇 API functions in `frontend/lib/api.ts` - Comment out: `getItems()`, `createItem()`
- 🔇 Type definitions in `frontend/lib/types.ts` - Comment out: `Item` interface
- 🔇 Item imports in `frontend/app/page.tsx` - Comment out the import statements
- 🔇 Item component usage in `frontend/app/page.tsx` - Comment out where ItemForm and ItemList are rendered

**Example - What to Comment:**

In `frontend/lib/api.ts`:
```typescript
// ❌ COMMENT OUT - Item demo (disabled, use as reference only)
// export const getItems = async () => {
//   const response = await api.get('/items');
//   return response.data;
// };

// export const createItem = async (title: string) => {
//   const response = await api.post('/items', { title });
//   return response.data;
// };
```

In `frontend/app/page.tsx`:
```typescript
// ❌ COMMENT OUT - Item demo components (disabled, use as reference only)
// import ItemForm from './components/ItemForm';
// import ItemList from './components/ItemList';
// import { getItems, createItem } from '@/lib/api';
// import { Item } from '@/lib/types';

// In the component:
// <ItemForm onSuccess={fetchItems} />
// <ItemList items={items} loading={loading} />
```

### Frontend Cleanup Checklist

- [X] **UNCHECKED** = Need to disable Item demo in frontend
- [ ] **CHECKED** = Item demo has been disabled; components remain as reference templates only

**When unchecked:**
1. Comment out API functions in `lib/api.ts` (keep functions, just comment the code)
2. Comment out Item type in `lib/types.ts`
3. Comment out Item imports in `app/page.tsx`
4. Comment out Item component usage in `app/page.tsx`
5. Verify frontend still runs without errors (should display your new feature instead)
6. ✅ Check this box when complete

---

**Last Updated:** 2026-03-31  
**For:** AI Agents & Development Team