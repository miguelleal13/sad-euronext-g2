# Text of Miguel's sections, inserted by gerar_relatorio.ps1 under the matching heading.
# Helpers available: Body, Tbl, Fig.

$figDir = Join-Path $PSScriptRoot 'figures'

$content = @{}

$content['Main agent'] = {
    Body 'The Main agent is the top-level agent of the model. It holds every agent population and the global parameters, so that scenarios can be changed without modifying the model logic, together with three utility functions shared by all agents. The model time unit is the minute, and one trading day corresponds to 510 minutes, the length of the continuous trading session of Euronext Lisbon (08:00-16:30).'
    Body '{T:mainParams} lists the main parameters and variables of the market core; the parameters of the investors are presented with each agent type, and Appendix A lists every parameter with its value.'
    Tbl 'Key parameters and variables present in the Main agent' @('Name', 'Type', 'Value', 'Description') @(
        @('initialPrice', 'Parameter', '0.1464', 'Initial price and fundamental value of the stock (EUR): price of BCP at the start of the calibration period'),
        @('tickSize', 'Parameter', '0.0001', 'Minimum price increment (EUR)'),
        @('haltShort', 'Parameter', '3', 'Duration of a reservation period (min)'),
        @('haltLong', 'Parameter', '10', 'Duration of a repeated static reservation (min)'),
        @('auctionCollar', 'Parameter', '0.06', 'Auction collar: the reopening auction price is limited to this distance from the last price before the reservation'),
        @('startDay', 'Parameter (int)', '0', 'Day of the shock file at which the run starts (369 = 13 June 2024 in the scenarios); initialPrice must be the close of the previous day'),
        @('realShocks', 'Parameter (boolean)', 'true', 'Replaces the random news by the real information shocks read from shocksFile'),
        @('tradeDuringHalt', 'Parameter (boolean)', 'true', 'Fundamentalists and trend followers keep submitting orders during a reservation period'),
        @('runTests', 'Parameter (boolean)', 'false', 'Runs the order book tests at start-up'),
        @('fundamentalValue', 'Variable', 'initialPrice', 'Fundamental value of the stock, changed by news'),
        @('dynamicThreshold', 'Variable', '0.03', 'Dynamic collar, relative to the last traded price'),
        @('staticThreshold', 'Variable', '0.08', 'Static collar, relative to the reference price'),
        @('collarsActive', 'Variable (boolean)', 'true', 'Switches the volatility interruptions on or off'),
        @('activity', 'Variable', '1', 'Activity level of the day; multiplies the order sizes of the noise traders')
    ) @(3.2, 3.2, 2.3, 7.3) 'mainParams'
    Tbl 'Key functions present in the Main agent' @('Function', 'Description') @(
        @('roundTick(p)', 'Rounds a price to the tick size'),
        @('onFill(t, side, q, p)', 'Updates the cash and the position of a trader after one of its orders is executed'),
        @('broadcast(msg)', 'Delivers a message (HALT, REOPEN or SHOCK) to the statecharts of all agents')
    ) @(4.5, 11.5)
}

