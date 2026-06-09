# start_all.ps1 - Start all MyDigiTranslator services
Write-Host "🚀 Starting MyDigiTranslator Services" -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan

# Kill existing processes
Write-Host "`n🛑 Stopping existing services..." -ForegroundColor Yellow
Get-Process -Name "mydigitranslator" -ErrorAction SilentlyContinue | Stop-Process -Force
Get-Process -Name "flutter" -ErrorAction SilentlyContinue | Stop-Process -Force

# Start Backend
Write-Host "`n📡 Starting Backend..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd D:\MyDigiTranslator\backend; go run cmd/server/main.go"
Start-Sleep -Seconds 3

# Start Whisper STT (if Python available)
Write-Host "`n🎤 Starting Whisper STT..." -ForegroundColor Yellow
$pythonPath = Get-Command python -ErrorAction SilentlyContinue
if ($pythonPath) {
    Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd D:\MyDigiTranslator\services\stt; python whisper_server.py"
} else {
    Write-Host "   ⚠️ Python not found, STT service skipped" -ForegroundColor Yellow
}
Start-Sleep -Seconds 5

# Start Flutter Frontend
Write-Host "`n📱 Starting Flutter App..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd D:\MyDigiTranslator\frontend; flutter run -d chrome"

Write-Host "`n✅ All services started!" -ForegroundColor Green
Write-Host ""
Write-Host "📋 Service URLs:" -ForegroundColor Cyan
Write-Host "   Backend API: http://localhost:8989" -ForegroundColor White
Write-Host "   Whisper STT: http://localhost:8081" -ForegroundColor White
Write-Host "   Flutter App: http://localhost:xxxxx (auto opens)" -ForegroundColor White
Write-Host ""
Write-Host "🔍 Test endpoints:" -ForegroundColor Yellow
Write-Host "   curl http://localhost:8989/api/v1/ping" -ForegroundColor Gray
Write-Host "   curl http://localhost:8081/health" -ForegroundColor Gray
