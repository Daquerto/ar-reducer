$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot
function Download-Asset($name, $minSize, $urls) {
  foreach ($url in $urls) {
    try {
      Write-Host "Downloading $name from $url"
      & curl.exe -fL --connect-timeout 8 --max-time 90 --retry 1 $url -o "$name.tmp"
      if ($LASTEXITCODE -ne 0) { throw 'Download failed' }
      if ((Get-Item "$name.tmp").Length -lt $minSize) { throw 'File too small' }
      if ($name.EndsWith('.js')) {
        $head = Get-Content "$name.tmp" -TotalCount 1
        if ($head -match '^\s*<(!DOCTYPE|html)') { throw 'HTML instead of JavaScript' }
      }
      Move-Item -Force "$name.tmp" $name
      Write-Host "OK: $name" -ForegroundColor Green
      return
    } catch { Write-Warning $_; Remove-Item "$name.tmp" -ErrorAction SilentlyContinue }
  }
  throw "Could not download $name. Check network and try again."
}
Download-Asset 'aframe.min.js' 100000 @('https://cdnjs.cloudflare.com/ajax/libs/aframe/1.5.0/aframe.min.js','https://cdn.jsdelivr.net/npm/aframe@1.5.0/dist/aframe-master.min.js','https://aframe.io/releases/1.5.0/aframe.min.js','https://unpkg.com/aframe@1.5.0/dist/aframe-master.min.js')
Download-Asset 'mindar-image-aframe.prod.js' 100000 @('https://cdn.jsdelivr.net/npm/mind-ar@1.2.5/dist/mindar-image-aframe.prod.js','https://unpkg.com/mind-ar@1.2.5/dist/mindar-image-aframe.prod.js','https://cdn.jsdelivr.net/gh/hiukim/mind-ar-js@1.2.5/dist/mindar-image-aframe.prod.js')
Download-Asset 'card.mind' 1000 @('https://cdn.jsdelivr.net/gh/hiukim/mind-ar-js@1.2.5/examples/image-tracking/assets/card-example/card.mind','https://raw.githubusercontent.com/hiukim/mind-ar-js/v1.2.5/examples/image-tracking/assets/card-example/card.mind','https://raw.githubusercontent.com/hiukim/mind-ar-js/1.2.5/examples/image-tracking/assets/card-example/card.mind')
Write-Host 'DONE. Upload app.js, index.html, aframe.min.js, mindar-image-aframe.prod.js and card.mind to GitHub.' -ForegroundColor Green