$content['Order Book (Stock agent type)'] = {
    Body 'The Stock agent type represents the BCP share and its limit order book. Following the recommendation received on the project proposal, the order book was implemented in Java and was built and tested before any trading agent was added to the model. Each order is a lightweight Java object (class Order) holding an identifier, the side (buy or sell), the limit price, the quantity left to execute, the submission time, the expiry time and a reference to the submitting agent. Representing orders as plain objects rather than as agents also keeps the model within the limits of AnyLogic PLE, which allows at most 50 000 dynamically created agents, since a single run generates millions of orders.'
    Body 'The order book is modelled as a queueing system with two priority queues. The bid queue is ordered by decreasing price and the ask queue by increasing price; orders with the same price are served by order of arrival, which is the price-time priority rule used by Euronext (first come, first served within each price level). Orders that are not executed within their lifetime leave the book, which represents order cancellations (reneging); the lifetime of each order is drawn uniformly between 0.3 and 1.7 times orderLife. A third queue, pending, holds the orders received during a reservation period until the reopening auction.'
    Body 'Matching is triggered every time an order arrives. While the best bid price is greater than or equal to the best ask price, a trade is executed at the price of the order that was already resting in the book, for the smallest of the two quantities, and fully executed orders leave their queue. An aggressive order can therefore sweep several price levels, which reproduces the behaviour of a market order. Before each trade, the function collarHit checks whether the trade price would breach a volatility collar; if it does, the trade is not executed, and a reservation period starts (Section 4.2.3).'
    Tbl 'Key variables present in the Stock agent type' @('Name', 'Type', 'Description') @(
        @('bids, asks', 'PriorityQueue<Order>', 'The two sides of the order book, with price-time priority'),
        @('pending', 'ArrayList<Order>', 'Orders received during a reservation, waiting for the reopening auction'),
        @('lastPrice', 'double', 'Last traded price'),
        @('refPrice', 'double', 'Reference price of the static collar (opening or last auction price)'),
        @('ma', 'double', 'Moving average of the price, used by the trend followers'),
        @('halted', 'boolean', 'True during a reservation period'),
        @('volume', 'long', 'Cumulative traded volume'),
        @('lastStaticDir', 'int', 'Direction of the last static collar of the day (+1 or -1)')
    ) @(3.0, 4.2, 8.8)
    Tbl 'Key functions present in the Stock agent type' @('Function', 'Description') @(
        @('order(trader, side, price, qty)', 'Entry point used by all agents: creates an order and adds it to the book, or to the pending queue during a reservation'),
        @('match()', 'Executes trades while the best bid and the best ask cross'),
        @('execute(b, a, p, q)', 'Executes one trade: updates the last price, the volume and the traders, and removes filled orders'),
        @('bestBid(), bestAsk(), mid(), spread()', 'Best prices, mid price and bid-ask spread of the book'),
        @('cancelAll(a)', 'Cancels every order of a given agent'),
        @('collarHit(p)', 'Checks the dynamic and static collars before a trade and starts a reservation when one is breached'),
        @('runAuction()', 'Reopening auction (Section 4.2.3)'),
        @('testBook(), check(name, ok)', 'Order book tests (Section 6.1)')
    ) @(5.5, 10.5)
    Tbl 'Key events present in the Stock agent type' @('Event', 'Trigger', 'Description') @(
        @('matchEvent', 'Called by the model', 'Restarts matching after a reopening auction'),
        @('purgeEvent', 'Every minute', 'Removes the orders whose lifetime has expired'),
        @('dayEvent', 'Every 510 minutes', 'Starts a new trading day: the last price becomes the reference of the static collar'),
        @('maEvent', 'Every minute', 'Updates the moving average: ma = ma + (lastPrice - ma) / maWindow')
    ) @(3.0, 3.5, 9.5)
}

$content['Volatility Interruptions and Reopening Auction'] = {
    Body 'The volatility interruptions follow the Euronext trading safeguards for the constituents of its main indices, including the PSI. A reservation period starts when a trade would occur more than 3% away from the last traded price (dynamic collar) or more than 8% away from the reference price, which is the opening price or the price of the last auction (static collar). The reservation lasts 3 minutes and is extended to 10 minutes when the static collar is triggered again in the same direction on the same day. Trading then resumes through a reopening auction.'
    Body 'This mechanism is implemented with a statechart in the Stock agent type, shown in {F:stockChart} and described in {T:stockStates}. When a reservation starts, every agent receives a HALT message and new orders are kept in the pending queue; at the end of the auction, a REOPEN message is sent and continuous trading resumes.'
    Fig (Join-Path $figDir 'stock_statechart.png') 'Statechart defining the trading phases of the Stock agent type' 9.5 'stockChart'
    Tbl 'States and transitions of the Stock agent type statechart' @('State', 'Meaning', 'Transitions') @(
        @('Continuous', 'Continuous trading (initial state)', 'To ReservDynamic on message DYNAMIC; to ReservStatic on STATIC; to ReservStatic10 on STATIC_REPEAT'),
        @('ReservDynamic', 'Reservation after a breach of the dynamic collar', 'To Auction after haltShort (3 min)'),
        @('ReservStatic', 'Reservation after a breach of the static collar', 'To Auction after haltShort (3 min)'),
        @('ReservStatic10', 'Static collar breached again in the same direction', 'To Auction after haltLong (10 min)'),
        @('Auction', 'Reopening auction: the pending orders enter the book', 'To Continuous after 0.01 min, executing runAuction() and endHalt()')
    ) @(3.2, 5.5, 7.3) 'stockStates'
    Body 'The reopening auction sets a single uncrossing price. For every candidate price p (the limit prices present in the book), the demand is the quantity of bids with a price greater than or equal to p and the supply is the quantity of asks with a price lower than or equal to p; the executable volume is the minimum of the two. The auction selects the price with the largest executable volume and, in case of a tie, the one closest to the last traded price. Following the Euronext rules for PSI constituents, the auction price is limited to ±6% (parameter auctionCollar) of the last price before the reservation: if the best price lies outside this range, it is set to the closest limit and only the orders that cross at that price are executed. If no order can be executed within the collar while the book remains crossed outside it, the last price is moved to the collar limit and a new reservation follows, so that the reference approaches the price at which the market wants to trade by at most 6% per auction. This follows the Euronext procedure, in which the thresholds are modified and, depending on the direction of the market, the upper or lower threshold becomes the new reference price (Euronext, 2021, section 4.2.4); consecutive reservations less than one minute apart are therefore counted as a single interruption in the analysis. All crossing orders are executed at that single price, which becomes the new reference price of the static collar.'
    Body '{F:halts} shows the mechanism at work in a deliberately volatile market (noise traders with a price dispersion of 5%): every HALT is followed by a REOPEN 3.01 minutes later, that is, the 3-minute reservation plus the auction.'
    Fig (Join-Path $figDir 'reservations_demo.png') 'Reservation periods in a volatile market: every HALT is followed by a REOPEN 3.01 minutes later' 6.0 'halts'
}

