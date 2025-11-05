# PowerShell script to replace Google Client ID placeholder in web/index.html
# Usage: .\scripts\replace_web_client_id.ps1 "your-client-id.apps.googleusercontent.com"

param(
    [Parameter(Mandatory=$true)]
    [string]$ClientId
)

$indexHtmlPath = "web\index.html"

if (Test-Path $indexHtmlPath) {
    $content = Get-Content $indexHtmlPath -Raw
    $content = $content -replace "GOOGLE_CLIENT_ID_PLACEHOLDER", $ClientId
    Set-Content $indexHtmlPath -Value $content -NoNewline
    Write-Host "✅ Successfully replaced Google Client ID in web/index.html" -ForegroundColor Green
} else {
    Write-Host "❌ Error: web/index.html not found" -ForegroundColor Red
    exit 1
}

