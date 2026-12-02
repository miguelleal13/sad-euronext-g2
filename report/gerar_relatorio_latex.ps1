param([string]$OutPath)
$ErrorActionPreference = 'Stop'

# Parallel version of the report with a LaTeX-like layout (Latin Modern font, "Chapter N" headings,
# epigraph, executive summary, running header and footer, booktabs tables).
# It reads the same section texts (conteudo_*.ps1) as gerar_relatorio.ps1 and does not change them.

$font = 'LM Roman 10'
$mono = 'Courier New'

# Latin Modern is installed per user; register it for this session so that Word finds it.
Add-Type -Namespace W -Name F -MemberDefinition '[DllImport("gdi32.dll", CharSet=CharSet.Unicode)] public static extern int AddFontResourceW(string f); [DllImport("user32.dll")] public static extern IntPtr SendMessageTimeout(IntPtr h, uint m, IntPtr w, IntPtr l, uint f, uint t, out IntPtr r);'
Get-ChildItem "$env:LOCALAPPDATA\Microsoft\Windows\Fonts" -Filter 'lmroman10-*.otf' -ErrorAction SilentlyContinue | ForEach-Object { [void][W.F]::AddFontResourceW($_.FullName) }
$fontMsg = [IntPtr]::Zero; [void][W.F]::SendMessageTimeout([IntPtr]0xffff, 0x1D, [IntPtr]::Zero, [IntPtr]::Zero, 2, 2000, [ref]$fontMsg)
$headerLeft = 'Decision Support Systems'
$headerRight = '2026/2027'
$footerCentre = 'Euronext Lisbon Simulator - Group 2'

$sNormal = -1; $sH1 = -2; $sH2 = -3; $sH3 = -4; $sCaption = -35

