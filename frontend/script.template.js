document.addEventListener('DOMContentLoaded', () => {
    const translateBtn = document.getElementById('translateBtn');
    const copyBtn = document.getElementById('copyBtn');
    const inputText = document.getElementById('inputText');
    const outputText = document.getElementById('outputText');
    const loading = document.getElementById('loading');

    // CONFIGURATION - Automatically injected by deploy.sh
    const API_URL = '${API_URL}:8000/transform';
    const API_KEY = '${API_KEY}';

    translateBtn.addEventListener('click', async () => {
        const text = inputText.value.trim();
        if (!text) {
            alert('Please enter some text to translate.');
            return;
        }

        // Show loading state
        translateBtn.disabled = true;
        outputText.classList.add('hidden');
        loading.classList.remove('hidden');

        try {
            const response = await fetch(API_URL, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                    'X-API-Key': API_KEY
                },
                body: JSON.stringify({ text }),
            });

            if (!response.ok) {
                const errorData = await response.json();
                throw new Error(errorData.detail || 'API request failed');
            }

            const data = await response.json();

            if (data && data.linkedin_text) {
                outputText.innerText = data.linkedin_text;
                outputText.classList.remove('output-placeholder');
            } else {
                throw new Error('Invalid response from server');
            }
        } catch (error) {
            console.error('Error:', error);
            outputText.innerText = `❌ Error: ${error.message}. Please ensure the backend is running and the API key is correct.`;
            outputText.classList.add('error-text');
        } finally {
            translateBtn.disabled = false;
            loading.classList.add('hidden');
            outputText.classList.remove('hidden');
        }
    });

    copyBtn.addEventListener('click', () => {
        const text = outputText.innerText;
        if (text && !outputText.classList.contains('output-placeholder')) {
            navigator.clipboard.writeText(text).then(() => {
                const originalText = copyBtn.innerText;
                copyBtn.innerText = '✅ Copied!';
                setTimeout(() => {
                    copyBtn.innerText = originalText;
                }, 2000);
            });
        }
    });
});
