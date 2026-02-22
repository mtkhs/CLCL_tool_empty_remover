# CLCL Plugin Build Script
# Usage: .\build.ps1 [-Clean] [-CleanAll] [-Install] [-Debug] [-CLCLPath "C:\Path\To\CLCL"]

param(
    [switch]$Clean,
    [switch]$CleanAll,
    [switch]$Install,
    [switch]$Debug,
    [string]$CLCLPath = ""
)

$config = if ($Debug) { "Debug" } else { "Release" }
$dllName = "tool_empty_remover.dll"
$dllPath = "build\bin\$config\$dllName"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "CLCL Plugin Build" -ForegroundColor Cyan
Write-Host "Configuration: $config" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Clean all if requested
if ($CleanAll) {
    Write-Host "Cleaning all build artifacts..." -ForegroundColor Yellow
    $cleaned = 0

    if (Test-Path "build") {
        Remove-Item -Recurse -Force "build"
        Write-Host "Removed: build" -ForegroundColor Green
        $cleaned++
    }

    if (Test-Path ".vs") {
        Remove-Item -Recurse -Force ".vs"
        Write-Host "Removed: .vs" -ForegroundColor Green
        $cleaned++
    }

    if (Test-Path "out") {
        Remove-Item -Recurse -Force "out"
        Write-Host "Removed: out" -ForegroundColor Green
        $cleaned++
    }

    Write-Host "Clean completed: $cleaned item(s) removed" -ForegroundColor Green
    Write-Host ""
}

# Clean build directory
if ($Clean -and (Test-Path "build")) {
    Write-Host "Cleaning build directory..." -ForegroundColor Yellow
    Remove-Item -Recurse -Force "build"
    Write-Host "Done." -ForegroundColor Green
    Write-Host ""
}

# Create build directory
if (-not (Test-Path "build")) {
    Write-Host "Creating build directory..." -ForegroundColor Yellow
    New-Item -ItemType Directory -Path "build" | Out-Null
    Write-Host "Done." -ForegroundColor Green
    Write-Host ""
}

# Configure with CMake (Win32 = 32-bit, to match CLCL which is a 32-bit app)
Write-Host "Configuring with CMake..." -ForegroundColor Yellow
Set-Location "build"
cmake .. -G "Visual Studio 17 2022" -A Win32

if ($LASTEXITCODE -ne 0) {
    Write-Host "CMake configuration failed!" -ForegroundColor Red
    Set-Location ..
    exit 1
}
Write-Host "Done." -ForegroundColor Green
Write-Host ""

# Build
Write-Host "Building ($config)..." -ForegroundColor Yellow
cmake --build . --config $config

if ($LASTEXITCODE -ne 0) {
    Write-Host "Build failed!" -ForegroundColor Red
    Set-Location ..
    exit 1
}

Set-Location ..
Write-Host "Done." -ForegroundColor Green
Write-Host ""

# Check output
if (Test-Path $dllPath) {
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "Build Successful!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "Output: $dllPath" -ForegroundColor Cyan
    $size = (Get-Item $dllPath).Length
    Write-Host "Size: $size bytes" -ForegroundColor Cyan
    Write-Host ""
} else {
    Write-Host "Error: DLL not found at $dllPath" -ForegroundColor Red
    exit 1
}

# Install if requested
if ($Install) {
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "Installing Plugin" -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""

    # Find CLCL directory
    if ($CLCLPath -eq "") {
        Write-Host "Searching for CLCL..." -ForegroundColor Yellow

        $searchPaths = @(
            "C:\App\CLCL",
            "C:\Program Files\CLCL",
            "C:\Program Files (x86)\CLCL",
            "$env:LOCALAPPDATA\CLCL",
            "$env:APPDATA\CLCL"
        )

        foreach ($path in $searchPaths) {
            if (Test-Path $path) {
                $CLCLPath = $path
                Write-Host "Found: $CLCLPath" -ForegroundColor Green
                break
            }
        }

        if ($CLCLPath -eq "") {
            Write-Host "Error: CLCL not found." -ForegroundColor Red
            Write-Host "Please specify: .\build.ps1 -Install -CLCLPath 'C:\Path\To\CLCL'" -ForegroundColor Yellow
            exit 1
        }
    }

    Write-Host ""

    # Create plugin directory if needed
    $pluginDir = Join-Path $CLCLPath "tool_dll"
    if (-not (Test-Path $pluginDir)) {
        Write-Host "Creating plugin directory..." -ForegroundColor Yellow
        New-Item -ItemType Directory -Path $pluginDir | Out-Null
        Write-Host "Done." -ForegroundColor Green
    }

    # Copy DLL
    $destPath = Join-Path $pluginDir $dllName

    Write-Host "Installing to: $destPath" -ForegroundColor Yellow

    if (Test-Path $destPath) {
        $backup = Join-Path $pluginDir "$dllName.bak"
        Write-Host "Backing up existing DLL..." -ForegroundColor Yellow
        Copy-Item $destPath $backup -Force
    }

    Copy-Item $dllPath $destPath -Force

    if (Test-Path $destPath) {
        Write-Host ""
        Write-Host "========================================" -ForegroundColor Green
        Write-Host "Installation Successful!" -ForegroundColor Green
        Write-Host "========================================" -ForegroundColor Green
        Write-Host "Installed: $destPath" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "Please restart CLCL to load the plugin." -ForegroundColor Yellow
    } else {
        Write-Host "Error: Installation failed" -ForegroundColor Red
        exit 1
    }
}
