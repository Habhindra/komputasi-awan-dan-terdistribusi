"""
Tugas 12 - Aplikasi Flask sederhana untuk dideploy ke platform PaaS.
"""
import os
from datetime import datetime
from flask import Flask, jsonify, render_template_string

app = Flask(__name__)

# Sesuaikan dengan info kelompok kalian
NAMA_KELOMPOK = "Kelompok PaperX"
ANGGOTA = ["Rizqullah Izzul Ibad", "Habhindra Dzaky Alghifary", "Efran Gustine Yulianto"]

HTML_TEMPLATE = """
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <title>{{ nama_kelompok }} - PaaS Demo</title>
    <style>
        body { font-family: Arial, sans-serif; max-width: 600px; margin: 50px auto; padding: 20px; background: #f4f4f9; }
        .card { background: white; padding: 25px; border-radius: 8px; box-shadow: 0 2px 5px rgba(0,0,0,0.1); }
        h1 { color: #333; margin-top: 0; }
        ul { line-height: 1.8; }
        .badge { display: inline-block; background: #28a745; color: white; padding: 4px 10px; border-radius: 12px; font-size: 0.9em; }
    </style>
</head>
<body>
    <div class="card">
        <h1>{{ nama_kelompok }}</h1>
        <p><span class="badge">Status: Running (PaaS)</span></p>
        <p><strong>Waktu Server (UTC):</strong> {{ waktu_server }}</p>
        <p><strong>Anggota Kelompok:</strong></p>
        <ul>
            {% for member in anggota %}
                <li>{{ member }}</li>
            {% endfor %}
        </ul>
        <p>Cek status aplikasi: <a href="/health">/health</a></p>
    </div>
</body>
</html>
"""

@app.route("/")
def index():
    waktu_sekarang = datetime.utcnow().strftime("%Y-%m-%d %H:%M:%S UTC")
    return render_template_string(
        HTML_TEMPLATE,
        nama_kelompok=NAMA_KELOMPOK,
        anggota=ANGGOTA,
        waktu_server=waktu_sekarang,
    )

@app.route("/health")
def health():
    return jsonify({
        "status": "healthy",
        "service": "PaperX PaaS Demo",
        "timestamp": datetime.utcnow().isoformat() + "Z"
    }), 200

if __name__ == "__main__":
    port = int(os.environ.get("PORT", 5000))
    app.run(host="0.0.0.0", port=port)
