# ARCA - Ensayo Windows. Solo recoge los dos textos que introduces.
# Ejecuta tras descargar tambien la carpeta certificados.
[CmdletBinding()]
param(
    [string]$Destino,
    [string]$Carpeta = [Environment]::GetFolderPath('Desktop')
)
$ErrorActionPreference = 'Stop'
$archivo = Join-Path $PSScriptRoot 'certificados/ensayo-windows.cer'
$pem = [IO.File]::ReadAllText($archivo)
$bytes = [Convert]::FromBase64String(($pem -replace '-----[^-]+-----',''))
$cert = [Security.Cryptography.X509Certificates.X509Certificate2]::new($bytes)
$sha = [Security.Cryptography.SHA256]::Create()
try { $huella = [BitConverter]::ToString($sha.ComputeHash($cert.RawData)).Replace('-','') }
finally { $sha.Dispose() }
if ($huella -ne 'E186519CC823E3AAF181398C457C3DE7505E62B1496CDE3B5B0C8909D346EAA9') {
    throw 'El certificado no corresponde al ensayo.'
}
$nombre = Read-Host 'Nombre ficticio para el ensayo'
$informe = Read-Host 'Texto de prueba (no uses datos reales)'
if (!$informe.Trim()) { throw 'Falta el informe.' }
$cms = Protect-CmsMessage -To $cert -Content "Alumno: $nombre`r`n$informe"
$ruta = Join-Path $Carpeta ('ARCA-' + [guid]::NewGuid().ToString('N') + '.cms')
[IO.File]::WriteAllText($ruta,$cms,[Text.Encoding]::ASCII)
Write-Host "Copia cifrada guardada en $ruta"
$codigo = ('SIN C' + [char]211 + 'DIGO')
if (!$Destino) { $Destino = Read-Host 'URL HTTPS del profesor o Enter para entrega solo en Classroom' }
if ($Destino) {
    try {
        if ($Destino -cnotmatch '^https://[a-zA-Z0-9.-]+(:[0-9]+)?/recibir/[a-zA-Z0-9_-]+$') { throw 'URL no valida' }
        $ca = [IO.Path]::GetTempFileName()
        try {
            [IO.File]::WriteAllBytes($ca,[Convert]::FromBase64String('LS0tLS1CRUdJTiBDRVJUSUZJQ0FURS0tLS0tDQpNSUlCcERDQ0FVcWdBd0lCQWdJUkFJQ0lIVC9XcFBOcGw3SXU1RW11Vk9Jd0NnWUlLb1pJemowRUF3SXdNREV1DQpNQ3dHQTFVRUF4TWxRMkZrWkhrZ1RHOWpZV3dnUVhWMGFHOXlhWFI1SUMwZ01qQXlOaUJGUTBNZ1VtOXZkREFlDQpGdzB5TmpFeU1UTXhOREF5TURSYUZ3MHpOakV3TWpFeE5EQXlNRFJhTURBeExqQXNCZ05WQkFNVEpVTmhaR1I1DQpJRXh2WTJGc0lFRjFkR2h2Y21sMGVTQXRJREl3TWpZZ1JVTkRJRkp2YjNRd1dUQVRCZ2NxaGtqT1BRSUJCZ2dxDQpoa2pPUFFNQkJ3TkNBQVRpdDhnRlNuTHdQaDN4VlVsYVlJS3hiRzdpZnpNUVYva0JHWXJJYUhqL2RFU3d0ZC8xDQplVHJQYTNNMFE5NTV1ajE2dENlUm95UkZxYkQ1ZXliaHp0Q3NvMFV3UXpBT0JnTlZIUThCQWY4RUJBTUNBUVl3DQpFZ1lEVlIwVEFRSC9CQWd3QmdFQi93SUJBVEFkQmdOVkhRNEVGZ1FVeFZ6b0VDZWN1dXNsMHNkL3NlYzAzOFQzDQphV2d3Q2dZSUtvWkl6ajBFQXdJRFNBQXdSUUlnTzdXSk9GTVdDazdBaituU2JsVlVqSVhjUXRUYXQyMVlicENsDQpEQ1pqTDMwQ0lRQ3pKSlRGNmNMMWl1RzZOTXNKU0g4aFo3VitOcm5GN0pzazZTbTdZOGNVY2c9PQ0KLS0tLS1FTkQgQ0VSVElGSUNBVEUtLS0tLQ0K'))
            $r = & "$env:SystemRoot\System32\curl.exe" --disable --noproxy '*' --cacert $ca --ssl-revoke-best-effort --max-time 30 -fsS --data-binary "@$ruta" $Destino | ConvertFrom-Json
            if ($LASTEXITCODE -ne 0) { throw 'Sin confirmacion' }
        } finally { Remove-Item -LiteralPath $ca -ErrorAction SilentlyContinue }
        if ($r.codigo -cmatch '^[A-F0-9]{5}-[A-F0-9]{5}$') { $codigo = $r.codigo }
    } catch { Write-Warning 'No se ha confirmado la entrega al servidor.' }
}
Write-Host "Adjunta el CMS en Classroom y escribe como comentario privado: $codigo"

