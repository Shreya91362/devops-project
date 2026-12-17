from flask import Flask, render_template, jsonify
import psutil
import os
import time

app = Flask(__name__)

APP_NAME = os.getenv("APP_NAME", "Server Health Monitor")

@app.route("/")
def home():

    cpu = psutil.cpu_percent(interval=1)
    memory = psutil.virtual_memory().percent
    disk = psutil.disk_usage("/").percent

    uptime_seconds = int(time.time() - psutil.boot_time())

    hours = uptime_seconds // 3600
    minutes = (uptime_seconds % 3600) // 60

    uptime = f"{hours} hours, {minutes} minutes"

    return render_template(
        "index.html",
        app_name=APP_NAME,
        cpu=cpu,
        memory=memory,
        disk=disk,
        uptime=uptime
    )

@app.route("/health")
def health():

    return jsonify({
        "status": "healthy",
        "application": APP_NAME
    }), 200

if __name__ == "__main__":
    app.run(
        host="127.0.0.1",
        port=int(os.getenv("APP_PORT", "8000"))
    )
