import os
import time
import psycopg
from flask import Flask, jsonify, request

app = Flask(__name__)

def get_db_connection():
    return psycopg.connect(
        host=os.getenv("DB_HOST", "db"),
        port=os.getenv("DB_PORT", "5432"),
        dbname=os.getenv("DB_NAME", "devopsdb"),
        user=os.getenv("DB_USER", "devopsuser"),
        password=os.getenv("DB_PASSWORD", "devopspass")
    )

def init_db():
    for attempt in range(10):
        try:
            with get_db_connection() as conn:
                conn.execute("""
                    CREATE TABLE IF NOT EXISTS messages (
                        id SERIAL PRIMARY KEY,
                        message TEXT NOT NULL
                    )
                """)
            print("Database connected successfully!")
            return
        except psycopg.OperationalError:
            print("Waiting for database...")
            time.sleep(3)

    raise RuntimeError("Could not connect to database")

@app.route("/")
def home():
    return "Hello! CI/CD Pipeline is working."

@app.route("/api/health")
def health():
    return jsonify({
        "status": "success",
        "message": "Backend connected successfully!"
    })

@app.route("/api/messages", methods=["POST"])
def save_message():
    data = request.get_json()
    message = data.get("message", "").strip() if data else ""

    if not message:
        return jsonify({"error": "Message cannot be empty"}), 400

    with get_db_connection() as conn:
        conn.execute(
            "INSERT INTO messages (message) VALUES (%s)",
            (message,)
        )

    return jsonify({"message": "Message saved successfully!"}), 201

@app.route("/api/messages", methods=["GET"])
def get_messages():
    with get_db_connection() as conn:
        rows = conn.execute(
            "SELECT id, message FROM messages ORDER BY id"
        ).fetchall()

    return jsonify([
        {"id": row[0], "message": row[1]}
        for row in rows
    ])

if __name__ == "__main__":
    init_db()
    app.run(host="0.0.0.0", port=5000)
