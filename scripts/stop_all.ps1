# stop_all.ps1 - Stop all MyDigiTranslator services
Write-Host "🛑 Stopping MyDigiTranslator Services..." -ForegroundColor Cyan

# Stop backend processes
Get-Process -Name "mydigitranslator" -ErrorAction SilentlyContinue | Stop-Process -Force

# Stop Python processes
Get-Process -Name "python" -ErrorAction SilentlyContinue | Where-Object {$_.Path -like "*whisper*"} | Stop-Process -Force

# Stop Flutter
Get-Process -Name "flutter" -ErrorAction SilentlyContinue | Stop-Process -Force
Get-Process -Name "dart" -ErrorAction SilentlyContinue | Stop-Process -Force

Write-Host "✅ All services stopped!" -ForegroundColor Green
