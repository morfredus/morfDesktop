# Assemble une distribution Windows autonome de morfDesktop (exe + DLL + plugins Qt et QML)
# dans dist/morfDesktop-<version>-win64/ puis produit le ZIP et, si Inno Setup est la, l'installeur.
#
# Usage : pwsh -File scripts\windows\package-win.ps1
param(
    [string]$BuildDir = "build-mingw",
    [string]$Version
)
$ErrorActionPreference = "Stop"
$root  = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$exe   = Join-Path $root "$BuildDir\app\morfDesktop.exe"
if (-not (Test-Path $exe)) { throw "morfDesktop.exe introuvable : compiler d'abord." }
if (-not $Version) { $Version = (Get-Content (Join-Path $root "VERSION") -TotalCount 1).Trim() }

# La toolchain est celle qui a compile : elle est lue dans le cache CMake.
$cxx = (Select-String -Path (Join-Path $root "$BuildDir\CMakeCache.txt") -Pattern '^CMAKE_CXX_COMPILER:[^=]*=(.+)$').Matches[0].Groups[1].Value
if (-not (Test-Path $cxx)) { $cxx = (Get-Command $cxx).Source }
$bin = Split-Path -Parent $cxx
# qmlimportscanner (appele par windeployqt pour le QML) vit dans share\qt6\bin sous MSYS2.
$env:PATH = "$bin;$(Join-Path (Split-Path -Parent $bin) 'share\qt6\bin');$env:PATH"

$name = "morfDesktop-$Version-win64"
$dist = Join-Path $root "dist\$name"
if (Test-Path $dist) { Remove-Item -Recurse -Force $dist }
New-Item -ItemType Directory -Force -Path $dist | Out-Null
Copy-Item $exe $dist

$deploy = @("windeployqt6.exe", "windeployqt.exe") | ForEach-Object { Join-Path $bin $_ } |
    Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $deploy) { throw "windeployqt introuvable dans $bin." }
& $deploy --compiler-runtime --qmldir (Join-Path $root "qml") (Join-Path $dist "morfDesktop.exe")
if ($LASTEXITCODE -ne 0) { throw "windeployqt a echoue." }

# DLL non-Qt (ICU, harfbuzz, freetype...) que windeployqt ne copie pas.
$sh = Join-Path (Split-Path -Parent (Split-Path -Parent $bin)) "usr\bin\bash.exe"
if (Test-Path $sh) {
    $script = (Join-Path $PSScriptRoot "deploy-mingw.sh") -replace '\\', '/'
    $env:PATH = "$(Split-Path -Parent $sh);$env:PATH"
    & $sh $script ($dist -replace '\\', '/')
}

foreach ($f in 'LICENSE','README.md','README.fr.md','CHANGELOG.md','VERSION') {
    Copy-Item (Join-Path $root $f) $dist
}

$iscc = @(
    (Get-Command ISCC.exe -ErrorAction SilentlyContinue).Source,
    "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe",
    "$env:ProgramFiles\Inno Setup 6\ISCC.exe",
    "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe"
) | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
if ($iscc) {
    & $iscc "/DAppVersion=$Version" "/DAppVersionNum=$Version.0" "/DStageDir=$dist" `
        "/O$(Join-Path $root 'dist')" (Join-Path $root "installer\morfdesktop.iss")
    if ($LASTEXITCODE -ne 0) { throw "ISCC failed." }
} else {
    Write-Warning "Inno Setup 6 not found: installer not built (the ZIP still is)."
}

$zip = Join-Path $root "dist\$name.zip"
if (Test-Path $zip) { Remove-Item $zip -Force }
Compress-Archive -Path (Join-Path $dist '*') -DestinationPath $zip
Write-Output "OK - $zip"
