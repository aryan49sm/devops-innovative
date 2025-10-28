"""
Processors package initialization
"""

from .pdf_processor import extract_text_from_pdf
from .script_generator import generate_podcast_script
from .audio_generator import generate_and_merge_audio

__all__ = [
    'extract_text_from_pdf',
    'generate_podcast_script',
    'generate_and_merge_audio'
]
