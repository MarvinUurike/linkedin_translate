from fastapi import FastAPI, HTTPException, Security, Depends
from fastapi.security import APIKeyHeader
from pydantic import BaseModel
from inference import translate_to_linkedin
import time
from fastapi.middleware.cors import CORSMiddleware
import os
from dotenv import load_dotenv

# Load environment variables
load_dotenv()

# Security
API_KEY = os.getenv("API_KEY", "default-secret-key")
api_key_header = APIKeyHeader(name="X-API-Key")

async def get_api_key(api_key: str = Security(api_key_header)):
    if api_key == API_KEY:
        return api_key
    raise HTTPException(status_code=403, detail="Could not validate credentials")

app = FastAPI(title="LinkedIn Post Translator API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # later restrict to S3 bucket domain
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

class TranslationRequest(BaseModel):
    text: str

class TranslationResponse(BaseModel):
    original_text: str
    linkedin_text: str
    metadata: dict

@app.get("/health")
def health_check():
    return {"status": "healthy"}

@app.post("/transform", response_model=TranslationResponse)
async def transform(request: TranslationRequest, api_key: str = Depends(get_api_key)):
    if not request.text:
        raise HTTPException(status_code=400, detail="Text is required")

    start_time = time.time()
    try:
        translated_text = translate_to_linkedin(request.text)
        latency = time.time() - start_time
        
        return TranslationResponse(
            original_text=request.text,
            linkedin_text=translated_text,
            metadata={
                "latency": f"{latency:.2f}s",
                "model": "mistral-7b-v0.1-quantized"
            }
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
