"""
Frontend Service - Microservice 1
Provides web UI for PDF upload and podcast download
"""

import os
import requests
from flask import Flask, render_template, request, send_file, jsonify
from werkzeug.utils import secure_filename
import io

app = Flask(__name__)

# Configuration
BACKEND_URL = os.getenv('BACKEND_URL', 'http://backend-service:8000')
ALLOWED_EXTENSIONS = {'pdf'}
MAX_FILE_SIZE = 10 * 1024 * 1024  # 10MB

def allowed_file(filename):
    """Check if file extension is allowed"""
    return '.' in filename and filename.rsplit('.', 1)[1].lower() in ALLOWED_EXTENSIONS

@app.route('/')
def index():
    """Render main page"""
    return render_template('index.html')

@app.route('/health')
def health():
    """Health check endpoint"""
    return jsonify({'status': 'healthy', 'service': 'frontend'}), 200

@app.route('/generate-podcast', methods=['POST'])
def generate_podcast():
    """
    Handle podcast generation request
    Forwards PDF to backend service and returns audio file
    """
    try:
        # Check if file is present
        if 'pdf' not in request.files:
            return jsonify({'error': 'No PDF file provided'}), 400
        
        file = request.files['pdf']
        
        # Check if file is selected
        if file.filename == '':
            return jsonify({'error': 'No file selected'}), 400
        
        # Validate file type
        if not allowed_file(file.filename):
            return jsonify({'error': 'Only PDF files are allowed'}), 400
        
        # Check file size
        file.seek(0, os.SEEK_END)
        file_size = file.tell()
        file.seek(0)
        
        if file_size > MAX_FILE_SIZE:
            return jsonify({'error': 'File size exceeds 10MB limit'}), 400
        
        if file_size == 0:
            return jsonify({'error': 'File is empty'}), 400
        
        # Prepare file for sending to backend
        filename = secure_filename(file.filename)
        files = {'pdf': (filename, file.read(), 'application/pdf')}
        
        # Call backend service
        print(f"Sending PDF to backend: {BACKEND_URL}/generate-podcast")
        response = requests.post(
            f"{BACKEND_URL}/generate-podcast",
            files=files,
            timeout=300  # 5 minutes timeout
        )
        
        # Check response status
        if response.status_code == 200:
            # Return audio file
            audio_data = response.content
            return send_file(
                io.BytesIO(audio_data),
                mimetype='audio/mpeg',
                as_attachment=True,
                download_name='podcast.mp3'
            )
        else:
            error_msg = response.json().get('error', 'Backend processing failed')
            return jsonify({'error': error_msg}), response.status_code
    
    except requests.Timeout:
        return jsonify({'error': 'Request timeout. Processing took too long.'}), 504
    except requests.RequestException as e:
        print(f"Backend request error: {str(e)}")
        return jsonify({'error': f'Failed to connect to backend service: {str(e)}'}), 503
    except Exception as e:
        print(f"Unexpected error: {str(e)}")
        return jsonify({'error': f'An unexpected error occurred: {str(e)}'}), 500

if __name__ == '__main__':
    port = int(os.getenv('PORT', 5000))
    app.run(host='0.0.0.0', port=port, debug=False)