$content['Noise Trader agent type'] = {
    Body 'Noise traders represent uninformed participants and provide the baseline trading volume and liquidity of the market. They have no statechart: each noise trader submits orders at random instants, according to a Poisson process with rate noiseRate per minute. Each order is a buy or a sell with equal probability, has a limit price drawn from a normal distribution centred on the mid price with relative standard deviation noiseSigma, and a quantity drawn uniformly between 100 and 1000 shares and multiplied by the activity level of the day (variable activity of the Main agent). At the start of every trading day the event activityEvent updates the logarithm of this level as a first-order autoregressive process (persistence activityPersist, standard deviation activitySigma) and raises it on days with company news (activityNewsJump) and in proportion to the size of the sector shock and of the unidentified information of the day (activitySectorJump and activityResidJump), so that trading volume is persistent from one day to the next and higher on days with information. This mechanism was added during the calibration (Section 6.3). Noise traders keep submitting orders during reservation periods, and so do fundamentalists and trend followers in the calibrated model (parameter tradeDuringHalt); these orders wait in the pending queue and take part in the reopening auction, as in the real market.'
    Tbl 'Key variables and events present in the Noise Trader agent type' @('Name', 'Type', 'Description') @(
        @('cash', 'Variable (double)', 'Available cash; set to a very large value so that noise traders are never constrained'),
        @('position', 'Variable (int)', 'Number of shares held (may become negative)'),
        @('trade', 'Event (rate noiseRate)', 'Submits a random buy or sell order around the mid price')
    ) @(3.0, 4.2, 8.8)
}

$content['Order Book Tests'] = {
    Body 'Before any trading agent was added, the order book was verified with six scripted tests (function testBook), run with no agents in the model. Each test submits known orders and checks that the resulting state of the book is the expected one. The tests are run again after every change to the Stock agent type. {T:tests} describes them and {F:tests} shows the output of the last run, in which all checks passed.'
    Tbl 'Order book tests' @('#', 'Situation', 'Expected behaviour', 'Result') @(
        @('1', 'Buy 100 at 0.50 and sell 100 at 0.51', 'No trade, since the prices do not cross; spread of 0.01', 'Pass'),
        @('2', 'Sell 40 at 0.50', '40 shares traded at 0.50, the price of the resting bid; 60 shares remain on the bid', 'Pass'),
        @('3', 'Buy 10 at 0.50 after the first bid, then sell 65 at 0.50', 'The first bid is filled before the second (first come, first served within the price level); the second bid keeps 5', 'Pass'),
        @('4', 'Sell 100 at 0.52, then buy 150 at 0.52', 'The buy order sweeps two levels: 100 at 0.51 and 50 at 0.52; last price of 0.52', 'Pass'),
        @('5', 'Sell at 0.40 against the bid at 0.50, with collars active', 'The trade (-3.8% from the last price) is blocked and a reservation starts: HALT at t = 0 and REOPEN at t = 3.01 min', 'Pass'),
        @('6', 'Cancel all orders', 'The order book is empty', 'Pass')
    ) @(0.8, 4.7, 8.8, 1.7) 'tests'
    Fig (Join-Path $figDir 'order_book_tests.png') 'Output of the order book tests' 9.0 'tests'
}

