#!/bin/bash
# Hugo Server Startup Script với Port 1313

Write-Host "🚀 Starting Hugo Server on localhost:1313..." -ForegroundColor Green

# Check if port 1313 is in use
$portCheck = netstat -an | findstr ":1313"
if ($portCheck) {
    Write-Host "⚠️  Port 1313 đang được sử dụng. Trying to free it..." -ForegroundColor Yellow
    
    # Get process using port 1313
    $process = Get-NetTCPConnection -LocalPort 1313 -ErrorAction SilentlyContinue | Select-Object -ExpandProperty OwningProcess
    if ($process) {
        Write-Host "Killing process $process using port 1313..." -ForegroundColor Yellow
        Stop-Process -Id $process -Force -ErrorAction SilentlyContinue
        Start-Sleep -Seconds 2
    }
}

# Change to workshop directory
Set-Location "C:\Users\Tuong\Desktop\Workshop-template"

# Start Hugo server with specific port
Write-Host "📁 Changed directory to: $(Get-Location)" -ForegroundColor Cyan
Write-Host "🌐 Starting Hugo server on http://localhost:1313" -ForegroundColor Green

# Run Hugo server
hugo server --port 1313 --bind 127.0.0.1 --buildDrafts --buildFuture

Write-Host "✅ Hugo server started successfully!" -ForegroundColor Green
Write-Host "🔗 Access your workshop at: http://localhost:1313" -ForegroundColor Magenta
