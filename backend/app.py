from flask import Flask, jsonify

app = Flask(__name__)

@app.route("/")
def home():
    return "Hello! CI/CD Pipeline is working."

@app.route("/api/health")
def health():
    return jsonify({
        "status": "success",
        "message": "Backend connected successfully!"
    })

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
