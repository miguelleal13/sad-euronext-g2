# Extra sections used only by gerar_relatorio_latex.ps1 (epigraph and executive summary).

$content['Epigraph'] = {
    Para ([char]0x201C + 'The purpose of computing is insight, not numbers.' + [char]0x201D) $sNormal 2 11 $false $true
    Para ''
    Para ''
    Para 'Richard W. Hamming' $sNormal 2 11
}

$content['Executive summary'] = {
    Body 'Euronext Lisbon interrupts continuous trading when the price of a share moves too far in a short time. For the constituents of the PSI, such as Banco Comercial Português (BCP), a trade more than 3% away from the last price (dynamic collar) or more than 8% away from the reference price (static collar) starts a reservation period of 3 minutes, after which trading resumes through a reopening auction. The market operator needs to know whether these interruptions limit crashes, at what cost in liquidity, and which thresholds and durations give the best balance. Real data cannot answer this, because the same fall never happens twice, once with and once without collars.'
    Body 'This project built in AnyLogic an agent-based model of the BCP order book under the rules of Euronext Lisbon, used as a decision support tool. The order book is written in Java, with price-time priority, collars, reservations and reopening auctions, and was tested before any investor was added. Fundamentalists, trend followers who herd through a social network, noise traders and a market maker trade in it, and the model is driven by the real information that reached BCP in 2023-2024. It reproduces the seven daily stylised facts of BCP fixed before the calibration and, with its parameters frozen, the price facts of a calm period (2025-2026) and of a crisis (COVID-19, 2020-2021).'
    Body 'About 3 000 runs of a -10% information shock, placed on a calm day of the real calendar, varied the collar thresholds, the reservation duration, the share of trend followers and the herding threshold. The main findings are:'
    Bullets @(
        'in a market like the calibrated BCP, crashes are rare and the current collars change the maximum fall by only 0.3 points, at the cost of about 10 minutes without continuous trading;',
        'as the share of trend followers grows, crashes become almost certain and the collars reduce the maximum fall significantly, by up to 8 points; they never change the level at which the price settles, which reflects the information;',
        'the static collar does the work; the dynamic collar was never binding in the model, and a 10-minute reservation adds stopped time without a consistent gain over 3 minutes;',
        'the cost of the collars is time without continuous trading, not spread or volume; the wide static thresholds of 10% to 12% give the most protection per minute stopped (with 60 trend followers, 12% avoids almost the same fall as the current 8% with 29 instead of 72 minutes of reservation), and 5% to 6% reduce the number of crashes the most, at the cost of two hours or more without trading.'
    )
    Body 'The recommendation, which is not investment advice, depends on the condition of the market ({T:recCollar}). In normal conditions, like those of BCP today, the collars do not reduce the fall, so the static threshold can be widened from 8% to 10% to 12% to stop the market less. In fragile markets the same 10% to 12% remains the most efficient choice; a tighter 5% to 6% is worth it only when avoiding a crash is the priority and two hours without trading are acceptable. In every case the 3-minute reservation should be kept, and the dynamic threshold can stay as it is. Because the investors never run out of cash and the market maker never withdraws, the falls are conservative estimates.'
    Body 'Keywords: agent-based simulation; circuit breakers; volatility interruptions; herding; order book; Euronext Lisbon; decision support.'
    $kw = $sel.Paragraphs.Item(1).Previous(1).Range; $kw.SetRange($kw.Start, $kw.Start + 9); $kw.Font.Bold = 1; $kw.ParagraphFormat.SpaceBefore = 12; $kw.ParagraphFormat.FirstLineIndent = 0
}

$content['APPENDIX G: Experiment Interfaces (Parameter Variation and Monte Carlo)'] = {
    Body 'All scenarios were set up in AnyLogic as Parameter Variation experiments with the top-level agent Main and the common settings described in Chapter 7; {T:expOverview} lists the parameters varied in each of them. As an example, the figures below show the experiment Cenario2 as it is set up in AnyLogic ({F:apGExample1} to {F:apGExample3}).'
    $caps = @('parameters of the experiment (fixed values and the range of collarSet)', 'parameters of the experiment (continued)', 'model time, randomness and replications')
    for ($i = 1; $i -le 3; $i++) {
        $f = Join-Path $PSScriptRoot "figures\apG_cenario2_$i.png"
        if (Test-Path $f) { Fig $f "Experiment Cenario2 in AnyLogic: $($caps[$i - 1])" 14.5 "apGExample$i" }
    }
}
