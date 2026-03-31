"""
Database schema initialization script.
Creates all tables defined in the ORM models directly without migrations.
This uses SQLAlchemy's metadata.create_all() to push schema to the database.
"""

import os
import sys
from dotenv import load_dotenv
from sqlalchemy import text, inspect

# Load environment variables
load_dotenv()

# Import database engine and models
from app.db.database import engine
from app.models import Base
# Import all model classes to register them with Base.metadata
from app.models.item import Item


def check_connection():
    """Test database connection."""
    try:
        with engine.connect() as conn:
            result = conn.execute(text("SELECT 1"))
            result.fetchone()
        print("✓ Database connection successful")
        return True
    except Exception as e:
        print(f"✗ Database connection failed: {e}")
        return False


def get_existing_tables():
    """Get list of existing tables in the database."""
    inspector = inspect(engine)
    return inspector.get_table_names()


def drop_schema():
    """
    Drop all existing tables from the database.
    Clears the schema completely before recreating it.
    """
    try:
        existing_tables = get_existing_tables()
        if existing_tables:
            print(f"Dropping {len(existing_tables)} existing table(s)...")
            Base.metadata.drop_all(bind=engine)
            print(f"✓ All tables dropped")
        else:
            print("No existing tables to drop")
        return True
    except Exception as e:
        print(f"✗ Failed to drop schema: {e}")
        import traceback
        traceback.print_exc()
        return False


def create_schema():
    """
    Create all tables defined in the ORM models.
    Drops existing tables first, then creates fresh schema.
    """
    try:
        # Drop existing schema
        if not drop_schema():
            return False
        
        print()
        
        # Create all tables from ORM models
        Base.metadata.create_all(bind=engine)
        
        existing_tables = get_existing_tables()
        
        # Show results
        if existing_tables:
            print(f"\n✓ Created {len(existing_tables)} new table(s):")
            for table in sorted(existing_tables):
                print(f"  - {table}")
        else:
            print("\n⚠ No tables were created")
            return False
        
        print(f"\nDatabase schema:")
        for table in sorted(existing_tables):
            inspector = inspect(engine)
            columns = inspector.get_columns(table)
            print(f"\n  {table}:")
            for col in columns:
                print(f"    - {col['name']}: {col['type']}")
        
        return True
    except Exception as e:
        print(f"✗ Failed to create schema: {e}")
        import traceback
        traceback.print_exc()
        return False


def main():
    """Main schema initialization routine."""
    print("=" * 60)
    print("Database Schema Initialization (Fresh Reset)")
    print("=" * 60)
    print()
    
    # Check connection
    if not check_connection():
        print("\n✗ Cannot proceed without database connection")
        return False
    
    print()
    
    # Create schema (will drop all existing tables first)
    if not create_schema():
        return False
    
    print()
    print("=" * 60)
    print("✓ Database schema successfully reset and recreated!")
    print("=" * 60)
    return True


if __name__ == "__main__":
    success = main()
    sys.exit(0 if success else 1)