$content['APPENDIX A: Model Parameters and Initial Configuration'] = {
    Body 'This appendix lists every parameter of the Main agent of the final model (round 11 of the calibration) with its default value, and the configuration used in the scenarios. The default values reproduce the calibration run over the 509 trading days of 2023-2024; the scenarios change only the values listed in the last table. The justification of each value is given in the assumptions register (Appendix E).'
    Tbl 'Parameters of the market and of the collars' @('Parameter', 'Default', 'Meaning') @(
        @('initialPrice', '0.1464', 'Initial price and fundamental value (EUR): close of BCP on 30 December 2022'),
        @('tickSize', '0.0001', 'Price increment (EUR)'),
        @('orderLife', '35', 'Mean lifetime of an unexecuted order (min); each order lives orderLife x U(0.3, 1.7)'),
        @('maWindow', '50', 'Memory of the moving average used by trend followers (min)'),
        @('collarSet', '2', 'Collar set: 0 none, 1 2%/5%, 2 3%/8% (current), 3 5%/10%, 4 custom'),
        @('customDyn / customStat', '0.03 / 0.08', 'Dynamic and static thresholds used when collarSet = 4'),
        @('haltShort / haltLong', '3 / 10', 'Duration of a reservation and of a repeated static reservation (min)'),
        @('auctionCollar', '0.06', 'Limit of the reopening auction price around the last price'),
        @('tradeDuringHalt', 'true', 'Fundamentalists and trend followers keep submitting orders during a reservation'),
        @('runTests', 'false', 'Runs the order book tests at start-up')
    ) @(3.6, 2.4, 10.0) 'apParMarket'
    Tbl 'Parameters of the investors' @('Parameter', 'Default', 'Meaning') @(
        @('nNoise / noiseRate / noiseSigma', '30 / 1 / 0.002', 'Number of noise traders, orders per minute each, dispersion of their prices around the mid-quote'),
        @('nFundamentalists / fundRate / fundBand', '40 / 0.2 / 0.01', 'Number of fundamentalists, decisions per minute each, band around their value'),
        @('nChartists / chartRate / trendThreshold', '13 / 0.2 / 0.005', 'Number of trend followers, decisions per minute each, threshold of the trend signal'),
        @('herdThreshold / panicDuration', '2 / 10', 'Sell signals from neighbours that trigger panic; duration of the panic (min)'),
        @('shockPanicProb', '0.3', 'Probability that a trend follower panics when a negative shock is announced'),
        @('mmSpread / mmQty', '0.004 / 2000', 'Quoted spread of the market maker and quantity on each side'),
        @('attPersist / attWeight / useAttChart', '0.7 / 0.6 / false', 'Attention of the trend followers (round 8b); switched off in the final model'),
        @('useAttNoise', 'false', 'Attention applied to the noise traders (tested in round 8b, not used)')
    ) @(5.6, 2.8, 7.6) 'apParAgents'
    Tbl 'Parameters of the information and of the volume' @('Parameter', 'Default', 'Meaning') @(
        @('realShocks', 'true', 'Uses the real daily information shocks instead of random news'),
        @('shocksFile', 'choques_reais.csv', 'File with the daily sector, Portuguese market and announcement shocks'),
        @('startDay', '0', 'Day of the shock file at which the run starts'),
        @('useResid / residBlock', 'true / 8', 'Unidentified daily information, drawn from the real residuals of 2023-2024 in blocks of 8 days'),
        @('activityPersist / activitySigma', '0.411 / 0.05', 'Persistence and random part of the daily activity level of the noise traders'),
        @('activityNewsJump', '0.329', 'Increase of the log activity on announcement days'),
        @('activitySectorJump / activityResidJump', '0.140 / 0.285', 'Increase of the log activity per 1.65% of sector move and of unidentified move'),
        @('newsRate', '0.002', 'Random news per minute, used only when realShocks = false'),
        @('shockOn / shockTime / shockSize', 'false / 30600 / -0.10', 'Scenario shock: on or off, minute (start of day 60) and size')
    ) @(5.6, 3.2, 7.2) 'apParInfo'
    Body 'At the start of a run the fundamentalists and trend followers receive 10^9 EUR in cash and 10^9 shares, the noise traders 10^9 EUR and no shares, and the market maker no cash and no shares; the fundamental value is set to initialPrice, and the trend followers are connected in a small-world network in which each one is linked to its three next neighbours on a ring, with a 5% probability of linking instead to a random trend follower.'
    Tbl 'Configuration of the scenario runs' @('Setting', 'Value') @(
        @('startDay', '369 (13 June 2024)'),
        @('initialPrice', '0.3494 (close of BCP on 12 June 2024)'),
        @('Length of a run', '120 trading days (61 200 min), days 369 to 488 of the shock file'),
        @('Shock', 'shockOn = true, shockSize = -0.10, shockTime = 30 600 (5 September 2024)'),
        @('Replications', '30 per configuration, seed 1000 + replication number, run one at a time')
    ) @(4.0, 12.0) 'apScenarioConfig'
}

