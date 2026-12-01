# Extra sections used only by gerar_relatorio_latex.ps1 (epigraph and executive summary).

$content['Epigraph'] = {
    Para ([char]0x201C + 'Markets can remain irrational longer than you can remain solvent.' + [char]0x201D) $sNormal 2 11 $false $true
    Para ''
    Para ''
    Para 'John Maynard Keynes (attributed)' $sNormal 2 11
}

$content['Executive summary'] = {
    Body 'Euronext Lisbon stops continuous trading for 3 minutes when the price of a PSI share such as Banco Comercial Português (BCP) moves more than 3% from the last trade or 8% from the reference price, and resumes it through an auction. The market operator needs to know whether these interruptions limit crashes, at what cost in liquidity, and which thresholds and durations work best, a question that real data cannot answer because the same fall never happens twice.'
    Body 'This project built in AnyLogic an agent-based model of the BCP order book under the Euronext rules, driven by the real information of 2023-2024 and validated out of sample in 2025-2026 and in the COVID-19 crisis. About 3 000 runs of a -10% information shock lead to four findings:'
    Bullets @(
        'in a market like the calibrated BCP, crashes are rare and the current collars change the maximum fall by only 0.3 points, at the cost of about 10 minutes without trading;',
        'as trend followers grow, crashes become almost certain and the collars cut the fall by up to 8 points;',
        'the static collar does the work, and a 10-minute reservation adds stopped time without a consistent gain over 3 minutes;',
        'the cost is time without trading, not spread or volume: a 6% static threshold cuts the fall the most but stops the market for almost two hours, while 12% keeps two thirds of the gain with about half an hour.'
    )
    Body 'Recommendation (not investment advice): keep the interruptions and the 3-minute reservation and rely on the static collar; how tight it should be depends on how much stopped time the operator accepts. The falls are conservative, because the model has no forced selling.'
}
