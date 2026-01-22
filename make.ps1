# ==========================================================
# Make.ps1 - Automated Build System for QuickLaunch
# ==========================================================

# 1. Configuration & Variables
$SourceFile  = "QuickLaunch.cs"
$OutputFile  = "QuickLaunch.exe"
$ConfigFile  = "menu.json"
$InstFolder  = "D:\apps\QuickLaunch"
$References  = "System.Windows.Forms.dll", "System.Drawing.dll", "System.Web.Extensions.dll"

# Locate csc.exe compiler path automatically
$DotNetPath  = Join-Path $env:SystemRoot "Microsoft.NET\Framework64\v4.0.30319"
$CscPath     = Join-Path $DotNetPath "csc.exe"

# 2. Define Target Actions

# --- Build Action ---
function Build-Project {
    Write-Host "--- (Action: Build) ---" -ForegroundColor Cyan
    if (-not (Test-Path $CscPath)) {
        Write-Error "csc.exe not found. Please ensure .NET Framework 4.0+ is installed."
        return
    }

    $RefArgs    = "/r:" + ($References -join ",")
    $TargetArgs = "/target:winexe"
    $OutputArgs = "/out:$OutputFile"

    Write-Host "Compiler: $CscPath"
    Write-Host "Target: $OutputFile"

    # Execute compilation
    & $CscPath $TargetArgs $OutputArgs $RefArgs $SourceFile

    if ($LASTEXITCODE -eq 0) {
        Write-Host "Succeeded!" -ForegroundColor Green
    } else {
        Write-Host "Failed! ERRORCODE: $LASTEXITCODE" -ForegroundColor Red
    }
}

# --- Install Action ---
function Install-Project {
    Write-Host "--- (Action: Install) ---" -ForegroundColor Cyan
    
    # Check if executable exists; build it if missing
    if (-not (Test-Path $OutputFile)) {
        Write-Host "Executable not found. Invoking Build process..." -ForegroundColor Yellow
        Build-Project
    }

    if (Test-Path $OutputFile) {
        # Create installation directory
        if (-not (Test-Path $InstFolder)) {
            New-Item -ItemType Directory -Path $InstFolder | Out-Null
            Write-Host "Install folder created: $InstFolder"
        }

        # Generate the menu.json file content as requested
        # Using a Here-String for clarity
        $ConfigContent = @"
{
  "Items": [
    {
      "Label": "Notepad",
      "Path": "notepad.exe"
    },
    {
      "Label": "---",
      "SubItems": [
        { "Label": "Cancel", "Path": "CANCEL" },
        { "Label": "Exit", "Path": "EXIT" }
      ]
    }
  ]
}
"@

        # Write the config file directly to the installation folder
        $ConfigFilePath = Join-Path $InstFolder $ConfigFile
        Set-Content -Path $ConfigFilePath -Value $ConfigContent -Encoding UTF8
        Write-Host "Config file generated: $ConfigFilePath" -ForegroundColor Green

        # Copy executable to installation directory
        Copy-Item $OutputFile -Destination $InstFolder -Force
        Write-Host "$OutputFile and $ConfigFile installed to $InstFolder" -ForegroundColor Green
    }
}

# --- Clean Action ---
function Clean-Project {
    Write-Host "--- (Action: Clean) ---" -ForegroundColor Cyan
    if (Test-Path $OutputFile) {
        Remove-Item $OutputFile
        Write-Host "Removed: $OutputFile" -ForegroundColor Yellow
    } else {
        Write-Host "Not installed."
    }
}

# 3. Argument Logic

$Action = if ($args.Count -gt 0) { $args[0].ToLower() } else { "build" }

switch ($Action) {
    "build"   { Build-Project }
    "install" { Install-Project }
    "clean"   { Clean-Project }
    default   { 
        Write-Host "Usage: .\make.ps1 [build | install | clean]" -ForegroundColor Gray
        Write-Host "Default execution: build"
    }
}
