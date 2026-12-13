$ErrorActionPreference='Stop'
$nombre=Read-Host 'Nombre y apellidos (solo dentro del archivo cifrado)'
$informe = & {
# ARCA-INICIO
# Informe de prueba. Solo datos generales del sistema, sin identificadores.
$os = Get-CimInstance -ClassName Win32_OperatingSystem -Property Caption,Version,OSArchitecture,TotalVisibleMemorySize
[ordered]@{
    Sistema = $os.Caption
    Version = $os.Version
    Arquitectura = $os.OSArchitecture
    MemoriaVisibleGiB = [math]::Round($os.TotalVisibleMemorySize / 1MB, 2)
    PowerShell = $PSVersionTable.PSVersion.ToString()
} | ConvertTo-Json
# ARCA-FIN
} | Out-String -Width 4096
if (!$informe.Trim()) { throw 'El script no ha generado ningún informe. Avisa al profesor.' }
$certificado=[System.Security.Cryptography.X509Certificates.X509Certificate2]::new([Convert]::FromBase64String('MIIEVzCCAr+gAwIBAgIUUDe1StvOVqKlZyF0m5hTUJcjfBkwDQYJKoZIhvcNAQELBQAwKDEmMCQGA1UEAwwdQVJDQS1jNDA3YzQwNmEwNTFhN2M0Y2Q1YzFlZTcwHhcNMjYxMjEzMjA0NTQ3WhcNMjkxMjEyMjA0NTQ3WjAoMSYwJAYDVQQDDB1BUkNBLWM0MDdjNDA2YTA1MWE3YzRjZDVjMWVlNzCCAaIwDQYJKoZIhvcNAQEBBQADggGPADCCAYoCggGBAL5T9msGkizBG6xJyV5RSQorOWxZe5aNopH2hmQt+hDbpdLyCSIZvsEsuj4RdZEUllo5vSXCHxwnBxaupV6K0yOURSOooQ4/iXOo1o8n+LBMbGnbHH8asmJOw8nC7FpfEPIGIabCFhkovVUXzZYJhZ2xvVLsJM8b0qqlKKm1pEBkH3MdSm8KB0TKF0oJ1KfxpRz3Rfrnubx70o9Y41jBMtQ3sZV7VRL8t6nwGRzGa3Jh+KkpZb3Sryc33Zn8qU83FQUUdCl/I5rHg6maVXeJwX3azVbbhIncc3VZhSWCthSyZenFIiMcSUcgdOCs5RacHeKUTaahuo60ofe8QEhwpRfgboMeLzg15OKRFOYFJLG4dWwEwQmsT70rNIIy6t0fdSNNuRipNWtqnVqKbZdrMRVPc6TLinyijlBKXIHR/5EQ+qkBgCUq+L/EnRNx5n5riPT6iPiE22lbveOJR17CqsDa6bqLCh06OQBMlpw5q7ymvQLJspM8l1FV8lGVHwsWiwIDAQABo3kwdzAdBgNVHQ4EFgQUNTsq28IqEpZIaG4uE/MGZV/y8aAwHwYDVR0jBBgwFoAUNTsq28IqEpZIaG4uE/MGZV/y8aAwDwYDVR0TAQH/BAUwAwEB/zAOBgNVHQ8BAf8EBAMCBDAwFAYDVR0lBA0wCwYJKwYBBAGCN1ABMA0GCSqGSIb3DQEBCwUAA4IBgQC2uCEv5kLEynM6quFvRoo2ahspqxCl+Av0sg2al1CRqS3u6YjF7qxlJd08WLsLvkIfIRFG4/9xxozV6fGZE7QETNrKaDwVhUYL52eKRQB1bt/Qyy85+LLMhpNEGvCtqZeM3haUkQ0f+sqklKv4GS7ogQb7cVVkB78T5KDeR/Kjcq0nduZCHjVUmdDFbywnCEtPjB/DhFgzCnsNN/IolFyvKwWTCvAS6xMxoB3NFHIS6o1PjQQ96hIyvdxxdNYazrLez7xno/qBHA+hkVU739d9YQ3t7gWK/TxTcIur+J7J7VBAPMbYzU8keLjgBFwfhsotg/Ti/8ZvZ+G8GO4/A44refo/QpGXKIpLr2C7dZ8+kf3G7As0R7LSZrU/V21DbnDpHjAGVrLLi/cdkpw3JfM2Fjl4SnOTmGgCh8/xAjRw/qnIXnHGJXazKpwtp51tJdkMBwcxjzNmFOmYdWT0xfxi158KzT/smaSfqP5aIoxJWJ6KAMSULU9HKcJ4SxQxo+c='))
$cms=Protect-CmsMessage -To $certificado -Content "Alumno: $nombre`r`n$informe"
$ruta=Join-Path ([Environment]::GetFolderPath('Desktop')) ("ARCA-"+[guid]::NewGuid().ToString('N')+'.cms')
[IO.File]::WriteAllText($ruta,$cms,[Text.Encoding]::ASCII)
Write-Host "Archivo cifrado guardado en $ruta"
$codigo='SIN CÓDIGO'
$destino=Read-Host 'URL HTTPS facilitada por el profesor (Enter para Classroom)'
if ($destino -cnotmatch '^https://[a-zA-Z0-9.-]+(:[0-9]+)?/recibir/[a-zA-Z0-9_-]+$') {
    Write-Host "Adjunta el archivo en Classroom. Comentario privado: $codigo"
    return
}
try {
    $ca=[IO.Path]::GetTempFileName()
    try {
        [IO.File]::WriteAllBytes($ca,[Convert]::FromBase64String('LS0tLS1CRUdJTiBDRVJUSUZJQ0FURS0tLS0tCk1JSUJwRENDQVVxZ0F3SUJBZ0lSQUlDSUhUL1dwUE5wbDdJdTVFbXVWT0l3Q2dZSUtvWkl6ajBFQXdJd01ERXUKTUN3R0ExVUVBeE1sUTJGa1pIa2dURzlqWVd3Z1FYVjBhRzl5YVhSNUlDMGdNakF5TmlCRlEwTWdVbTl2ZERBZQpGdzB5TmpFeU1UTXhOREF5TURSYUZ3MHpOakV3TWpFeE5EQXlNRFJhTURBeExqQXNCZ05WQkFNVEpVTmhaR1I1CklFeHZZMkZzSUVGMWRHaHZjbWwwZVNBdElESXdNallnUlVORElGSnZiM1F3V1RBVEJnY3Foa2pPUFFJQkJnZ3EKaGtqT1BRTUJCd05DQUFUaXQ4Z0ZTbkx3UGgzeFZVbGFZSUt4Ykc3aWZ6TVFWL2tCR1lySWFIai9kRVN3dGQvMQplVHJQYTNNMFE5NTV1ajE2dENlUm95UkZxYkQ1ZXliaHp0Q3NvMFV3UXpBT0JnTlZIUThCQWY4RUJBTUNBUVl3CkVnWURWUjBUQVFIL0JBZ3dCZ0VCL3dJQkFUQWRCZ05WSFE0RUZnUVV4VnpvRUNlY3V1c2wwc2Qvc2VjMDM4VDMKYVdnd0NnWUlLb1pJemowRUF3SURTQUF3UlFJZ083V0pPRk1XQ2s3QWorblNibFZVaklYY1F0VGF0MjFZYnBDbApEQ1pqTDMwQ0lRQ3pKSlRGNmNMMWl1RzZOTXNKU0g4aFo3VitOcm5GN0pzazZTbTdZOGNVY2c9PQotLS0tLUVORCBDRVJUSUZJQ0FURS0tLS0tCg=='))
        $r=& "$env:SystemRoot\System32\curl.exe" --disable --noproxy '*' --cacert $ca --ssl-revoke-best-effort --max-time 30 -fsS --data-binary "@$ruta" $destino | ConvertFrom-Json
        if ($LASTEXITCODE -ne 0) { throw 'Envío no confirmado' }
    } finally { Remove-Item -LiteralPath $ca -ErrorAction SilentlyContinue }
    if ($r.codigo -cmatch '^[A-F0-9]{5}-[A-F0-9]{5}$') { $codigo=$r.codigo }
} catch { Write-Warning 'No se confirmó la recepción. Conserva el archivo.' }
Write-Host "Adjunta el archivo en Classroom. Escribe como comentario privado: $codigo"
Write-Host 'Después, entrega la tarea.'