$content['APPENDIX C: Order Book Test Output'] = {
    Body 'The order book tests of Section 6.1 are run by setting runTests = true and nNoise = 0 in the Main agent and starting the Simulation experiment. Each check prints PASS or FAIL in the AnyLogic console. The final model prints the following eleven checks, all PASS, followed by the reservation opened by test 5.'
    Tbl 'Console output of the order book tests (final model)' @('Console line', 'What is checked') @(
        @('PASS 1. no crossing: volume 0', 'Buy at 0.50 and sell at 0.51 do not trade'),
        @('PASS 1. spread 0.01', 'Best ask minus best bid is 0.01'),
        @('PASS 2. executes 40 at 0.50', 'A sell of 40 at 0.50 trades at the price of the resting bid'),
        @('PASS 2. 60 left on the bid', 'Partial execution: 60 shares remain on the bid'),
        @('PASS 3. FCFS: volume 105', 'The older bid is filled first at the same price'),
        @('PASS 3. FCFS: second bid keeps 5', 'The newer bid keeps the 5 shares not filled'),
        @('PASS 4. sweeps two levels: volume 255', 'A buy of 150 consumes the asks at 0.51 and 0.52'),
        @('PASS 4. last price 0.52', 'The last trade is at the second level'),
        @('PASS 4. 50 left at 0.52', 'The remaining 50 shares stay on the ask at 0.52'),
        @('PASS 5. collar: trade blocked', 'A trade 3.8% below the last price is blocked by the dynamic collar'),
        @('PASS 6. cancelAll empties the book', 'All orders are removed'),
        @('t = 0.00 min HALT', 'The blocked trade of test 5 opens a reservation'),
        @('t = 3.01 min REOPEN', 'The reservation lasts 3 minutes and ends with the reopening auction')
    ) @(6.4, 9.6) 'apTestOutput'
}

$content['APPENDIX F: Results Excel File'] = {
    Body 'The results of the report were computed by the Python scripts of the project from the output files of the model (Section 5.3) and saved as Excel files in the folder data/processed of the project repository. {T:apFiles} lists the files used in the report, what each contains and the section in which it is used. The main file of the scenarios is resultados_cenarios.xlsx, which compares every configuration with the same market without collars.'
    Tbl 'Excel files with the results of the project (folder data/processed)' @('File', 'Contents', 'Used in') @(
        @('resultados_cenarios.xlsx', 'Every scenario configuration against the same market without collars: differences of the continuous indicators with 95% confidence intervals and Welch tests (sheet continuos), and number of crashes with Fisher exact tests (sheet crash)', 'Chapter 8'),
        @('kpis_choque_<experiment>.xlsx', 'One file per experiment (Base, Cenario2 to Cenario4, Limiares and the five sensitivity experiments): indicators of every run (sheet runs) and mean and 95% confidence interval per configuration (sheet resumo)', 'Chapters 7 and 8'),
        @('multicriterio.xlsx', 'Multi-criteria ranking of the collar configurations with the rule fixed before the runs (sheet fixada) and without the half-recovery time (sheet variante_sem_recuperacao)', 'Sections 8.4 and 8.5'),
        @('recomendacao.xlsx', 'Fall avoided, time in reservation and volume of each collar set against no collars, by number of trend followers and reservation duration', 'Sections 8.4 and 10.1'),
        @('calibracao_log.xlsx', 'Statistics of every calibration round against the stylised facts of BCP', 'Section 6.3, Appendix D'),
        @('anova.xlsx, triagem.xlsx', 'Fractional factorial design (ANOVA) and screening of the unobservable parameters: runs and main effects on each stylised fact', 'Section 6.3'),
        @('intervalos_factos_<period>.xlsx', 'Block-bootstrap 95% intervals of the stylised facts of BCP in 2023-2024, 2025-2026 and 2020-2021', 'Sections 6.3 and 6.4'),
        @('teste_2025_2026.xlsx, teste2020_2020_2021.xlsx', 'Stylised facts of the model in the out-of-sample tests against BCP', 'Section 6.4'),
        @('verificacao_minuto.xlsx', 'One-minute statistics of BCP and of the model (baseline)', 'Section 6.3'),
        @('residuos_anuais.xlsx', 'Size of the unidentified daily movements of BCP by year, 2010-2026', 'Section 3.3')
    ) @(5.4, 8.2, 2.4) 'apFiles'
}
