"""
Audio Generator Module
Generates audio from script segments using gTTS and merges them
"""

import io
import tempfile
import os
from gtts import gTTS
from pydub import AudioSegment
from pydub.utils import which

# Set ffmpeg path for pydub (required for audio processing)
# pydub will auto-detect if ffmpeg is in PATH

def generate_and_merge_audio(script_segments):
    """
    Generate audio for each segment and merge into final podcast
    
    Args:
        script_segments (list): List of script segments with speaker and text
    
    Returns:
        bytes: Merged audio file as MP3 bytes
    """
    try:
        print(f"   🎙️ Generating audio for {len(script_segments)} segments...")
        
        audio_segments = []
        
        # Generate audio for each segment
        for idx, segment in enumerate(script_segments, 1):
            speaker = segment['speaker']
            text = segment['text']
            accent = segment.get('accent', 'com')  # Default to US English
            
            print(f"   🎤 [{idx}/{len(script_segments)}] {speaker}: {text[:50]}...")
            
            # Generate speech with gTTS
            tts = gTTS(text=text, lang='en', tld=accent, slow=False)
            
            # Save to temporary buffer
            audio_buffer = io.BytesIO()
            tts.write_to_fp(audio_buffer)
            audio_buffer.seek(0)
            
            # Load audio segment
            audio_seg = AudioSegment.from_file(audio_buffer, format="mp3")
            
            # Add slight pause between speakers (500ms)
            silence = AudioSegment.silent(duration=500)
            
            audio_segments.append(audio_seg)
            audio_segments.append(silence)
        
        print(f"   ✅ Generated {len(script_segments)} audio segments")
        print(f"   🔗 Merging audio segments...")
        
        # Merge all segments
        if not audio_segments:
            raise Exception("No audio segments generated")
        
        final_audio = audio_segments[0]
        for seg in audio_segments[1:]:
            final_audio += seg
        
        # Export to bytes
        output_buffer = io.BytesIO()
        final_audio.export(output_buffer, format="mp3", bitrate="128k")
        output_buffer.seek(0)
        
        audio_data = output_buffer.read()
        
        print(f"   ✅ Merged audio: {len(audio_data)} bytes (~{len(audio_data)//1024}KB)")
        
        return audio_data
    
    except Exception as e:
        print(f"   ❌ Audio generation error: {str(e)}")
        
        # Try fallback without pydub if it fails
        try:
            print("   🔄 Trying fallback audio generation...")
            return generate_audio_fallback(script_segments)
        except Exception as fallback_error:
            print(f"   ❌ Fallback also failed: {str(fallback_error)}")
            raise Exception(f"Failed to generate audio: {str(e)}")

def generate_audio_fallback(script_segments):
    """
    Fallback audio generation without pydub merging
    Just concatenates MP3 files
    
    Args:
        script_segments (list): List of script segments
    
    Returns:
        bytes: Concatenated audio data
    """
    print("   ⚠️ Using fallback method (simple concatenation)")
    
    all_audio_data = b''
    
    for idx, segment in enumerate(script_segments, 1):
        text = segment['text']
        accent = segment.get('accent', 'com')
        
        print(f"   🎤 [{idx}/{len(script_segments)}] Generating segment...")
        
        tts = gTTS(text=text, lang='en', tld=accent, slow=False)
        
        audio_buffer = io.BytesIO()
        tts.write_to_fp(audio_buffer)
        audio_buffer.seek(0)
        
        all_audio_data += audio_buffer.read()
    
    return all_audio_data
