# Setup Godot 4.3 for Windows CI/CD builds
param(
    [string]$GodotVersion = "4.3"
)

$ErrorActionPreference = "Stop"

Write-Host "Setting up Godot ${GodotVersion} for Windows CI/CD..."

$GodotUrl = "https://downloads.tuxfamily.org/godotengine/${GodotVersion}/Godot_v${GodotVersion}-stable_win64_headless.zip"
$ZipFile = "Godot_v${GodotVersion}-stable_win64_headless.zip"

Write-Host "Downloading Godot for Windows..."
Invoke-WebRequest -Uri $GodotUrl -OutFile $ZipFile

Write-Host "Extracting Godot..."
Expand-Archive -Path $ZipFile -DestinationPath "." -Force

Write-Host "Setting up Godot directory..."
if (Test-Path "Godot_v${GodotVersion}-stable_win64_headless") {
    Rename-Item "Godot_v${GodotVersion}-stable_win64_headless" "godot"
}

Write-Host "Godot setup complete!"
