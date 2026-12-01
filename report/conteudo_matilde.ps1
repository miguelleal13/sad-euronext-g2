# Text of Matilde's sections, inserted by gerar_relatorio.ps1 under the matching heading.
# Helpers available: Body, Bullets, Tbl, Fig.
# Screenshots: save them in report/figures with the names below; a figure whose file is
# missing is skipped, so the report can be generated before the screenshots exist.
# Text between [ ] must be completed before the final version.

$figDirM = Join-Path $PSScriptRoot 'figures'
function FigIf([string]$name, [string]$caption, [double]$widthCm, [string]$key) {
    $p = Join-Path $figDirM $name
    if (Test-Path $p) { Fig $p $caption $widthCm $key }
}

$content['Market Maker agent type'] = {
    Body 'The market maker represents the liquidity providers of the real market. It is a single agent (marketMaker) that keeps a buy and a sell order in the book at all times while trading is continuous, so that the investors can almost always trade against a resting order. It does not try to profit or to manage its inventory: its cash and position are updated by onFill like those of the other agents, but they do not influence its decisions, so it never stops quoting because of losses. This simplification is listed in the assumptions register (Appendix E, assumption 16).'
    Body 'Its behaviour is defined by a statechart with two states ({F:mmChart} and {T:mmStates}). In the state Quoting, the function quote() cancels the two orders left from the previous minute and places a new buy order at mid x (1 - mmSpread / 2) and a new sell order at mid x (1 + mmSpread / 2), each of mmQty shares, where mid is the mid-quote of the book. A timeout of one minute repeats this, so the quotes follow the price. When a reservation period starts, the HALT message moves the agent to the state Paused, where it cancels all its orders and stops quoting, as liquidity providers withdraw from the book during an interruption; the REOPEN message sent after the reopening auction brings it back to Quoting.'
    Tbl 'States of the Market Maker agent type' @('State', 'Entry action', 'Transitions') @(
        @('Quoting (initial)', 'quote(): cancel own orders and place one buy and one sell order around the mid-quote', 'To itself after 1 minute (new quotes); to Paused on message HALT'),
        @('Paused', 'Cancel all own orders', 'To Quoting on message REOPEN')
    ) @(3.0, 7.0, 6.0) 'mmStates'
    FigIf 'mm_statechart.png' 'Statechart of the Market Maker agent type' 10.0 'mmChart'
    Tbl 'Parameters of the market maker (Main agent)' @('Name', 'Value', 'Description') @(
        @('mmSpread', '0.004', 'Quoted spread: each order is placed 0.2% away from the mid-quote'),
        @('mmQty', '2000', 'Quantity of each of the two orders (shares)')
    ) @(3.0, 2.0, 11.0)
    Body 'There are no public data on the quotes of the liquidity providers of BCP, so mmSpread and mmQty were set in the calibration. Their effect on the stylised facts was close to zero in the screening of the calibration, and the model was also run with extreme values of mmQty in the extreme condition tests (Section 6.2). Because the quotes are renewed only once a minute, a strong flow of orders on one side can consume the quote of the market maker before it is renewed and leave that side of the book empty for a short time. The model handles this case: the mid-quote then falls back to the last traded price, so the agents always receive a valid reference price.'
}

