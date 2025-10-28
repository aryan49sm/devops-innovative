"""
Backend Service - Microservice 2
Handles PDF processing, script generation, and audio creation
"""

import os
import io
import tempfile
from flask import Flask, request, send_file, jsonify
from werkzeug.utils import secure_filename

from processors.pdf_processor import extract_text_from_pdf
from processors.script_generator import generate_podcast_script
from processors.audio_generator import generate_and_merge_audio

app = Flask(__name__)

# Configuration
GEMINI_API_KEY = os.getenv('GEMINI_API_KEY', '')
ALLOWED_EXTENSIONS = {'pdf'}

def allowed_file(filename):
    """Check if file extension is allowed"""
    return '.' in filename and filename.rsplit('.', 1)[1].lower() in ALLOWED_EXTENSIONS

@app.route('/health')
def health():
    """Health check endpoint"""
    return jsonify({'status': 'healthy', 'service': 'backend'}), 200

@app.route('/generate-podcast', methods=['POST'])
def generate_podcast():
    """
    Main endpoint for podcast generation
    Processes: PDF -> Text -> Script -> Audio -> Merged Audio
    """
    try:
        print("=" * 80)
        print("🚀 Starting podcast generation process...")
        print("=" * 80)
        
        # Step 1: Validate request
        if 'pdf' not in request.files:
            return jsonify({'error': 'No PDF file provided'}), 400
        
        file = request.files['pdf']
        
        if file.filename == '':
            return jsonify({'error': 'No file selected'}), 400
        
        if not allowed_file(file.filename):
            return jsonify({'error': 'Only PDF files are allowed'}), 400
        
        filename = secure_filename(file.filename)
        print(f"📄 Processing PDF: {filename}")
        
        # Step 2: Extract text from PDF
        print("\n[STEP 1/4] 📖 Extracting text from PDF...")
        pdf_content = file.read()
        text = extract_text_from_pdf(pdf_content)
        
        if not text or len(text) < 100:
            return jsonify({'error': 'Could not extract sufficient text from PDF'}), 400
        
        print(f"✅ Extracted {len(text)} characters")
        print(f"📝 Preview: {text[:200]}...")
        
        # Step 3: Generate podcast script
        print("\n[STEP 2/4] ✍️ Generating podcast script with Gemini AI...")
        if not GEMINI_API_KEY:
            return jsonify({'error': 'GEMINI_API_KEY not configured'}), 500
        
        script = generate_podcast_script(text, GEMINI_API_KEY)
        
        if not script:
            return jsonify({'error': 'Failed to generate script'}), 500
        
        print(f"✅ Generated script with {len(script)} segments")
        
        # Step 4: Generate and merge audio
        print("\n[STEP 3/4] 🎙️ Generating audio with gTTS...")
        print("[STEP 4/4] 🎵 Merging audio segments...")
        
        audio_data = generate_and_merge_audio(script)
        
        if not audio_data:
            return jsonify({'error': 'Failed to generate audio'}), 500
        
        print(f"✅ Generated audio file: {len(audio_data)} bytes")
        
        print("\n" + "=" * 80)
        print("🎉 SUCCESS! Podcast generated successfully!")
        print("=" * 80 + "\n")
        
        # Return audio file
        return send_file(
            io.BytesIO(audio_data),
            mimetype='audio/mpeg',
            as_attachment=True,
            download_name='podcast.mp3'
        )
    
    except Exception as e:
        print(f"\n❌ ERROR: {str(e)}")
        import traceback
        traceback.print_exc()
        return jsonify({'error': f'Processing failed: {str(e)}'}), 500

if __name__ == '__main__':
    port = int(os.getenv('PORT', 8000))
    print(f"\n🚀 Backend Service starting on port {port}")
    print(f"📌 Gemini API Key configured: {'Yes' if GEMINI_API_KEY else 'No'}")
    app.run(host='0.0.0.0', port=port, debug=False)
