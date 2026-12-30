"""Simple Flask application for the DevOps project."""
import json
import os
import socket
from datetime import datetime, timezone
from pathlib import Path

from flask import Flask, jsonify

app = Flask(__name__)

# Where application data is stored. Can be overridden with an environment variable.
BASE_DIR = Path(__file__).resolve().parent
DATA_DIR = Path(os.environ.get("DATA_DIR", BASE_DIR / "data"))
NOTES_FILE = DATA_DIR / "notes.json"
VISITS_FILE = DATA_DIR / "visits.json"

SAMPLE_NOTES = [
    {"id": 1, "task": "Create custom VPC", "status": "done"},
    {"id": 2, "task": "Launch EC2 instance", "status": "done"},
    {"id": 3, "task": "Install Docker", "status": "done"},
    {"id": 4, "task": "Containerize Flask app", "status": "in-progress"},
    {"id": 5, "task": "Back up data to S3", "status": "pending"},
]


def now_iso():
    return datetime.now(timezone.utc).isoformat(timespec="seconds")


def init_data():
    """Create the data folder and sample files if they don't exist yet."""
    DATA_DIR.mkdir(parents=True, exist_ok=True)
    if not NOTES_FILE.exists():
        NOTES_FILE.write_text(json.dumps(SAMPLE_NOTES, indent=2))
    if not VISITS_FILE.exists():
        VISITS_FILE.write_text(json.dumps({"visits": 0, "last_visit": None}, indent=2))


def increment_visits():
    """Read the counter file, add 1, write it back, return the new count."""
    data = json.loads(VISITS_FILE.read_text())
    data["visits"] += 1
    data["last_visit"] = now_iso()
    VISITS_FILE.write_text(json.dumps(data, indent=2))
    return data["visits"]


init_data()


@app.route("/")
def home():
    visits = increment_visits()
    hostname = socket.gethostname()
    return (
        "<html><head><title>DevOps Flask App</title></head>"
        "<body style='font-family: sans-serif; max-width: 700px; margin: 40px auto;'>"
        "<h1>Dockerized Flask App on AWS EC2</h1>"
        "<p>Deployed in a custom VPC with S3 backups via an IAM role.</p>"
        f"<p><b>Visit count:</b> {visits}</p>"
        f"<p><b>Served by host:</b> {hostname}</p>"
        "<p><a href='/about'>About</a> | <a href='/health'>Health</a> | "
        "<a href='/data'>Data</a></p>"
        "</body></html>"
    )


@app.route("/about")
def about():
    return jsonify(
        app="devops-flask-app",
        version="1.0.0",
        description="Sample app for a DevOps portfolio project",
        stack=["AWS VPC", "EC2", "IAM", "S3", "Docker", "Flask", "Bash"],
    )


@app.route("/health")
def health():
    return jsonify(
        status="healthy",
        timestamp=now_iso(),
        data_dir_ok=DATA_DIR.is_dir(),
    ), 200


@app.route("/data")
def show_data():
    return jsonify(json.loads(NOTES_FILE.read_text()))


if __name__ == "__main__":
    # 0.0.0.0 = listen on all network interfaces, not just localhost.
    app.run(host="0.0.0.0", port=5000)