$word = New-Object -ComObject Word.Application
$word.Visible = $false
try {
    $doc = $word.Documents.Add()
    $ps = $doc.PageSetup
    $ps.PaperSize = 7
    $ps.TopMargin = 30 * 2.835; $ps.BottomMargin = 30 * 2.835
    $ps.LeftMargin = 30 * 2.835; $ps.RightMargin = 26 * 2.835
    $ps.HeaderDistance = 15 * 2.835; $ps.FooterDistance = 15 * 2.835
    $textWidth = $ps.PageWidth - $ps.LeftMargin - $ps.RightMargin

    $doc.AutoHyphenation = $true
    $doc.HyphenationZone = 18
    $doc.ConsecutiveHyphensLimit = 2
    $doc.HyphenateCaps = $false
    $normal = $doc.Styles.Item($sNormal)
    $normal.LanguageID = 2057
    $normal.Font.Name = $font
    $normal.Font.Size = 11
    $normal.ParagraphFormat.SpaceBefore = 0
    $normal.ParagraphFormat.SpaceAfter = 0
    $normal.ParagraphFormat.LineSpacingRule = 4
    $normal.ParagraphFormat.LineSpacing = 13.6

    $h = @{ "-2" = @(24.88, 0, 30); "-3" = @(14.4, 16, 8); "-4" = @(12, 12, 6) }
    foreach ($id in $sH1, $sH2, $sH3) {
        $st = $doc.Styles.Item($id)
        $st.Font.Name = $font
        $st.Font.Size = [single]$h["$id"][0]
        $st.Font.Bold = $true
        $st.Font.Italic = $false
        $st.Font.Color = 0
        $st.ParagraphFormat.SpaceBefore = $h["$id"][1]
        $st.ParagraphFormat.SpaceAfter = $h["$id"][2]
        $st.ParagraphFormat.FirstLineIndent = 0
        $st.ParagraphFormat.KeepWithNext = -1
        $st.ParagraphFormat.PageBreakBefore = $false
        $st.ParagraphFormat.LineSpacingRule = 0
        $st.ParagraphFormat.Hyphenation = $false
    }
    $cap = $doc.Styles.Item($sCaption)
    $cap.Font.Name = $font; $cap.Font.Size = 10; $cap.Font.Bold = $false; $cap.Font.Italic = $false; $cap.Font.Color = 0
    $cap.ParagraphFormat.SpaceBefore = 6; $cap.ParagraphFormat.SpaceAfter = 8; $cap.ParagraphFormat.LineSpacingRule = 0
    foreach ($id in -20, -21, -22, -36) {
        $st = $doc.Styles.Item($id)
        $st.Font.Name = $font; $st.Font.Size = 11; $st.Font.Color = 0
        $st.ParagraphFormat.SpaceAfter = 2
    }
    $doc.Styles.Item(-20).Font.Bold = $true
    $doc.Styles.Item(-20).ParagraphFormat.SpaceBefore = 8

    $label = $doc.Styles.Add('ChapterLabel', 1)
    $label.BaseStyle = $normal.NameLocal
    $label.Font.Size = 20.74; $label.Font.Bold = $true
    $label.ParagraphFormat.SpaceBefore = 90; $label.ParagraphFormat.SpaceAfter = 18
    $label.ParagraphFormat.FirstLineIndent = 0
    $label.ParagraphFormat.KeepWithNext = -1
    $label.ParagraphFormat.LineSpacingRule = 0

    $lt = $doc.ListTemplates.Add($true)
    $formats = '%1', '%1.%2', '%1.%2.%3'
    $ids = $sH1, $sH2, $sH3
    for ($i = 1; $i -le 3; $i++) {
        $lvl = $lt.ListLevels.Item($i)
        $lvl.NumberFormat = $formats[$i - 1]
        $lvl.NumberStyle = 0
        $lvl.NumberPosition = 0
        $lvl.TextPosition = 0
        $lvl.TrailingCharacter = 1
        $lvl.ResetOnHigher = $i - 1
        $lvl.LinkedStyle = $doc.Styles.Item($ids[$i - 1]).NameLocal
    }
    $lt.ListLevels.Item(1).Font.Color = 16777215
    $lt.ListLevels.Item(1).Font.Size = 1

    $sel = $word.Selection

    function Para([string]$text, [int]$style = -1, [int]$align = 0, [double]$size = 0, [bool]$bold = $false, [bool]$italic = $false) {
        $sel.Style = $doc.Styles.Item($style).NameLocal
        $sel.ParagraphFormat.Alignment = $align
        $sel.ParagraphFormat.FirstLineIndent = 0
        $sel.ParagraphFormat.LineSpacingRule = 0
        if ($size -gt 0) { $sel.Font.Size = $size }
        $sel.Font.Bold = [int]$bold
        $sel.Font.Italic = [int]$italic
        $sel.TypeText($text)
        $sel.TypeParagraph()
        $sel.Style = $doc.Styles.Item($sNormal).NameLocal
        $sel.Font.Italic = 0
    }
    function NewSection() { $sel.InsertBreak(2) }
    $front = $doc.Styles.Add('FrontTitle', 1)
    $front.BaseStyle = $normal.NameLocal
    $front.Font.Size = 24.88; $front.Font.Bold = $true
    $front.ParagraphFormat.SpaceBefore = 60; $front.ParagraphFormat.SpaceAfter = 24
    $front.ParagraphFormat.FirstLineIndent = 0
    $front.ParagraphFormat.KeepWithNext = -1
    $front.ParagraphFormat.LineSpacingRule = 0
    function BigTitle([string]$text, [bool]$inToc = $true) {
        if ($inToc) {
            $sel.Style = $doc.Styles.Item($sH1).NameLocal
            $sel.ParagraphFormat.SpaceBefore = 90
            $sel.TypeText($text)
            $sel.Range.ListFormat.RemoveNumbers()
        } else {
            $sel.Style = $doc.Styles.Item('FrontTitle').NameLocal
            $sel.TypeText($text)
        }
        $sel.TypeParagraph()
        $sel.Style = $doc.Styles.Item($sNormal).NameLocal
    }
    function Unnumbered([string]$text) {
        NewSection
        BigTitle $text
        $start = $sel.Start
        if ($content.ContainsKey($text)) { & $content[$text] }
        if ($text -eq 'References') {
            $rr = $doc.Range($start, $sel.Start)
            $rr.ParagraphFormat.Alignment = 0
            $rr.ParagraphFormat.LeftIndent = 18; $rr.ParagraphFormat.FirstLineIndent = -18
            $rr.ParagraphFormat.SpaceAfter = 4
        }
    }
    $script:chapter = 0
    function Chapter([string]$text) {
        NewSection
        $script:chapter++
        $script:capPrefix = [string]$script:chapter
        $sel.Style = $doc.Styles.Item('ChapterLabel').NameLocal
        $sel.TypeText("Chapter $($script:chapter)")
        $sel.TypeParagraph()
        $sel.Style = $doc.Styles.Item($sH1).NameLocal
        $sel.TypeText($text)
        $sel.TypeParagraph()
        $sel.Style = $doc.Styles.Item($sNormal).NameLocal
        if ($content.ContainsKey($text)) { & $content[$text] }
    }
    function Appendix([string]$key) {
        NewSection
        $letter = $key.Substring(9, 1)
        $title = $key.Substring($key.IndexOf(':') + 2)
        $script:capPrefix = $letter
        $script:appendixLetter = $letter
        $sel.Style = $doc.Styles.Item('ChapterLabel').NameLocal
        $sel.TypeText("Appendix $letter")
        $sel.TypeParagraph()
        $sel.Style = $doc.Styles.Item($sH1).NameLocal
        $start = $sel.Start
        $sel.TypeText("$letter ")
        $doc.Range($start, $sel.Start).Font.Color = 16777215
        $doc.Range($start, $sel.Start).Font.Size = 1
        $sel.Font.Color = 0; $sel.Font.Size = 24.88
        $sel.TypeText($title)
        $sel.Range.ListFormat.RemoveNumbers()
        $sel.TypeParagraph()
        $sel.Style = $doc.Styles.Item($sNormal).NameLocal
        if ($content.ContainsKey($key)) { & $content[$key] }
    }

    function Typo([string]$t) {
        $t = [regex]::Replace($t, '(?<=\b(?:19|20)\d\d)-(?=(?:(?:19|20)\d\d|\d\d)\b(?!-))', [string][char]0x2013)
        $t = [regex]::Replace($t, '(?<![\w.\)\]])-(?=\d)', [string][char]0x2212)
        return $t
    }
    $idRegex = '(\b[a-z][a-z0-9]*[A-Z][A-Za-z0-9_]*(?:\(\))?|\b[A-Za-z_]+\(\))'
    function TypeRich([string]$txt) {
        foreach ($q in [regex]::Split((Typo $txt), $idRegex)) {
            if ($q -match "^$idRegex$") {
                # Code names are never hyphenated: Word does not hyphenate text without a proofing language.
                $sel.Font.Name = $mono; $sel.Font.Size = [single]10; $sel.LanguageID = 1024; $sel.NoProofing = $true
                $sel.TypeText($q)
                $sel.Font.Name = $font; $sel.Font.Size = [single]11; $sel.LanguageID = 2057; $sel.NoProofing = $false
            } elseif ($q) { $sel.TypeText($q) }
        }
    }
    $script:capPrefix = ''
    $script:appendixLetter = ''
    foreach ($lbl in 'Figure', 'Table') { try { $word.CaptionLabels.Add($lbl) | Out-Null } catch {} }
    function Body([string]$text) {
        $sel.Style = $doc.Styles.Item($sNormal).NameLocal
        $sel.ParagraphFormat.Alignment = 3
        $sel.ParagraphFormat.FirstLineIndent = 14.2
        foreach ($part in [regex]::Split($text, '(\{[TF]:[A-Za-z0-9_]+\})')) {
            if ($part -match '^\{([TF]):([A-Za-z0-9_]+)\}$') {
                $doc.Fields.Add($sel.Range, -1, "REF ref_$($Matches[1])_$($Matches[2]) \h", $false) | Out-Null
                $sel.EndKey(6) | Out-Null
            } elseif ($part) { TypeRich $part }
        }
        $sel.TypeParagraph()
    }
    function Bullets([string[]]$items) {
        $start = $sel.Start
        foreach ($it in $items) { Body $it }
        $r = $doc.Range($start, $sel.Start - 1)
        $r.ParagraphFormat.FirstLineIndent = 0
        $r.ListFormat.ApplyBulletDefault()
        $r.ParagraphFormat.LeftIndent = 28; $r.ParagraphFormat.FirstLineIndent = -14
    }
    function Caption([string]$label, [string]$text, [string]$key = '') {
        $sel.Style = $doc.Styles.Item($sCaption).NameLocal
        $sel.ParagraphFormat.Alignment = 1
        $sel.ParagraphFormat.FirstLineIndent = 0
        $sel.ParagraphFormat.KeepWithNext = [int]($label -eq 'Table') * -1
        $start = $sel.Start
        $sel.TypeText("$label $($script:capPrefix).")
        $doc.Fields.Add($sel.Range, -1, "SEQ $label \* ARABIC \s 1", $false) | Out-Null
        $sel.EndKey(6) | Out-Null
        if ($key) { $doc.Bookmarks.Add("ref_$($label.Substring(0,1))_$key", $doc.Range($start, $sel.Start)) | Out-Null }
        $sel.TypeText(": " + (Typo $text))
        $sel.TypeParagraph()
        $sel.Style = $doc.Styles.Item($sNormal).NameLocal
    }
    function Tbl([string]$caption, [string[]]$headers, [object[]]$rows, [double[]]$widthsCm, [string]$key = '') {
        Caption 'Table' $caption $key
        $sel.ParagraphFormat.KeepWithNext = 0
        $nr = $rows.Count + 1; $nc = $headers.Count
        $t = $doc.Tables.Add($sel.Range, $nr, $nc)
        $t.Borders.Enable = 0
        $t.Range.Font.Size = 9.5
        $t.Range.ParagraphFormat.Alignment = 0
        $t.Range.ParagraphFormat.FirstLineIndent = 0
        $t.Range.ParagraphFormat.SpaceAfter = 1
        $t.Range.ParagraphFormat.SpaceBefore = 1
        $sum = 0; foreach ($wc in $widthsCm) { $sum += $wc * 28.35 }
        $scale = if ($sum -gt $textWidth) { $textWidth / $sum } else { 1 }
        for ($c = 1; $c -le $nc; $c++) {
            $t.Columns.Item($c).Width = [Math]::Max($widthsCm[$c - 1] * 28.35 * $scale, 27)
            $t.Cell(1, $c).Range.Text = (Typo $headers[$c - 1])
        }
        $t.Range.ParagraphFormat.Hyphenation = $false
        $chars = 0; foreach ($row in $rows) { foreach ($c0 in $row) { $chars += ([string]$c0).Length } }
        if ($nr -le 8 -and $chars -le 800) {
            $t.Range.ParagraphFormat.KeepWithNext = -1
            $t.Rows.Item($nr).Range.ParagraphFormat.KeepWithNext = 0
        } else {
            $t.Range.ParagraphFormat.KeepWithNext = 0
            $t.Rows.Item(1).Range.ParagraphFormat.KeepWithNext = -1
        }
        $t.Rows.Item(1).Range.Font.Bold = 1
        $t.Rows.Item(1).HeadingFormat = -1
        for ($r = 0; $r -lt $rows.Count; $r++) {
            for ($c = 1; $c -le $nc; $c++) { $t.Cell($r + 2, $c).Range.Text = (Typo ([string]$rows[$r][$c - 1])) }
        }
        $top = $t.Rows.Item(1).Borders.Item(-1); $top.LineStyle = 1; $top.LineWidth = 12
        $mid = $t.Rows.Item(1).Borders.Item(-3); $mid.LineStyle = 7; $mid.LineWidth = 4
        $bot = $t.Rows.Item($nr).Borders.Item(-3); $bot.LineStyle = 1; $bot.LineWidth = 12
        $sel.EndKey(6) | Out-Null
        $sel.TypeParagraph()
    }
    function Fig([string]$path, [string]$caption, [double]$widthCm, [string]$key = '') {
        $sel.Style = $doc.Styles.Item($sNormal).NameLocal
        $sel.ParagraphFormat.Alignment = 1
        $sel.ParagraphFormat.FirstLineIndent = 0
        $sel.ParagraphFormat.SpaceBefore = 6
        $sel.ParagraphFormat.LineSpacingRule = 0
        $sel.ParagraphFormat.KeepWithNext = -1
        $shape = $sel.InlineShapes.AddPicture($path)
        $ratio = $shape.Height / $shape.Width
        $w = [Math]::Min($widthCm * 28.35, $textWidth)
        if ($script:appendixLetter -eq 'G') { $w = 14.5 * 28.35 }
        if ($w * $ratio -gt 20 * 28.35) { $w = 20 * 28.35 / $ratio }
        $shape.Width = $w
        $shape.Height = $w * $ratio
        $sel.TypeParagraph()
        Caption 'Figure' $caption $key
    }
    . (Join-Path $PSScriptRoot 'conteudo_miguel.ps1')
    . (Join-Path $PSScriptRoot 'conteudo_miguel_intro.ps1')
    . (Join-Path $PSScriptRoot 'conteudo_joao.ps1')
    . (Join-Path $PSScriptRoot 'conteudo_joao_resultados.ps1')
    . (Join-Path $PSScriptRoot 'conteudo_margarida.ps1')
    . (Join-Path $PSScriptRoot 'conteudo_matilde.ps1')
    . (Join-Path $PSScriptRoot 'conteudo_latex_extra.ps1')

    # ---------------- Cover ----------------
    Para ''
    Para 'Faculdade de Engenharia da Universidade do Porto' $sNormal 1 14.4
    Para ''
    $sel.ParagraphFormat.Alignment = 1
    $sel.ParagraphFormat.LineSpacingRule = 0
    $logo = $sel.InlineShapes.AddPicture((Join-Path $PSScriptRoot 'figures\feup_logo.png'))
    $r = $logo.Height / $logo.Width; $logo.Width = 7.5 * 28.35; $logo.Height = $logo.Width * $r
    $sel.TypeParagraph()
    Para '' ; Para ''
    Para 'Volatility Interruptions, Herding and Crash Dynamics in Euronext Lisbon' $sNormal 1 22 $true
    Para ''
    Para 'An agent-based decision support model of the BCP order book' $sNormal 1 16 $false $true
    1..2 | ForEach-Object { Para '' }
    Para "Decision Support Systems 2026/2027 - Master's in Industrial Engineering and Management" $sNormal 1 12 $true
    Para 'Porto, December 2026' $sNormal 1 12
    Para ''
    Para 'Group 2' $sNormal 1 12 $true
    Para ''
    Para 'Supervisors:' $sNormal 1 12 $true
    foreach ($p in 'Prof. Luís Filipe Ribeiro dos Santos Guimarães', 'Prof. Luís Gonçalo Rodrigues Reis Figueira', 'Prof. Diogo Emanuel Pereira Miranda', 'Prof. Nuno André Azevedo Marques') { Para $p $sNormal 1 12 }
    Para ''
    Para 'Students and authors:' $sNormal 1 12 $true
    foreach ($p in 'João Paulo Ferreira Ribeiro up202303467', 'Margarida Carvalhal Martins up202303913', 'Matilde Barroso Costa up202303970', 'Miguel Alexandre da Fonseca Leal up202205197') { Para $p $sNormal 1 12 }

    # ---------------- Epigraph ----------------
    $sel.InsertBreak(7)
    1..24 | ForEach-Object { Para '' }
    if ($content.ContainsKey('Epigraph')) { & $content['Epigraph'] }

    # ---------------- Front matter (roman page numbers) ----------------
    $sel.InsertBreak(7)
    BigTitle 'Executive summary' $false
    if ($content.ContainsKey('Executive summary')) { & $content['Executive summary'] }
    $sel.InsertBreak(7)
    BigTitle 'Contents' $false
    $doc.Fields.Add($sel.Range, -1, 'TOC \o "1-3" \h \z \u', $false) | Out-Null
    $sel.EndKey(6) | Out-Null
    $sel.TypeParagraph()
    $sel.InsertBreak(7)
    BigTitle 'List of Figures' $false
    $doc.Fields.Add($sel.Range, -1, 'TOC \h \z \c "Figure"', $false) | Out-Null
    $sel.EndKey(6) | Out-Null
    $sel.TypeParagraph()
    $sel.InsertBreak(7)
    BigTitle 'List of Tables' $false
    $doc.Fields.Add($sel.Range, -1, 'TOC \h \z \c "Table"', $false) | Out-Null
    $sel.EndKey(6) | Out-Null
    $sel.TypeParagraph()
    $frontSections = $doc.Sections.Count

    # ---------------- Chapters ----------------
    $outline = @(
        @(1, 'Introduction'),
        @(2, 'Context and Motivation'),
        @(2, "Simulation's Objectives"),
        @(2, 'Report Structure'),
        @(1, 'Problem Description'),
        @(2, 'Euronext Lisbon and the PSI'),
        @(2, 'How a Market Fall Propagates'),
        @(2, 'Volatility Interruptions at Euronext'),
        @(2, 'Problem Statement and Research Questions'),
        @(1, 'Data and Stylised Facts'),
        @(2, 'Data Sources'),
        @(2, 'Stylised Facts of the BCP Stock'),
        @(2, 'Real Information Shocks'),
        @(2, 'Key Assumptions'),
        @(1, 'System Modelling'),
        @(2, 'Modelling Approach'),
        @(2, 'Implementation'),
        @(3, 'Main agent'),
        @(3, 'Order Book (Stock agent type)'),
        @(3, 'Volatility Interruptions and Reopening Auction'),
        @(3, 'Fundamentalist agent type'),
        @(3, 'Trend Follower agent type and Herding'),
        @(3, 'Noise Trader agent type'),
        @(3, 'Market Maker agent type'),
        @(3, 'News agent type'),
        @(1, 'Simulation Interface and User Controls'),
        @(2, 'Initial Setup Page'),
        @(2, 'Dashboard'),
        @(2, 'Data Export'),
        @(1, 'Verification, Calibration and Validation'),
        @(2, 'Order Book Tests'),
        @(2, 'Extreme Condition Tests'),
        @(2, 'Calibration'),
        @(2, 'Validation'),
        @(1, 'Experiments and Simulation Scenarios'),
        @(2, 'Baseline Scenario'),
        @(2, 'Large Shock with and without Collars'),
        @(2, 'Shock with a High Share of Trend Followers'),
        @(2, 'Collar Thresholds and Reservation Duration'),
        @(2, 'Optimal Thresholds'),
        @(2, 'Sensitivity Analysis'),
        @(2, 'Monte Carlo Replications'),
        @(1, 'Results'),
        @(2, 'Baseline Scenario: Results'),
        @(2, 'Large Shock with and without Collars: Results'),
        @(2, 'Shock with a High Share of Trend Followers: Results'),
        @(2, 'Collar Thresholds and Reservation Duration: Results'),
        @(2, 'Optimal Thresholds: Results'),
        @(2, 'Sensitivity Analysis: Results'),
        @(2, 'Monte Carlo Replications: Results'),
        @(1, 'Discussion and Interpretation of Results'),
        @(1, 'Conclusions'),
        @(2, 'Final Considerations'),
        @(2, 'Limitations and Future Work')
    )
    $styleOf = @{ 2 = $sH2; 3 = $sH3 }
    foreach ($o in $outline) {
        if ($o[0] -eq 1) { Chapter $o[1]; continue }
        $sel.Style = $doc.Styles.Item($styleOf[$o[0]]).NameLocal
        $sel.TypeText($o[1])
        $sel.TypeParagraph()
        if ($content.ContainsKey($o[1])) { & $content[$o[1]] }
    }

    Unnumbered 'References'
    foreach ($a in 'APPENDIX A: Model Parameters and Initial Configuration',
                   'APPENDIX B: Simulation Dashboard',
                   'APPENDIX C: Order Book Test Output',
                   'APPENDIX D: Calibration Log',
                   'APPENDIX E: Assumptions Register',
                   'APPENDIX F: Results Excel File',
                   'APPENDIX G: Experiment Interfaces (Parameter Variation and Monte Carlo)') { Appendix $a }

    # ---------------- Headers and footers ----------------
    function SetTabs($para) {
        $para.TabStops.ClearAll()
        $para.TabStops.Add($textWidth / 2, 1) | Out-Null
        $para.TabStops.Add($textWidth, 2) | Out-Null
    }
    $s1 = $doc.Sections.Item(1)
    for ($i = 1; $i -le $doc.Sections.Count; $i++) { $doc.Sections.Item($i).PageSetup.DifferentFirstPageHeaderFooter = -1 }
    $f1 = $s1.Footers.Item(1)
    $f1.PageNumbers.NumberStyle = 2
    $f1.PageNumbers.RestartNumberingAtSection = $true
    $f1.PageNumbers.StartingNumber = 1
    $f1.Range.Text = ''
    $doc.Fields.Add($f1.Range, 33) | Out-Null
    $f1.Range.ParagraphFormat.Alignment = 1
    $f1.Range.Font.Name = $font; $f1.Range.Font.Size = 10
    $s1.Footers.Item(2).Range.Text = ''
    $s1.Headers.Item(1).Range.Text = ''
    $s1.Headers.Item(2).Range.Text = ''
    $s1.PageSetup.DifferentFirstPageHeaderFooter = -1

    $s2 = $doc.Sections.Item($frontSections + 1)
    foreach ($k in 1, 2) { $s2.Headers.Item($k).LinkToPrevious = $false; $s2.Footers.Item($k).LinkToPrevious = $false }
    $p2 = $s2.Footers.Item(1).PageNumbers
    $p2.NumberStyle = 0; $p2.RestartNumberingAtSection = $true; $p2.StartingNumber = 1

    $hd = $s2.Headers.Item(1).Range
    $hd.Text = "$headerLeft`t`t$headerRight"
    $hd.Font.Name = $font; $hd.Font.Size = 10
    SetTabs $hd.ParagraphFormat
    $b = $hd.ParagraphFormat.Borders.Item(-3); $b.LineStyle = 1; $b.LineWidth = 4

    $ft = $s2.Footers.Item(1).Range
    $ft.Text = "`t$footerCentre`t#"
    $ft.Font.Name = $font; $ft.Font.Size = 10
    SetTabs $ft.ParagraphFormat
    $fr = $s2.Footers.Item(1).Range
    $pos = $fr.Start + $fr.Text.LastIndexOf('#')
    $ph = $fr.Duplicate; $ph.SetRange($pos, $pos + 1)
    $doc.Fields.Add($ph, 33) | Out-Null

    $s2.Headers.Item(2).Range.Text = ''
    $ff = $s2.Footers.Item(2).Range
    $ff.Text = ''
    $doc.Fields.Add($ff, 33) | Out-Null
    $ff = $s2.Footers.Item(2).Range
    $ff.ParagraphFormat.Alignment = 1
    $ff.Font.Name = $font; $ff.Font.Size = 10

    for ($i = $frontSections + 2; $i -le $doc.Sections.Count; $i++) {
        $s = $doc.Sections.Item($i)
        foreach ($k in 1, 2) { $s.Headers.Item($k).LinkToPrevious = $true; $s.Footers.Item($k).LinkToPrevious = $true }
        $s.Footers.Item(1).PageNumbers.RestartNumberingAtSection = $false
    }

    $doc.Fields.Update() | Out-Null
    $doc.Fields.Update() | Out-Null
    try { foreach ($t in $doc.TablesOfContents) { $t.Update(); $t.Range.Font.Color = -16777216; $t.Range.Font.Size = 11 } } catch { }
    try { foreach ($tof in $doc.TablesOfFigures) { $tof.Update() } } catch { }
    try { foreach ($t in $doc.TablesOfContents) { $t.Range.Font.Color = -16777216; $t.Range.Font.Size = 11 } } catch { }
    while ($true) {
        $r = $doc.Content
        $fd = $r.Find
        $fd.ClearFormatting()
        $fd.Text = '^^'
        $fd.Forward = $true
        $fd.Wrap = 0
        if (-not $fd.Execute()) { break }
        $s0 = $r.Start
        $tail = $doc.Range($r.End, [Math]::Min($r.End + 12, $doc.Content.End)).Text
        $m = [regex]::Match($tail, '^(\([^)]{1,8}\)|\d+)')
        $r.Delete() | Out-Null
        if ($m.Success) { $doc.Range($s0, $s0 + $m.Length).Font.Superscript = $true }
    }
    $doc.SaveAs2($OutPath, 16)
    $pdf = [System.IO.Path]::ChangeExtension($OutPath, '.pdf')
    # Tagged PDF (DocStructureTags) with heading bookmarks: keeps the reading order, so text copies correctly.
    $doc.ExportAsFixedFormat($pdf, 17, $false, 0, 0, 1, 1, 0, $true, $true, 1, $true, $true, $false)
    $doc.Close($false)
    "OK $OutPath"
}
catch { Write-Output ("ERRO: " + $_.Exception.Message + " | " + $_.InvocationInfo.PositionMessage) }
finally {
    $word.Quit()
    [System.Runtime.InteropServices.Marshal]::ReleaseComObject($word) | Out-Null
}
