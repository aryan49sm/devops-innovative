// Frontend JavaScript for Podcast Generator

const uploadForm = document.getElementById('uploadForm');
const pdfFileInput = document.getElementById('pdfFile');
const fileNameDisplay = document.getElementById('fileName');
const generateBtn = document.getElementById('generateBtn');

const uploadSection = document.getElementById('uploadSection');
const loadingSection = document.getElementById('loadingSection');
const resultSection = document.getElementById('resultSection');
const errorSection = document.getElementById('errorSection');

const audioPlayer = document.getElementById('audioPlayer');
const downloadBtn = document.getElementById('downloadBtn');
const errorMessage = document.getElementById('errorMessage');

// Display selected file name
pdfFileInput.addEventListener('change', function() {
    if (this.files && this.files[0]) {
        fileNameDisplay.textContent = `Selected: ${this.files[0].name}`;
    } else {
        fileNameDisplay.textContent = '';
    }
});

// Handle form submission
uploadForm.addEventListener('submit', async function(e) {
    e.preventDefault();
    
    const file = pdfFileInput.files[0];
    if (!file) {
        alert('Please select a PDF file');
        return;
    }
    
    // Validate file type
    if (!file.name.toLowerCase().endsWith('.pdf')) {
        alert('Please select a PDF file');
        return;
    }
    
    // Validate file size (10MB)
    if (file.size > 10 * 1024 * 1024) {
        alert('File size must be less than 10MB');
        return;
    }
    
    // Show loading section
    uploadSection.style.display = 'none';
    loadingSection.style.display = 'block';
    
    // Animate progress steps
    animateProgressSteps();
    
    // Prepare form data
    const formData = new FormData();
    formData.append('pdf', file);
    
    try {
        // Send request to backend
        const response = await fetch('/generate-podcast', {
            method: 'POST',
            body: formData
        });
        
        if (response.ok) {
            // Get audio blob
            const audioBlob = await response.blob();
            const audioUrl = URL.createObjectURL(audioBlob);
            
            // Set audio player source
            audioPlayer.src = audioUrl;
            
            // Set download button
            downloadBtn.href = audioUrl;
            
            // Show result section
            loadingSection.style.display = 'none';
            resultSection.style.display = 'block';
        } else {
            // Handle error
            const errorData = await response.json();
            showError(errorData.error || 'Failed to generate podcast');
        }
    } catch (error) {
        console.error('Error:', error);
        showError('Network error. Please check your connection and try again.');
    }
});

// Animate progress steps
function animateProgressSteps() {
    const steps = document.querySelectorAll('.step');
    let currentStep = 0;
    
    const interval = setInterval(() => {
        if (currentStep < steps.length) {
            steps[currentStep].classList.add('active');
            currentStep++;
        } else {
            clearInterval(interval);
        }
    }, 30000); // 30 seconds per step (approximate)
}

// Show error message
function showError(message) {
    errorMessage.textContent = message;
    loadingSection.style.display = 'none';
    errorSection.style.display = 'block';
}

// Reset form
function resetForm() {
    uploadForm.reset();
    fileNameDisplay.textContent = '';
    
    uploadSection.style.display = 'block';
    loadingSection.style.display = 'none';
    resultSection.style.display = 'none';
    errorSection.style.display = 'none';
    
    // Reset progress steps
    const steps = document.querySelectorAll('.step');
    steps.forEach((step, index) => {
        if (index === 0) {
            step.classList.add('active');
        } else {
            step.classList.remove('active');
        }
    });
}
