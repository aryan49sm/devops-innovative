"""
PDF Processor Module
Extracts text content from PDF files
"""

import io
from PyPDF2 import PdfReader

def extract_text_from_pdf(pdf_content):
    """
    Extract text from PDF file content
    
    Args:
        pdf_content (bytes): PDF file content
    
    Returns:
        str: Extracted text content
    """
    try:
        # Create PDF reader from bytes
        pdf_file = io.BytesIO(pdf_content)
        pdf_reader = PdfReader(pdf_file)
        
        # Extract text from all pages
        text = ""
        total_pages = len(pdf_reader.pages)
        
        print(f"   📄 Total pages: {total_pages}")
        
        for page_num, page in enumerate(pdf_reader.pages, 1):
            page_text = page.extract_text()
            text += page_text + "\n\n"
            
            if page_num % 5 == 0:
                print(f"   ⏳ Processed {page_num}/{total_pages} pages...")
        
        # Clean up text
        text = text.strip()
        
        # Remove excessive whitespace
        import re
        text = re.sub(r'\n\s*\n', '\n\n', text)
        text = re.sub(r' +', ' ', text)
        
        return text
    
    except Exception as e:
        print(f"   ❌ PDF extraction error: {str(e)}")
        raise Exception(f"Failed to extract text from PDF: {str(e)}")
