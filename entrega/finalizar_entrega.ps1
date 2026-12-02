# Instala o tipo de letra do LaTeX (Latin Modern) para o teu utilizador, atualiza o índice do Word v2,
# grava o PDF v2 com esse tipo de letra e refaz entrega\SAD_Grupo2_Euronext.zip.
# Uso (na raiz do repositório, com o Word fechado):
#   powershell -ExecutionPolicy Bypass -File entrega\finalizar_entrega.ps1
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
Set-Location $root

# 1. Latin Modern (só para este utilizador, não precisa de administrador)
$fontDir = "$env:LOCALAPPDATA\Microsoft\Windows\Fonts"
New-Item -ItemType Directory $fontDir -Force | Out-Null
if (-not (Test-Path "$fontDir\lmroman10-regular.otf")) {
    Write-Host 'A descarregar o Latin Modern...'
    $tmp = Join-Path $env:TEMP 'lm_fonts'
    Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
    New-Item -ItemType Directory $tmp | Out-Null
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    Invoke-WebRequest 'https://www.gust.org.pl/projects/e-foundry/latin-modern/download/lm2.004otf.zip' -OutFile "$tmp\lm.zip" -UseBasicParsing
    Expand-Archive "$tmp\lm.zip" $tmp -Force
    $reg = 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts'
    if (-not (Test-Path $reg)) { New-Item $reg -Force | Out-Null }
    Get-ChildItem $tmp -Recurse -Filter '*.otf' | ForEach-Object {
        Copy-Item $_.FullName $fontDir -Force
        New-ItemProperty $reg -Name "$($_.BaseName) (OpenType)" -Value "$fontDir\$($_.Name)" -PropertyType String -Force | Out-Null
    }
    Write-Host 'Latin Modern instalado.'
}
Add-Type -Namespace W -Name F -MemberDefinition '[DllImport("gdi32.dll", CharSet=CharSet.Unicode)] public static extern int AddFontResourceW(string f); [DllImport("user32.dll")] public static extern IntPtr SendMessageTimeout(IntPtr h, uint m, IntPtr w, IntPtr l, uint f, uint t, out IntPtr r);'
Get-ChildItem $fontDir -Filter 'lm*.otf' | ForEach-Object { [void][W.F]::AddFontResourceW($_.FullName) }
$r = [IntPtr]::Zero; [void][W.F]::SendMessageTimeout([IntPtr]0xffff, 0x1D, [IntPtr]::Zero, [IntPtr]::Zero, 2, 2000, [ref]$r)

# 2. Word v2: atualizar índice e campos, gravar e exportar o PDF
$docx = Join-Path $root 'report\DSS_Report_Group2_Euronext_LaTeX_v2.docx'
$pdf  = Join-Path $root 'report\DSS_Report_Group2_Euronext_LaTeX_v2.pdf'
Write-Host 'A abrir o Word e a gravar o PDF (demora 1-2 minutos)...'
$word = New-Object -ComObject Word.Application
$word.Visible = $false
try {
    $doc = $word.Documents.Open($docx)
    $doc.Fields.Update() | Out-Null
    try { foreach ($t in $doc.TablesOfContents) { $t.Update() } } catch { }
    try { foreach ($t in $doc.TablesOfFigures) { $t.Update() } } catch { }
    try { foreach ($t in $doc.TablesOfContents) { $t.Range.Font.Color = -16777216; $t.Range.Font.Size = 11 } } catch { }
    $doc.Fields.Update() | Out-Null
    $doc.Save()
    $doc.ExportAsFixedFormat($pdf, 17)
    $doc.Close()
} finally { $word.Quit() }
Write-Host "PDF gravado: $pdf"

# 3. Zip de entrega
$z = Join-Path $env:TEMP 'SAD_Grupo2_Euronext'
$zip = Join-Path $root 'entrega\SAD_Grupo2_Euronext.zip'
Remove-Item $z, $zip -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory "$z\model\Euronext_Main\output" -Force | Out-Null
Copy-Item entrega\README.md, $pdf $z
Copy-Item model\Euronext_Main\Euronext_Main.alp, model\Euronext_Main\*.png "$z\model\Euronext_Main"
Copy-Item model\Euronext_Main\output\halts.csv, model\Euronext_Main\output\precos.csv "$z\model\Euronext_Main\output"
Copy-Item data -Destination "$z\data" -Recurse
Copy-Item scripts -Destination "$z\scripts" -Recurse
Remove-Item "$z\scripts\__pycache__" -Recurse -Force -ErrorAction SilentlyContinue
Compress-Archive "$z\*" $zip -Force
Remove-Item $z -Recurse -Force
Write-Host "Zip criado: $zip"
Write-Host 'Abre o PDF, confirma o tipo de letra e o índice, e faz commit + push do docx, do pdf e do zip.'