$content['Initial Setup Page'] = {
    Body 'The Initial Setup Page is the first screen shown when the model is opened ({F:uiSetup}). It lets a user who is not familiar with AnyLogic choose the main inputs of a run without opening the model: the population of investors, the volatility collars and the news shock. It was built in the Simulation experiment, because before a run starts the Main agent does not exist yet: each control is linked to a variable of the experiment, and the parameters section of the experiment passes these variables to the parameters of Main when the run starts. The button Start simulation creates Main with the chosen values, starts the run and switches the window to the dashboard.'
    FigIf 'ui_setup.png' 'Initial Setup Page of the simulator, with the default values' 15.0 'uiSetup'
    Body 'Only the inputs that answer the research questions are shown ({T:uiControls}): the number of trend followers (research question 1), the collar thresholds and the duration of the reservations (research questions 2 and 3), and the size of the shock. The other parameters keep their calibrated values. All the experiments of Chapter 7 can still be run from the Parameter Variation experiments, which do not use this page.'
    Tbl 'Controls of the Initial Setup Page' @('Section', 'Control', 'Parameter of Main', 'Options', 'Default') @(
        @('Investors', 'Slider', 'nFundamentalists', '0 to 100', '40'),
        @('Investors', 'Slider', 'nChartists (trend followers)', '0 to 100', '13'),
        @('Investors', 'Slider', 'nNoise', '0 to 100', '30'),
        @('Volatility collars', 'Radio buttons', 'collarSet', 'No collars; 2% / 5%; 3% / 8% (current); 5% / 10%', '3% / 8%'),
        @('Reservation length', 'Edit box', 'haltShort', '1 to 60 min', '3'),
        @('Reservation length', 'Edit box', 'haltLong', '1 to 60 min', '10'),
        @('Shock', 'Check box', 'shockOn', 'On / off', 'On'),
        @('Shock', 'Slider (enabled only if the shock is on)', 'shockSize', '-30% to 0', '-10%')
    ) @(3.0, 3.6, 3.6, 4.2, 1.6) 'uiControls'
    Body 'The other inputs of a run are fixed in the experiment so that every run from this page starts from the same market as the scenarios of Chapter 7: startDay = 369 (the run starts on 13 June 2024 and the shock of minute 30 600 falls on 5 September 2024), initialPrice = 0.3494 EUR (the close of BCP on the previous day), a run length of 61 200 minutes (120 trading days) and scenario = "ecra", which identifies these runs in the output files.'
}

$content['Dashboard'] = {
    Body 'The dashboard is the presentation of the Main agent and is shown while the model runs ({F:uiDash}). It was designed so that the professors and any user can follow, in one screen, the chain that the project studies: a news shock changes the fundamental value, the trend followers amplify the fall, the price reaches a collar and a reservation stops continuous trading. It follows the indicators defined for the scenarios (Chapter 7), with one exception: traded volume is not shown, because it did not differ significantly between configurations (Chapter 8), and the time in reservation, the main cost of the collars, is shown instead.'
    FigIf 'ui_dashboard.png' 'Dashboard of the simulator during a run in the calibrated market' 15.0 'uiDash'
    Tbl 'Elements of the dashboard' @('Element', 'Source in the model', 'What it shows') @(
        @('Day', 'time() / 510', 'Trading day of the run, so that the user knows when the shock arrives'),
        @('Market', 'stock.halted', 'Continuous or Reservation (in red during a reservation)'),
        @('Interruptions', 'nHalts', 'Number of reservation periods since the start of the run'),
        @('Max. drawdown', 'maxDrawdown', 'Largest fall of the price from its previous peak'),
        @('Time in reservation', 'timeHalted', 'Total time without continuous trading (minutes)'),
        @('Price and fundamental value', 'stock.lastPrice, fundamentalValue, stock.refPrice x (1 +/- staticThreshold)', 'Time plot of the last trading day (510 minutes) with the price, the fundamental value and the limits of the static collar; a gap between price and value is an over- or under-reaction, and a reservation starts when the price reaches a collar limit'),
        @('Investors now', 'statecharts of the agents', 'Number of fundamentalists selling, trend followers selling and trend followers in panic at this minute, with a bar each, and a button to the Investor network tab'),
        @('Bid-ask spread', 'stock.spread()', 'Time plot of the spread over the last trading day (a measure of liquidity)'),
        @('Order book', 'stock.bids.size(), stock.asks.size()', 'Number of buy and sell orders waiting in the book'),
        @('1-minute returns', 'retData (event retEvent)', 'Histogram of the one-minute log returns since the start of the run')
    ) @(3.4, 5.0, 7.6) 'uiElements'
    Body 'The dashboard has two tabs, Dashboard and Investor network, chosen at the top of the window. The Investor network tab shows every investor as one mark in a large box ({F:uiNet}): fundamentalists as circles, trend followers as squares and noise traders as small dots. Each agent is placed at a random point of the box at the start of the run; its position has no meaning, only its colour does ({T:uiColours}). The tab also shows the network of the trend followers. A trend follower sends a sell signal to its neighbours when it sells following the trend or enters panic (function signalNeighbours), and that signal is drawn as a short line that travels from the sender to each neighbour in ten minutes of model time, orange for a trend sale and red for panic. Buying sends no signal in the model, so no line is drawn for it. After the shock the lines show the panic spreading from one trend follower to its neighbours, which is the contagion mechanism studied in this project.'
    FigIf 'ui_network.png' 'Investor network tab right after the shock: the sell signals of the trend followers travel along their network' 15.0 'uiNet'
    Body 'In the statecharts the decision states Buying, Selling, TrendBuy and TrendSell last zero minutes (the agent submits its order and returns at once to waiting), so they would never be visible on the screen. Variables used only by the animation (lastAction, lastActionTime and signalTime) record the last order and the last signal of each agent; an agent keeps the colour of its last order for 30 minutes, and the counters of the Dashboard tab use the same rule. Panic is a lasting state and is shown while it lasts. These variables do not take part in any decision, so they do not change the results.'
    Tbl 'Colours of the investors in the dashboard' @('Agent', 'Colour', 'Meaning') @(
        @('Fundamentalist (circle)', 'Green / red', 'Bought / sold in the last 30 minutes'),
        @('Fundamentalist (circle)', 'Grey', 'Waiting (Watching, OutOfCash or Halted)'),
        @('Trend follower (square)', 'Green / orange', 'Bought / sold following the trend in the last 30 minutes'),
        @('Trend follower (square)', 'Red', 'Panic (after the shock or after sell signals from its neighbours)'),
        @('Trend follower (square)', 'Grey', 'Neutral or Halted'),
        @('Noise trader (dot)', 'Light grey', 'Always active, with no states')
    ) @(4.2, 2.8, 9.0) 'uiColours'
    Body 'Two details make the dashboard robust. When one side of the book is empty for a moment (Section 4.2.7) the spread is not defined; the spread plot then repeats the last known value instead of stopping the run. Returns larger than 1% in absolute value, mostly at the open of a new day, are counted in the outer bars of the histogram instead of widening its axis, so the shape of the distribution of ordinary one-minute returns stays visible. A short video of a run with the shock is referenced in Appendix B.'
}

