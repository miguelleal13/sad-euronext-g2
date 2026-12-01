# Extra sections used only by gerar_relatorio_latex.ps1 (epigraph and executive summary).

$content['Epigraph'] = {
    Para ([char]0x201C + 'Markets can remain irrational longer than you can remain solvent.' + [char]0x201D) $sNormal 2 11 $false $true
    Para ''
    Para ''
    Para 'John Maynard Keynes (attributed)' $sNormal 2 11
}

$content['Executive summary'] = {
    Body 'Euronext Lisbon interrupts continuous trading when the price of a share moves too far in a short time. For the constituents of the PSI, such as Banco Comercial Português (BCP), a trade more than 3% away from the last price (dynamic collar) or more than 8% away from the reference price (static collar) starts a reservation period of 3 minutes, after which trading resumes through a reopening auction. The question for the market operator is whether these interruptions limit crashes, at what cost in liquidity, and which thresholds and durations give the best balance. It cannot be answered with real data, because the same fall never happens twice, once with and once without collars.'
    Body 'To answer it, this project built in AnyLogic an agent-based model of the BCP order book under the rules of Euronext Lisbon. The order book is written in Java, with price-time priority, the dynamic and static collars, reservation periods and reopening auctions, and it was tested before any investor was added. Four types of investors trade in it: fundamentalists, trend followers who herd through a social network, noise traders and a market maker. The model is driven by the real information that reached BCP in 2023-2024. It reproduces the seven daily stylised facts of BCP fixed before the calibration and, with its parameters frozen, the price facts of a calm period (2025-2026) and of a crisis (COVID-19, 2020-2021). An initial setup page and a dashboard let a user choose a scenario and follow it.'
    Body 'A -10% information shock was placed on a calm day of the real calendar (5 September 2024) and simulated about 3 000 times, with 30 replications per configuration, varying the collar thresholds, the duration of the reservation, the share of trend followers and the herding threshold, and testing the five most influential unobservable parameters. The main findings are:'
    Bullets @(
        'in a market like the calibrated BCP (13 trend followers), the shock produces an excess fall of about 5.5 points beyond the information, crashes are rare (3 of 30 runs) and the current collars change the maximum fall by only 0.3 points, at the cost of about 10 minutes without continuous trading;',
        'as the share of trend followers grows, crashes become almost certain (27 to 30 of 30 runs from 30 trend followers onwards) and the collars reduce the maximum fall significantly, by up to 8 points;',
        'the static collar does the work; the dynamic collar was never binding in the model, where the price falls through many small trades, and a 10-minute reservation adds stopped time without a consistent gain over 3 minutes;',
        'the cost of the collars is time without continuous trading, not a wider spread or a lower volume: in the most fragile market a static threshold of 6% cuts the maximum fall from -26.8% to -20.2% but stops the market for almost two hours on the day of the shock, while 12% keeps about two thirds of that reduction with about half an hour.'
    )
    Body 'The recommendation that follows from the model, which is not investment advice, is to keep the volatility interruptions and the 3-minute reservation and to rely on the static collar: it costs little in normal conditions and limits the excess fall substantially in fragile, herding-driven markets. How tight the static threshold should be depends on how much stopped time the market operator is willing to accept, a trade-off that the model quantifies. Because the investors of the model never run out of cash and the market maker never withdraws, the falls are conservative estimates, and the result should be confirmed with a model that includes forced selling before it is used for policy.'
}
