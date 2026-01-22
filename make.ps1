# ==========================================================
# Make.ps1 - Automated Build Script for QuickLaunch
# ==========================================================

# 1. 定義變數 (Variables)
$SourceFile = "QuickLaunch.cs"
$OutputFile = "QuickLaunch.exe"
$References = "System.Windows.Forms.dll", "System.Drawing.dll", "System.Web.Extensions.dll"

# 2. 自動尋找 csc.exe 路徑 (Locate csc.exe Automatically)
# 搜尋 .NET Framework 的標準安裝目錄
$DotNetPath = Join-Path $env:SystemRoot "Microsoft.NET\Framework64\v4.0.30319"
$CscPath = Join-Path $DotNetPath "csc.exe"

# 3. 檢查環境 (Environmental Check)
if (-not (Test-Path $CscPath)) {
    Write-Error "csc.exe not found, please ensure .NET Framework 4.0+ installed."
    exit
}

Write-Host "DEBUG"

# 4. 準備編譯參數 (Prepare Arguments)
$RefArgs = "/r:" + ($References -join ",")
$TargetArgs = "/target:winexe"
$OutputArgs = "/out:$OutputFile"


Write-Host "--- searching for compiler ---" -ForegroundColor Cyan
Write-Host "compiler path: $CscPath"
Write-Host "copile target: $OutputFile"

# 5. 執行編譯 (Execute Compilation)
& $CscPath $TargetArgs $OutputArgs $RefArgs $SourceFile

# 6. 結果檢查 (Result Verification)
if ($LASTEXITCODE -eq 0) {
    Write-Host "Succeeded! $OutputFile created." -ForegroundColor Green
} else {
    Write-Host "Failed! Something($LASTEXITCODE) happend." -ForegroundColor Red
}
