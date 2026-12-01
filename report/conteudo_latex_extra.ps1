# Extra sections used only by gerar_relatorio_latex.ps1 (epigraph and executive summary).

$content['Epigraph'] = {
    Para ([char]0x201C + 'Markets can remain irrational longer than you can remain solvent.' + [char]0x201D) $sNormal 2 11 $false $true
    Para ''
    Para ''
    Para 'John Maynard Keynes (attributed)' $sNormal 2 11
}

$content['Executive summary'] = {
    Body 'Euronext Lisbon interrupts continuous trading when the price of a share moves too far in a short time. For the constituents of the PSI, such as Banco Comercial Português (BCP), a trade more than 3% away from the last price (dynamic collar) or more than 8% away from the reference price (static collar) starts a reservation period of 3 minutes, after which trading resumes through a reopening auction. The market operator needs to know whether these interruptions limit crashes, at what cost in liquidity, and which thresholds and durations give the best balance. Real data cannot answer this, because the same fall never happens twice, once with and once without collars.'
    Body 'This project built in AnyLogic an agent-based model of the BCP order book under the rules of Euronext Lisbon, used as a decision support tool. The order book is written in Java, with price-time priority, collars, reservations and reopening auctions, and was tested before any investor was added. Fundamentalists, trend followers who herd through a social network, noise traders and a market maker trade in it, and the model is driven by the real information that reached BCP in 2023-2024. It reproduces the seven daily stylised facts of BCP fixed before the calibration and, with its parameters frozen, the price facts of a calm period (2025-2026) and of a crisis (COVID-19, 2020-2021).'
    Body 'About 3 000 runs of a -10% information shock, placed on a calm day of the real calendar, varied the collar thresholds, the reservation duration, the share of trend followers and the herding threshold. The main findings are:'
    Bullets @(
        'in a market like the calibrated BCP, crashes are rare and the current collars change the maximum fall by only 0.3 points, at the cost of about 10 minutes without continuous trading;',
        'as the share of trend followers grows, crashes become almost certain and the collars reduce the maximum fall significantly, by up to 8 points; they never change the level at which the price settles, which reflects the information;',
        'the static collar does the work; the dynamic collar was never binding in the model, and a 10-minute reservation adds stopped time without a consistent gain over 3 minutes;',
        'the cost of the collars is time without continuous trading, not spread or volume, and the wide static thresholds of 10% to 12% give the most protection per minute stopped in every market: with 60 trend followers 12% avoids practically the same fall as the current 8% (4.2 against 4.7 points) with 29 instead of 72 minutes of reservation; only the tight thresholds of 5% to 6% reduce the number of crashes, at the cost of two hours or more without trading.'
    )
    Body 'The recommendation, which is not investment advice, depends on the condition of the market ({T:recCollar}). In normal conditions, like those of BCP today, the collars do not reduce the fall, so the static threshold can be widened from 8% to 10% to 12% to stop the market less. In fragile markets the same 10% to 12% remains the most efficient choice; a tighter 5% to 6% is worth it only when avoiding a crash is the priority and two hours without trading are acceptable. In every case the 3-minute reservation should be kept, and the dynamic threshold can stay as it is. Because the investors never run out of cash and the market maker never withdraws, the falls are conservative estimates.'
    Body 'Keywords: agent-based simulation; circuit breakers; volatility interruptions; herding; order book; Euronext Lisbon; decision support.'
    $kw = $sel.Paragraphs.Item(1).Previous(1).Range; $kw.SetRange($kw.Start, $kw.Start + 9); $kw.Font.Bold = 1
}

$content['APPENDIX G: Experiment Interfaces (Parameter Variation and Monte Carlo)'] = {
    Body 'All scenarios were set up in AnyLogic as Parameter Variation experiments with the top-level agent Main. They share the same settings: the run starts on day 369 of the shock file (startDay = 369, 13 June 2024) with initialPrice = 0.3494, lasts 120 trading days (stop time 61 200 minutes), and each configuration is replicated 30 times with the random generator new Random(1000 + getCurrentReplication()), so that the same replication number uses the same random numbers in every configuration. The replications were run one at a time. {T:apGExperiments} summarises every experiment; the experiment Cenario2 is shown below as an example of how they are set up in AnyLogic ({F:apGExample1} to {F:apGExample3}).'
    Tbl 'Parameter Variation experiments of the scenarios (30 replications per configuration)' @('Experiment', 'scenario', 'Parameters varied (the others at their calibrated values)', 'Config.', 'Runs') @(
        @('Base', 'base', 'collarSet 0 and 2; no shock (shockOn = false)', '2', '60'),
        @('Cenario2', 'shock', 'collarSet 0 and 2; shock of -10% (shockOn = true)', '2', '60'),
        @('Cenario3', 'herd', 'nChartists = 60; herdThreshold 1 to 4; collarSet 0 and 2; shock', '8', '240'),
        @('Cenario4', 'grid', 'collarSet 0 to 3; haltShort 3 and 10; nChartists 10 to 60 (step 10); shock', '48', '1 440'),
        @('Limiares (calibrated market)', 'limiares', 'collarSet = 4; customDyn 0.02 to 0.05; customStat 0.06 to 0.12; shock', '16', '480'),
        @('Limiares (with herding)', 'limiares', 'nChartists = 60; collarSet = 4; customDyn = 0.03; customStat 0.06 to 0.12; shock', '4', '120'),
        @('Sens_orderLife', 'shock', 'orderLife 17.5 and 52.5; collarSet 0 and 2; shock', '4', '120'),
        @('sensibilidade_noiseRate', 'shock', 'noiseRate 0.5 and 1.5; collarSet 0 and 2; shock', '4', '120'),
        @('Sens_nChartists', 'shock', 'nChartists 7 and 20; collarSet 0 and 2; shock', '4', '120'),
        @('Sens_trendThreshold', 'shock', 'trendThreshold 0.0025 and 0.0075; collarSet 0 and 2; shock', '4', '120'),
        @('Sens_nNoise', 'shock', 'nNoise 15 and 45; collarSet 0 and 2; shock', '4', '120'),
        @('Total', '', '', '', '3 000')
    ) @(3.7, 1.8, 6.9, 1.4, 1.4) 'apGExperiments'
    $caps = @('parameters of the experiment (fixed values and the range of collarSet)', 'parameters of the experiment (continued)', 'model time, randomness and replications')
    for ($i = 1; $i -le 3; $i++) {
        $f = Join-Path $PSScriptRoot "figures\apG_cenario2_$i.png"
        if (Test-Path $f) { Fig $f "Experiment Cenario2 in AnyLogic: $($caps[$i - 1])" 14.5 "apGExample$i" }
    }
}
