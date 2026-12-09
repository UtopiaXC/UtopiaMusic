param(
  [string]$Version = "1.0.2",
  [string]$ReleaseDir = "build\windows\x64\runner\Release",
  [string]$OutputDir = "out"
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $ReleaseDir)) {
  throw "Windows release directory not found: $ReleaseDir. Run 'flutter build windows --release' first."
}

New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null

$cmakeCmd = Get-Command cmake -ErrorAction SilentlyContinue
$cmakeExe = if ($cmakeCmd) {
  $cmakeCmd.Source
} else {
  $found = Get-ChildItem -Path "${env:ProgramFiles}\Microsoft Visual Studio" -Filter "cmake.exe" -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
  if ($found) { $found.FullName } else { throw "cmake.exe not found in PATH or Visual Studio installation." }
}

$sfxBuildDir = "build\windows\setup_sfx"
& $cmakeExe -S "windows\setup_sfx" -B $sfxBuildDir
if ($LASTEXITCODE -ne 0) { throw "CMake configure failed for setup_sfx." }

& $cmakeExe --build $sfxBuildDir --config Release
if ($LASTEXITCODE -ne 0) { throw "CMake build failed for setup_sfx." }

$sfxStub = Join-Path $sfxBuildDir "Release\utopia_setup_sfx.exe"
if (-not (Test-Path $sfxStub)) {
  $sfxStub = Join-Path $sfxBuildDir "utopia_setup_sfx.exe"
}
if (-not (Test-Path $sfxStub)) {
  throw "Built utopia_setup_sfx.exe not found in $sfxBuildDir"
}

$payloadZip = Join-Path $sfxBuildDir "payload.zip"
if (Test-Path $payloadZip) { Remove-Item -Force $payloadZip }

Add-Type -AssemblyName System.IO.Compression.FileSystem
[System.IO.Compression.ZipFile]::CreateFromDirectory(
  (Resolve-Path $ReleaseDir).Path,
  (Join-Path (Resolve-Path $sfxBuildDir).Path "payload.zip"),
  [System.IO.Compression.CompressionLevel]::Optimal,
  $false
)

$outExe = Join-Path $OutputDir "UtopiaMusic-$Version-Windows-x64-setup.exe"
if (Test-Path $outExe) { Remove-Item -Force $outExe }

$stubBytes = [System.IO.File]::ReadAllBytes((Resolve-Path $sfxStub).Path)
$zipInfo = Get-Item $payloadZip
[uint64]$payloadOffset = $stubBytes.Length
[uint64]$payloadSize = $zipInfo.Length

$outStream = [System.IO.File]::OpenWrite((Join-Path (Resolve-Path $OutputDir).Path "UtopiaMusic-$Version-Windows-x64-setup.exe"))
try {
  $outStream.Write($stubBytes, 0, $stubBytes.Length)
  $zipStream = [System.IO.File]::OpenRead($zipInfo.FullName)
  try {
    $zipStream.CopyTo($outStream)
  } finally {
    $zipStream.Dispose()
  }

  $magic = [System.Text.Encoding]::ASCII.GetBytes("UTOP_SFX")
  $offsetBytes = [System.BitConverter]::GetBytes($payloadOffset)
  $sizeBytes = [System.BitConverter]::GetBytes($payloadSize)
  $outStream.Write($magic, 0, $magic.Length)
  $outStream.Write($offsetBytes, 0, $offsetBytes.Length)
  $outStream.Write($sizeBytes, 0, $sizeBytes.Length)
} finally {
  $outStream.Dispose()
}

Remove-Item -Force $payloadZip
Write-Host "Successfully packaged Fluent Setup EXE: $outExe"
