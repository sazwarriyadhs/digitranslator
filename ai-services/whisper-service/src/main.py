import os
from fastapi import FastAPI, UploadFile, File
from fastapi.responses import JSONResponse
import whisper

app = FastAPI(title="Whisper Service")
model = whisper.load_model(os.getenv("MODEL_SIZE", "base"))

@app.get("/health")
async def health():
    return {"status": "ok", "service": "whisper-service"}

@app.post("/transcribe")
async def transcribe(audio: UploadFile = File(...)):
    # Save temp file, transcribe, return text
    return {"text": "Transcription placeholder"}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
