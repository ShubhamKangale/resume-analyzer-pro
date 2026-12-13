"""
Database connection helper for AI Resume Analyzer (PostgreSQL / Supabase).
Uses psycopg2. A fresh connection is opened per query, which is the most
reliable setup with Supabase's pooler and free-tier hosting.
"""
import psycopg2
import psycopg2.extras
from config import DATABASE_URL, DB_CONFIG


def get_connection():
    """Return a new PostgreSQL connection. Caller is responsible for closing it."""
    if DATABASE_URL:
        return psycopg2.connect(DATABASE_URL, connect_timeout=15)
    return psycopg2.connect(connect_timeout=15, **DB_CONFIG)


def run_query(query, params=None, fetch=False, fetch_one=False, commit=False):
    """
    Convenience helper to run a query with automatic connection handling.
    - fetch=True returns all rows as list of dicts
    - fetch_one=True returns a single row as dict
    - commit=True commits the transaction (for INSERT/UPDATE/DELETE)
    Returns the new row's id (first column / primary key) for INSERT statements
    when commit=True and not fetching (same behaviour as MySQL lastrowid).
    """
    q = query.strip().rstrip(";")
    is_insert = q.upper().startswith("INSERT")
    wants_id = is_insert and commit and not fetch and not fetch_one
    if wants_id and "RETURNING" not in q.upper():
        q += " RETURNING *"  # first column of every table is its primary key

    conn = get_connection()
    cursor = conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor)
    try:
        cursor.execute(q, params or ())
        result = None
        if fetch_one:
            result = cursor.fetchone()
        elif fetch:
            result = cursor.fetchall()
        elif wants_id:
            row = cursor.fetchone()
            result = next(iter(row.values())) if row else None
        if commit:
            conn.commit()
        return result
    except Exception:
        conn.rollback()
        raise
    finally:
        cursor.close()
        conn.close()