$content['Extreme Condition Tests'] = {
    Body 'Extreme condition tests check that the model behaves as expected when its inputs take extreme values, a standard part of the verification of simulation models. They complement the order book tests (Section 6.1): those check the matching rules in isolation, while these check the behaviour of the whole market. Each test changes one input and states in advance what should happen; a test passes if the model does what the logic of the market implies. They are also the way the parameters without data, such as those of the market maker (Appendix E), were checked.'
    Body 'Each test was run in the Simulation experiment with a fixed random seed and the other parameters at their calibrated values, so that the run differs from the reference run only in the input under test. The behaviour was observed in the dashboard and in the console. {T:extremeTests} lists the tests, the expected behaviour and the result.'
    Tbl 'Extreme condition tests' @('#', 'Test', 'Change', 'Expected behaviour', 'Result') @(
        @('1', 'Noise traders only', 'nFundamentalists = 0, nChartists = 0', 'Price moves at random around its initial level and does not follow the fundamental value; no trend or crash', 'Passed: price between 0.336 and 0.351 EUR (start 0.349), no reaction to the shock, no reservation'),
        @('2', 'No herding', 'herdThreshold = 1000', 'No panic is caused by sell signals; after the shock the fall is smaller than in the reference run', 'Passed: largest fall on the shock day 11.6% (reference run 13.5%); 3 reservations instead of 4'),
        @('3', 'Extreme herding', 'nChartists = 80, herdThreshold = 1', 'After the shock the fall is much larger and, with collars, several reservations occur', 'Passed: largest fall on the shock day 29.0% (reference run 13.5%); 7 reservations on that day and 1 050 in the whole run'),
        @('4', 'No collars', 'collarSet = 0', 'No reservation in the whole run (Interruptions = 0, time in reservation = 0)', 'Passed: no reservation in the 61 200 minutes; largest fall on the shock day 16.1% (reference run 13.5%)'),
        @('5', 'Null shock', 'shockOn = true, shockSize = 0', 'The fundamental value does not change at minute 30 600; the price path differs from the run without shock only through the panic that the SHOCK message can trigger', 'Passed: same path as the reference run up to minute 30 600; on the shock day the price fell at most 3.7% (reference run 13.5%), with no reservation'),
        @('6', 'Positive shock', 'shockSize = +0.10', 'The price rises towards the new fundamental value; any static reservation is upward', 'Passed: on the shock day the price rose by up to 10.4% and never fell below its level before the shock; the reservation of that day was upward (0.447 to 0.449 EUR)'),
        @('7', 'Very deep market maker', 'mmQty = 1 000 000', 'The spread stays at about mmSpread and the price moves less; fewer reservations', 'Partly: 3 reservations instead of 4, but the median spread (0.085%) and the largest fall on the shock day (14.1%) are close to the reference run (0.084%, 13.5%); see below'),
        @('8', 'Almost no market maker', 'mmQty = 1', 'Wider and more variable spread, one side of the book empty more often, more volatile price', 'Passed, with small effects: one side of the book empty in 43 minutes (reference run 27), median spread 0.088% (0.084%), largest fall on the shock day 15.7% (13.5%) with a 10-minute static reservation'),
        @('9', 'Long reservations', 'haltShort = 60 (with nChartists = 60)', 'Each dynamic reservation lasts 60 minutes instead of 3', 'Passed: all 477 dynamic reservations lasted 60 minutes and the 145 static ones 10 minutes; 30 076 minutes in reservation in total'),
        @('10', 'Conservation of shares', 'Any run', 'The sum of the positions of all agents is the same at the start and at the end of the run (every share bought was sold by another agent)', 'Passed: 53 000 000 000 shares at the start and at the end')
    ) @(0.6, 2.4, 3.0, 4.8, 5.2) 'extremeTests'
    FigIf 'extreme_tests_shock_day.png' 'Price on the shock day in the reference run and in extreme condition tests 2 to 6 (same random seed)' 15.0 'extShock'
    Body 'The reference run, with the default inputs and the same seed, had 4 reservations of 3 minutes and a largest fall of 13.5% on the shock day; tests 2 to 8 are compared with it, and {F:extShock} shows the shock day of tests 2 to 6 against it. Nine of the ten tests passed. Test 5 also confirms that the fixed seed reproduces the reference run exactly: both runs are identical, minute by minute, up to minute 30 600. Test 9 shows the cost of long reservations in a fragile market: with 60 trend followers the market was in reservation for 30 076 of the 61 200 minutes, about half of the run.'
    Body 'The two tests of the market maker (7 and 8) moved the results in the expected direction, but much less than expected, and test 7 passed only in part. The reason is the way the market maker quotes: every minute it places its orders at the current mid price plus or minus half of mmSpread (0.2%), while the other investors place limit orders inside this band, so the usual spread (about 0.08%) is set by them and not by the market maker. Its depth therefore matters only when the book is thin: a very deep market maker removed one reservation, and an almost absent one left one side of the book empty more often and made the fall after the shock larger. Because it recentres its quotes on the current price, it follows a fall instead of stopping it. With the values used, the market maker has a limited effect on the results, which supports keeping its parameters without calibration data (Appendix E).'
}

$content['APPENDIX B: Simulation Dashboard'] = {
    Body 'This appendix shows the interface of the simulator. A video of about four minutes shows a full run from the Initial Setup Page: the market before the shock, the fall of the fundamental value at minute 30 600, the reservations and the reaction of the investors. The run uses the fragile market of the scenario with a high share of trend followers (60 trend followers, Section 7.3) and the current collars of 3% and 8%, followed by the same run without collars and with the same random seed.'
    Body 'Video: https://youtu.be/IMOhrN5Ycbw'
    FigIf 'ui_reservation.png' 'Dashboard during a reservation period: Market shows Reservation and the sell side dominates the order book' 15.0 'apBRes'
}
