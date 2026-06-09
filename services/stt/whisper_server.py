# whisper_server.py
from fastapi import FastAPI, UploadFile, File
from fastapi.responses import JSONResponse
import uvicorn
import os
import tempfile

app = FastAPI()

# Try to load whisper model
print("Loading Whisper model...")
try:
    import whisper
    model = whisper.load_model("base")
    print("✓ Whisper model loaded successfully")
    REAL_MODE = True
except Exception as e:
    print(f"⚠️ Could not load whisper: {e}")
    print("Running in MOCK mode")
    REAL_MODE = False

@app.post("/v1/transcribe")
async def transcribe(file: UploadFile = File(...)):
    # Read audio file
    audio_data = await file.read()
    
    # Save to temp file
    with tempfile.NamedTemporaryFile(delete=False, suffix=".wav") as tmp:
        tmp.write(audio_data)
        tmp_path = tmp.name
    
    try:
        if REAL_MODE:
            # Real transcription
            result = model.transcribe(tmp_path)
            text = result["text"]
            language = result["language"]
        else:
            # Mock response for testing
            text = "Hello, this is a test message"
            language = "en"
        
        return JSONResponse({
            "text": text,
            "language": language,
            "success": True
        })
    except Exception as e:
        return JSONResponse({
            "text": "",
            "error": str(e),
            "success": False
        })
    finally:
        # Cleanup temp file
        try:
            os.unlink(tmp_path)
        except:
            pass

@app.get("/health")
async def health():
    return {"status": "ok", "mode": "real" if REAL_MODE else "mock"}

@app.get("/")
async def root():
    return {
        "service": "Whisper STT Server",
        "status": "running",
        "mode": "real" if REAL_MODE else "mock"
    }

if __name__ == "__main__":
    print("\n" + "="*50)
    print("🎤 Whisper STT Server")
    print("="*50)
    print(f"📍 Mode: {'REAL (AI)' if REAL_MODE else 'MOCK (Testing)'}")
    print("📍 URL: http://localhost:8081")
    print("📍 Health: http://localhost:8081/health")
    print("="*50 + "\n")
    
    uvicorn.run(app, host="0.0.0.0", port=8081)
