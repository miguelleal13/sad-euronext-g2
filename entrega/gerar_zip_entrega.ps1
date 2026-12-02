# Gera entrega\SAD_Grupo2_Euronext.zip com o que é preciso entregar:
# relatório (PDF v2), modelo AnyLogic, data\ (CSV lidos pelo modelo + Excel do Apêndice F) e scripts\.
# Uso (na raiz do repositório): powershell -ExecutionPolicy Bypass -File entrega\gerar_zip_entrega.ps1
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
Set-Location $root
$z = Join-Path $env:TEMP 'SAD_Grupo2_Euronext'
$zip = Join-Path $root 'entrega\SAD_Grupo2_Euronext.zip'
Remove-Item $z, $zip -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory "$z\model\Euronext_Main\output" -Force | Out-Null
Copy-Item report\DSS_Report_Group2_Euronext_LaTeX_v2.pdf $z
Copy-Item model\Euronext_Main\Euronext_Main.alp, model\Euronext_Main\*.png "$z\model\Euronext_Main"
Copy-Item data -Destination "$z\data" -Recurse
Copy-Item scripts -Destination "$z\scripts" -Recurse
Remove-Item "$z\scripts\__pycache__" -Recurse -Force -ErrorAction SilentlyContinue
New-Item "$z\model\Euronext_Main\output\.keep" -Force | Out-Null
Compress-Archive "$z\*" $zip -Force
Remove-Item $z -Recurse -Force
Write-Host "Zip criado: $zip"
