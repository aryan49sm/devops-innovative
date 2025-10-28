"""
Script Generator Module
Generates podcast scripts using Google Gemini API
"""

import requests
import time
import re

def generate_podcast_script(paper_text, gemini_api_key):
    """
    Generate podcast script from research paper text
    
    Args:
        paper_text (str): Extracted text from research paper
        gemini_api_key (str): Google Gemini API key
    
    Returns:
        list: List of script segments with speaker and text
    """
    try:
        # Truncate text if too long (Gemini has token limits)
        max_chars = 15000
        if len(paper_text) > max_chars:
            print(f"   ⚠️ Truncating text from {len(paper_text)} to {max_chars} characters")
            paper_text = paper_text[:max_chars]
        
        # Create prompt for podcast script generation
        prompt = f"""You are an expert podcast script writer. Create an engaging podcast script based on this research paper.

The podcast has 3 speakers:
- Matthew (Host): Professional, enthusiastic, guides the discussion (US accent)
- Justin (Learner): Curious, asks questions, friendly (UK accent)
- Joanna (Expert): Knowledgeable, provides insights, detailed (Australian accent)

Create a natural conversation with 8-12 exchanges. Make it engaging and educational.

Format each line as:
SPEAKER: dialogue text

Research Paper:
{paper_text}

Generate the podcast script:"""
        
        # Call Gemini API
        print("   🤖 Calling Gemini API...")
        script_text = call_gemini_api(prompt, gemini_api_key)
        
        if not script_text:
            raise Exception("Gemini API returned empty response")
        
        # Parse script into segments
        segments = parse_script(script_text)
        
        print(f"   ✅ Parsed {len(segments)} dialogue segments")
        
        return segments
    
    except Exception as e:
        print(f"   ❌ Script generation error: {str(e)}")
        raise Exception(f"Failed to generate script: {str(e)}")

def call_gemini_api(prompt, api_key, max_retries=3):
    """
    Call Google Gemini API with retry logic
    
    Args:
        prompt (str): Text prompt for generation
        api_key (str): Gemini API key
        max_retries (int): Maximum number of retry attempts
    
    Returns:
        str: Generated text response
    """
    # Updated to use Gemini 2.5 Flash (1.5 is deprecated)
    url = f"https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key={api_key}"
    
    headers = {
        'Content-Type': 'application/json'
    }
    
    payload = {
        "contents": [{
            "parts": [{
                "text": prompt
            }]
        }],
        "generationConfig": {
            "temperature": 0.7,
            "maxOutputTokens": 4096,
            "topP": 0.8,
            "topK": 40
        }
    }
    
    for attempt in range(max_retries):
        try:
            print(f"   🔄 API attempt {attempt + 1}/{max_retries}")
            
            response = requests.post(url, json=payload, headers=headers, timeout=60)
            
            if response.status_code == 200:
                result = response.json()
                
                if 'candidates' in result and len(result['candidates']) > 0:
                    # Handle different response formats for Gemini 2.5
                    candidate = result['candidates'][0]
                    
                    # Try different response structures
                    if "content" in candidate and "parts" in candidate["content"]:
                        text = candidate["content"]["parts"][0].get("text", "")
                    elif "output" in candidate:
                        text = candidate["output"]
                    elif "text" in candidate:
                        text = candidate["text"]
                    else:
                        # Fallback: convert entire candidate to string
                        text = str(candidate)
                    
                    print(f"   ✅ API success! Generated {len(text)} characters")
                    return text
                else:
                    print(f"   ⚠️ No candidates in response")
            
            elif response.status_code == 429:
                # Rate limit - wait and retry
                wait_time = (attempt + 1) * 10
                print(f"   ⏳ Rate limited. Waiting {wait_time}s...")
                time.sleep(wait_time)
            
            else:
                print(f"   ❌ API error: {response.status_code} - {response.text}")
                
        except requests.Timeout:
            print(f"   ⏰ Request timeout on attempt {attempt + 1}")
            if attempt < max_retries - 1:
                time.sleep(5)
        
        except Exception as e:
            print(f"   ❌ Request error: {str(e)}")
            if attempt < max_retries - 1:
                time.sleep(5)
    
    raise Exception("Failed to get response from Gemini API after retries")

def parse_script(script_text):
    """
    Parse script text into structured segments
    
    Args:
        script_text (str): Raw script text from Gemini
    
    Returns:
        list: List of dicts with 'speaker' and 'text' keys
    """
    segments = []
    
    # Split by lines
    lines = script_text.strip().split('\n')
    
    for line in lines:
        line = line.strip()
        if not line:
            continue
        
        # Match pattern: "SPEAKER: text" or "Speaker: text"
        match = re.match(r'^(Matthew|Justin|Joanna|MATTHEW|JUSTIN|JOANNA|Host|Learner|Expert):\s*(.+)$', line, re.IGNORECASE)
        
        if match:
            speaker_raw = match.group(1).strip()
            text = match.group(2).strip()
            
            # Normalize speaker names
            speaker_lower = speaker_raw.lower()
            if speaker_lower in ['matthew', 'host']:
                speaker = 'Matthew'
                accent = 'com'  # US English
            elif speaker_lower in ['justin', 'learner']:
                speaker = 'Justin'
                accent = 'co.uk'  # UK English
            elif speaker_lower in ['joanna', 'expert']:
                speaker = 'Joanna'
                accent = 'com.au'  # Australian English
            else:
                continue  # Skip unknown speakers
            
            segments.append({
                'speaker': speaker,
                'text': text,
                'accent': accent
            })
    
    # If no segments found, try alternative parsing
    if not segments:
        print("   ⚠️ Standard parsing failed, trying alternative method...")
        segments = fallback_parse_script(script_text)
    
    return segments

def fallback_parse_script(script_text):
    """
    Fallback parsing method for script text
    
    Args:
        script_text (str): Raw script text
    
    Returns:
        list: List of script segments
    """
    # Create a simple script if parsing fails
    segments = [
        {
            'speaker': 'Matthew',
            'text': "Welcome to our podcast! Today we're discussing an fascinating research paper.",
            'accent': 'com'
        },
        {
            'speaker': 'Justin',
            'text': "I'm excited to learn about this topic. What are the key findings?",
            'accent': 'co.uk'
        },
        {
            'speaker': 'Joanna',
            'text': script_text[:500] if len(script_text) > 500 else script_text,
            'accent': 'com.au'
        }
    ]
    
    return segments
