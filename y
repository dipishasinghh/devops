
from flask import Flask, jsonify, request
import psycopg
import os

app = Flask(__name__)

# Database configuration
DB_CONFIG = {
    "host": os.getenv("DB_HOST", "localhost"),
    "port": os.getenv("DB_PORT", "5432"),
    "dbname": os.getenv("DB_NAME", "connectdb"),
    "user": os.getenv("DB_USER", "connectuser"),
    "password": os.getenv("DB_PASSWORD", "connectpass")
}


# Connect to database
def get_db_connection():
    return psycopg.connect(**DB_CONFIG)


# Create database table
def init_db():
    with get_db_connection() as conn:
        conn.execute("""
            CREATE TABLE IF NOT EXISTS messages (
                id SERIAL PRIMARY KEY,
                message TEXT NOT NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        """)


@app.route("/")
def home():
    return "Hello! CI/CD Pipeline is working."


@app.route("/api/health")
def health():
    return jsonify({
        "status": "success",
        "message": "Backend connected successfully!"
    })


# Check database connection
@app.route("/api/db-check")
def db_check():
    try:
        with get_db_connection() as conn:
            conn.execute("SELECT 1")

        return jsonify({
            "status": "success",
            "message": "Database connected successfully!"
        })

    except Exception as e:
        return jsonify({
            "status": "error",
            "message": str(e)
        }), 500


# Save message in database
@app.route("/api/messages", methods=["POST"])
def add_message():
    data = request.get_json(silent=True) or {}
    message = data.get("message", "").strip()

    if not message:
        return jsonify({"error": "Message is required"}), 400

    with get_db_connection() as conn:
        row = conn.execute(
            """
            INSERT INTO messages (message)
            VALUES (%s)
            RETURNING id, message, created_at
            """,
            (message,)
        ).fetchone()

    return jsonify({
        "id": row[0],
        "message": row[1],
        "created_at": row[2].isoformat()
    }), 201


# Retrieve messages from database
@app.route("/api/messages", methods=["GET"])
def get_messages():
    with get_db_connection() as conn:
        rows = conn.execute("""
            SELECT id, message, created_at
            FROM messages
            ORDER BY id DESC
        """).fetchall()

    return jsonify([
        {
            "id": row[0],
            "message": row[1],
            "created_at": row[2].isoformat()
        }
        for row in rows
    ])


if __name__ == "__main__":
    init_db()
    app.run(host="0.0.0.0", port=5000)
