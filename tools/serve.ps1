# Локальный сервер без кэша: http://localhost:8765/ отдаёт корень проекта.
# Телефон по USB: adb reverse tcp:8765 tcp:8765 → открыть http://localhost:8765/ в Chrome на телефоне.
param([string]$Root = (Split-Path (Split-Path $MyInvocation.MyCommand.Path)), [int]$Port = 8765)
$l = New-Object System.Net.HttpListener
$l.Prefixes.Add("http://localhost:$Port/")
$l.Start()
$types = @{'.html'='text/html; charset=utf-8';'.js'='text/javascript';'.webmanifest'='application/manifest+json';'.png'='image/png';'.json'='application/json';'.md'='text/markdown; charset=utf-8';'.svg'='image/svg+xml'}
while ($l.IsListening) {
  $c = $l.GetContext()
  $c.Response.Headers.Add('Access-Control-Allow-Origin','*')
  $c.Response.Headers.Add('Access-Control-Allow-Private-Network','true')
  $c.Response.Headers.Add('Access-Control-Allow-Methods','GET,PUT,OPTIONS')
  if ($c.Request.HttpMethod -eq 'OPTIONS') { $c.Response.StatusCode = 204; $c.Response.Close(); continue }
  $p = $c.Request.Url.AbsolutePath.TrimStart('/'); if ($p -eq '') { $p = 'index.html' }
  if ($c.Request.HttpMethod -eq 'PUT' -and $p -like 'out/*') {
    $name = [System.IO.Path]::GetFileName($p)
    $ms = New-Object System.IO.MemoryStream; $c.Request.InputStream.CopyTo($ms)
    [System.IO.File]::WriteAllBytes((Join-Path $Root $name), $ms.ToArray())
    $c.Response.StatusCode = 201; $c.Response.Close(); continue
  }
  $f = Join-Path $Root $p
  if (Test-Path $f -PathType Leaf) {
    $b = [System.IO.File]::ReadAllBytes($f)
    $ext = [System.IO.Path]::GetExtension($f)
    $c.Response.ContentType = $(if ($types[$ext]) { $types[$ext] } else { 'application/octet-stream' })
    $c.Response.Headers.Add('Cache-Control','no-store')
    $c.Response.ContentLength64 = $b.Length
    $c.Response.OutputStream.Write($b, 0, $b.Length)
  } else { $c.Response.StatusCode = 404 }
  $c.Response.Close()
}
