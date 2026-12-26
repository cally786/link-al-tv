# Instala Link al TV en Windows, solo para este usuario (no pide administrador)
$ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue'
$site = if ($env:LINKTV_SITIO) { $env:LINKTV_SITIO } else { 'https://cally786.github.io/link-al-tv' }
$dir = if ($env:LINKTV_CARPETA) { $env:LINKTV_CARPETA } else { "$env:LOCALAPPDATA\LinkAlTV" }
$bin = "$dir\bin"; $tmp = Join-Path $env:TEMP ('linktv-' + [guid]::NewGuid()); New-Item -ItemType Directory -Force $bin, $tmp | Out-Null
try {
  Get-NetTCPConnection -LocalPort 8099 -State Listen -EA 0 | ForEach-Object { $p = Get-Process -Id $_.OwningProcess -EA 0; if ($p.Path -like "$dir\*") { Stop-Process -Id $p.Id -Force; Start-Sleep 1 } }
  Write-Host '1 de 4  Descargando Link al TV...'
  Invoke-WebRequest "$site/link-al-tv.zip" -OutFile "$tmp\app.zip" -UseBasicParsing; Expand-Archive "$tmp\app.zip" $dir -Force
  if (-not (Test-Path "$bin\node.exe")) {
    Write-Host '2 de 4  Descargando Node.js...'
    $base = 'https://nodejs.org/dist/latest-v24.x'; $arch = if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { 'arm64' } else { 'x64' }
    $line = (Invoke-WebRequest "$base/SHASUMS256.txt" -UseBasicParsing).Content -split "`n" | Where-Object { $_ -match "node-v[\d.]+-win-$arch\.zip" } | Select-Object -First 1
    $hash, $file = $line.Trim() -split '\s+'; Invoke-WebRequest "$base/$file" -OutFile "$tmp\node.zip" -UseBasicParsing
    if ((Get-FileHash "$tmp\node.zip" -Algorithm SHA256).Hash -ne $hash) { throw 'La descarga de Node.js llegó dañada. Intenta otra vez.' }
    Expand-Archive "$tmp\node.zip" "$tmp\node"; Copy-Item "$tmp\node\*\*" $bin -Recurse -Force
  }
  Write-Host '3 de 4  Descargando las herramientas de video (puede tardar unos minutos)...'
  $env:PATH = "$bin;$env:PATH"; $env:PUPPETEER_SKIP_DOWNLOAD = '1'; Push-Location $dir
  try { & "$bin\npm.cmd" install --omit=dev --no-audit --no-fund --loglevel=error; if ($LASTEXITCODE) { throw 'No se pudieron instalar los componentes. Revisa el internet e intenta otra vez.' } } finally { Pop-Location }
  Copy-Item "$dir\node_modules\ffmpeg-static\ffmpeg.exe" "$bin\ffmpeg.exe" -Force
  Invoke-WebRequest 'https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp.exe' -OutFile "$bin\yt-dlp.exe" -UseBasicParsing
  Write-Host '4 de 4  Creando el icono...'
  if (-not $env:LINKTV_CARPETA) {
    $s = (New-Object -ComObject WScript.Shell).CreateShortcut([Environment]::GetFolderPath('Desktop') + '\Link al TV.lnk')
    $s.TargetPath = "$env:WINDIR\System32\wscript.exe"; $s.Arguments = """$dir\prender.vbs"""; $s.WorkingDirectory = $dir; $s.IconLocation = "$dir\icono.ico"; $s.Save()
    Write-Host ''; Write-Host 'Listo. Si Windows pregunta por la red, toca "Permitir": asi te encuentran el celular y el televisor.' -ForegroundColor Green
    Start-Process "$env:WINDIR\System32\wscript.exe" """$dir\prender.vbs"""; Start-Sleep 6
  }
} finally { Remove-Item $tmp -Recurse -Force -EA 0 }
