from flask import Flask, jsonify
import os
import socket

app = Flask(__name__)

# Get version from environment variable, default to "1.0.0"
VERSION = os.environ.get('APP_VERSION', '1.0.0')
HOSTNAME = socket.gethostname()

@app.route('/')
def home():
    return f"""
    <!DOCTYPE html>
    <html>
    <head>
        <title>Zero Downtime Demo App</title>
        <style>
            body {{
                font-family: Arial, sans-serif;
                display: flex;
                justify-content: center;
                align-items: center;
                height: 100vh;
                margin: 0;
                background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            }}
            .container {{
                text-align: center;
                background: white;
                padding: 50px;
                border-radius: 10px;
                box-shadow: 0 10px 25px rgba(0,0,0,0.2);
            }}
            h1 {{
                color: #333;
                margin-bottom: 20px;
            }}
            .version {{
                font-size: 48px;
                color: #667eea;
                font-weight: bold;
                margin: 20px 0;
            }}
            .info {{
                color: #666;
                margin-top: 20px;
            }}
        </style>
    </head>
    <body>
        <div class="container">
            <h1>🚀 Zero Downtime Deployment Demo</h1>
            <div class="version">Version {VERSION}</div>
            <div class="info">
                <p><strong>Hostname:</strong> {HOSTNAME}</p>
                <p><strong>Status:</strong> ✅ Running</p>
            </div>
        </div>
    </body>
    </html>
    """

@app.route('/health')
def health():
    """Health check endpoint for Kubernetes probes"""
    return jsonify({
        'status': 'healthy',
        'version': VERSION,
        'hostname': HOSTNAME
    }), 200

@app.route('/ready')
def ready():
    """Readiness check endpoint"""
    return jsonify({
        'status': 'ready',
        'version': VERSION
    }), 200

@app.route('/api/version')
def version():
    """API endpoint to get version info"""
    return jsonify({
        'version': VERSION,
        'hostname': HOSTNAME,
        'app': 'zero-downtime-demo'
    })

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=8080, debug=False)
