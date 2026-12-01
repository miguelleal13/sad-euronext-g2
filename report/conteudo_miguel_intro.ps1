# Miguel: Introduction, Problem Description and Modelling Approach.

$content['Introduction'] = {
    Body 'This chapter presents the context and motivation of the project, defines the objectives of the simulation model and outlines the structure of the report.'
}

$content['Context and Motivation'] = {
    Body 'Euronext Lisbon is the Portuguese stock exchange. Its main index, the PSI, is made up of 16 companies concentrated in a few sectors, namely energy, banking, retail, paper and infrastructure. It is a small market with limited liquidity and strong links between companies of the same sector, which makes it particularly exposed to sudden falls and to contagion.'
    Body 'Several stress episodes have hit this market: the sovereign debt crisis in 2011, the resolution of Banco Espirito Santo (BES) in 2014 and the crash of March 2020 at the start of the COVID-19 pandemic. In all of them, an initial fall amplified itself, often far beyond what the original news justified. Market crashes are not caused by bad news alone: participants react to each other, and the way the market is organised determines how far a fall can go.'
    Body 'To limit these dynamics, Euronext uses volatility interruptions: when the price moves too far in a short time, continuous trading stops for a few minutes and resumes through an auction. These mechanisms can stop a fall from accelerating, but while a stock is interrupted there is no trading and price discovery is delayed. The choice of the thresholds is therefore a trade-off between stability and liquidity, relevant for Euronext and for the Portuguese regulator (CMVM).'
    Body 'This trade-off cannot be studied by experimenting with the real market, and historical data offer only a few crashes and no counterfactual: it is impossible to observe the same fall with and without interruptions. Simulation addresses both limitations. An agent-based model reproduces a crash as the result of the interaction between heterogeneous investors and the order book, and allows the same shock to be replayed under different rules, with the same random numbers, to isolate the effect of the interruptions.'
}

$content["Simulation's Objectives"] = {
    Body 'The objective of this project is to build in AnyLogic an artificial market inspired by Euronext Lisbon, calibrated on the share of Banco Comercial Português (BCP), and to use it to understand how a fall propagates and to evaluate the effect of the volatility interruptions. The goal is not to predict prices nor to give investment advice. More specifically, the model aims to:'
    Bullets @(
        'reproduce the main statistical properties (stylised facts) of the BCP share in 2023-2024, driven by the real information that reached the market, and check them out of sample in other periods;',
        'represent the order book as a queueing system with price-time priority, together with the Euronext collars, reservation periods and reopening auctions;',
        'quantify how the share of trend followers and herding behaviour affect the probability and the size of crashes;',
        'compare collar thresholds and reservation durations in terms of the maximum fall and of the loss of liquidity;',
        'search for the thresholds that minimise the maximum fall for an acceptable loss of liquidity (traded volume, spread and time without continuous trading).'
    )
    Body 'Following the feedback received on the project proposal, the project is limited to a single stock and its order book. Leveraged investors, brokers and contagion between stocks are discussed as possible extensions in Chapter 10.'
}

$content['Report Structure'] = {
    Body 'Chapter 2 describes the problem: the Lisbon market, the mechanisms through which a fall propagates and the Euronext volatility interruptions and states the research questions. Chapter 3 presents the data, the stylised facts the model must reproduce and the key assumptions. Chapter 4 describes the model and its implementation in AnyLogic, agent type by agent type, and Chapter 5 presents the simulation interface.'
    Body 'Chapter 6 covers the verification, calibration and validation of the model. Chapter 7 describes the experiments and scenarios, and Chapter 8 presents their results, which are discussed in Chapter 9. Finally, Chapter 10 summarises the conclusions, the limitations of the model and possible directions for future work.'
}

$content['Problem Description'] = {
    Body 'This chapter describes the market under study, the mechanisms through which a fall propagates, and the volatility interruption rules whose effect the model evaluates. It ends with the problem statement and the research questions.'
}

$content['Euronext Lisbon and the PSI'] = {
    Body 'Euronext Lisbon is part of the Euronext group, which operates the stock exchanges of several European countries under common trading rules. Its main index, the PSI, includes 16 companies and is dominated by a few large stocks and sectors, so a fall in one of them weighs heavily on the whole market.'
    Body 'The model focuses on a single stock, BCP, one of the most traded and most volatile constituents of the PSI. Its high trading activity provides enough data to calibrate the model, its volatility produces real interruption episodes, and being a bank, it links the study to the BES resolution of 2014, which inspires the shock scenario.'
}

$content['How a Market Fall Propagates'] = {
    Body 'Trading takes place in a limit order book, where investors post buy and sell orders at the prices they are willing to accept. The order book is a queueing system: each price level is a queue of orders served first come, first served, aggressive orders consume these queues and cancelled orders leave them. When liquidity disappears, the queues near the best price empty and the next trade happens at a much worse price, so the price jumps.'
    Body 'A fall propagates through the reactions of the market participants to each other:'
    Bullets @(
        'trend followers sell because the price is falling, and herding spreads the selling from one investor to the next;',
        'investors in panic sell large quantities below the market price, consuming the buy side of the order book;',
        'in real markets, market makers, who normally provide liquidity, may withdraw their quotes when uncertainty rises, removing liquidity exactly when it is most needed (the market maker of the model keeps quoting; a withdrawal rule is discussed as future work in Chapter 10).'
    )
    Body 'In this way, a moderate piece of bad news can turn into a crash that goes far beyond its original cause.'
}

$content['Volatility Interruptions at Euronext'] = {
    Body 'For the constituents of its main indices, including the PSI, Euronext applies volatility interruptions (collars). A price move beyond 3% from the last traded price (dynamic collar) or beyond 8% from the reference price, which is the opening or the last auction price (static collar), puts the stock in a reservation period of 3 minutes, extended to 10 minutes if the static collar is triggered again in the same direction. Trading then resumes through a reopening auction, in which the accumulated orders are executed at a single price.'
    Body 'These mechanisms give investors time to react and stop a fall from accelerating, but while a stock is halted there is no continuous trading, liquidity is lost and price discovery is delayed. The European Securities and Markets Authority analysed the effects of circuit breakers in European trading venues (ESMA, 2020); its findings are used in Chapter 6 to validate the behaviour of the model.'
}

$content['Problem Statement and Research Questions'] = {
    Body 'The problem addressed is how to set the volatility interruptions of Euronext Lisbon so that they limit crashes without excessively harming liquidity. Because this question cannot be answered by experimenting with the real market, it is studied with an agent-based simulation of the BCP order book. Every question is answered by comparison with a calm baseline that reproduces the statistics of the real stock, rather than by forecasting. The research questions are:'
    Bullets @(
        'RQ1: How do the share of trend followers and herding affect the probability and the size of crashes?',
        'RQ2: Which collar thresholds and reservation durations reduce the maximum fall the most without excessively harming liquidity?',
        'RQ3: Which thresholds minimise the maximum fall for an acceptable loss of traded volume?'
    )
    Body 'The interruptions are evaluated with three groups of indicators, measured in windows of 2, 5 and 10 minutes around each interruption and over the whole session: volatility (standard deviation of returns before and after the interruption, maximum drawdown and kurtosis of returns), liquidity (bid-ask spread, traded volume and time without continuous trading) and price recovery (time to recover half of the fall, gap between the reopening auction price and the pre-halt price, and number of repeated interruptions).'
}

$content['Modelling Approach'] = {
    Body 'The model is an agent-based simulation built in AnyLogic, with a discrete-event core: the order book is a queueing system in which orders arrive, wait, are executed or abandon the queue. Following the feedback on the proposal, the order book was implemented in Java inside the Stock agent type, instead of with Process Modelling Library blocks; orders are plain Java objects rather than agents, which also keeps the model within the limits of AnyLogic PLE. The time unit is the minute and one trading day lasts 510 minutes.'
    Body 'The model contains the following agent types:'
    Bullets @(
        'Stock: the BCP share, its order book, the volatility interruptions and the reopening auction;',
        'Fundamentalist: informed investors who buy below and sell above their estimate of the value of the share;',
        'Trend Follower: investors who follow the price trend and spread panic to their neighbours in a network (herding);',
        'Noise Trader: uninformed investors who provide the baseline volume and liquidity;',
        'Market Maker: a liquidity provider that quotes buy and sell prices around the mid price;',
        'News: the source of small news events and of the large stylised shock of the scenarios.'
    )
    Body 'All investors trade only by submitting orders to the Stock agent. The Stock agent informs every agent of the start and end of a reservation period with the messages HALT and REOPEN, the News agent announces shocks with the message SHOCK, and trend followers warn their neighbours with SELL_SIGNAL. Each simulation run records the price, the best prices and the volume every minute, and every interruption, in CSV files; Python scripts then compute the stylised facts and the indicators used in Chapters 6 to 8.'
}

$content['References'] = {
    $refs = @(
        'Barber, B. M., & Odean, T. (2008). All that glitters: The effect of attention and news on the buying behavior of individual and institutional investors. Review of Financial Studies, 21(2), 785-818.',
        'Chiarella, C., & Iori, G. (2002). A simulation analysis of the microstructure of double auction markets. Quantitative Finance, 2(5), 346-353.',
        'Clark, P. K. (1973). A subordinated stochastic process model with finite variance for speculative prices. Econometrica, 41(1), 135-155.',
        'Cutler, D. M., Poterba, J. M., & Summers, L. H. (1989). What moves stock prices? Journal of Portfolio Management, 15(3), 4-12.',
        'ESMA (2020). Market impacts of circuit breakers: Evidence from EU trading venues. ESMA Economic Report.',
        'Euronext (2021). Trading Manual for the Euronext cash markets, version of 5 July 2021.',
        'Euronext. Trading safeguards. Euronext Rule Book and trading procedures.',
        'French, K. R., & Roll, R. (1986). Stock return variances: The arrival of information and the reaction of traders. Journal of Financial Economics, 17(1), 5-26.',
        'Künsch, H. R. (1989). The jackknife and the bootstrap for general stationary observations. The Annals of Statistics, 17(3), 1217-1241.',
        'Lux, T., & Marchesi, M. (1999). Scaling and criticality in a stochastic multi-agent model of a financial market. Nature, 397, 498-500.',
        'MacKinlay, A. C. (1997). Event studies in economics and finance. Journal of Economic Literature, 35(1), 13-39.',
        'Plackett, R. L., & Burman, J. P. (1946). The design of optimum multifactorial experiments. Biometrika, 33(4), 305-325.',
        'Roll, R. (1988). R². The Journal of Finance, 43(3), 541-566.',
        'Welch, B. L. (1947). The generalization of Student''s problem when several different population variances are involved. Biometrika, 34(1-2), 28-35.'
    )
    foreach ($r in $refs) { Body $r }
}


$content['Limitations and Future Work'] = {
    Body 'The results must be read in the light of the assumptions that could not be relaxed within the scope of this project. Two of them are critical for the research question. First, fundamentalists and trend followers have no budget constraint: they never run out of cash or shares and are never forced to sell, so the model cannot reproduce the margin calls and forced liquidations that deepen real crashes. Second, the market maker has no inventory limit and never withdraws its quotes, whereas real liquidity providers widen their spreads or leave the book during periods of stress. Both assumptions make the simulated market more resilient than the real one during a crash; the depth of the falls and the loss of liquidity in the shock scenarios are therefore conservative estimates, and part of the effect of the collars on a market without this resilience may not be captured. The permanent liquidity of the market maker and of the noise traders is also the reason why the dynamic collar was never binding: after the shock the price falls through many small trades instead of jumping, whereas in a real market in which liquidity disappears a single trade can move the price by several percent, and the dynamic collar may then play a larger role than in the model.'
    Body 'Third, about 42% of the daily variance of BCP comes from movements that cannot be associated with any identified source of information. The model reproduces their size and statistical properties by drawing them from the real residuals of 2023-2024, but it does not explain why they occur. Their size is typical of the present BCP (Section 3.3); during the crisis of the bank in 2011-2017 they were about twice as large, so in a banking crisis like that one the information hitting the stock, and therefore the falls and the use of the collars, would be larger than in the shock scenarios, which are conservative in this respect.'
    Body 'Fourth, the model is calibrated on daily data, while the collars act within minutes. At the one-minute scale the model is about four times noisier than BCP and its one-minute returns revert, because the noise traders place their orders around the mid-quote with a dispersion of 0.2% and the market maker quotes 0.2% on each side, whereas the real book is much deeper (Section 6.3). This noise is an order of magnitude below the collar thresholds and does not trigger reservations by itself, so it has little effect on the comparison between collar configurations, but the absolute values of the liquidity indicators should be read as differences between scenarios. Finally, the sensitivity analysis was run in the calibrated market only, and not in the fragile markets with many trend followers in which the collars have an effect.'
    Body 'Other simplifications are less critical but limit the scope of the conclusions: a single stock is modelled, without contagion to other stocks or to the index; the trading day is a continuous session without opening and closing auctions; the shocks are stylised news events and not reproductions of historical crashes; and the behavioural parameters of the agents are not observable, so they were taken from the literature, calibrated against daily stylised facts and tested in the sensitivity analysis.'
    Body 'These limitations suggest several directions for future work. Budget constraints with leverage and margin calls, and a market maker that withdraws when its inventory or losses exceed a limit, would make the market fragile in the way real markets are during crashes, which is precisely when the collars are expected to matter. Agents that switch between fundamentalist and trend-following strategies according to their recent performance, as in Lux and Marchesi (1999), could generate part of the unidentified movements endogenously instead of drawing them from the data. Extending the model to several PSI stocks would allow the study of contagion and of the interaction between the collars of different stocks, and adding the opening and closing auctions would complete the Euronext trading day. Finally, a longer sample of intraday data would allow the depth of the order book and the noise traders to be calibrated at the time scale at which the collars operate.'
}

$content['Data and Stylised Facts'] = {
    Body 'This chapter presents the data used to build and calibrate the model: the sources of the BCP data, the seven stylised facts that the model must reproduce, the real information shocks that drive it and the key assumptions behind it.'
}

$content['System Modelling'] = {
    Body 'This chapter describes the modelling approach and the implementation of the model in AnyLogic: the Main agent, the order book and the volatility interruptions, and each type of investor, with its parameters, variables, functions and statechart.'
}

$content['Simulation Interface and User Controls'] = {
    Body 'This chapter presents how a user works with the simulator: the initial setup page in which a scenario is chosen, the dashboard that shows the market during a run, and the output files used to analyse the results.'
}

$content['Verification, Calibration and Validation'] = {
    Body 'This chapter shows how the model was checked. The order book tests and the extreme condition tests verify that it works as intended, the calibration fits it to the stylised facts of BCP, and the validation tests it on periods that were not used to build it.'
}

$content['Results'] = {
    Body 'This chapter presents the results of the experiments described in Chapter 7, in the same order. For each configuration of the collars it reports the maximum fall, the probability of a crash and the cost in liquidity, compared with the same market without collars.'
}

$content['Conclusions'] = {
    Body 'This chapter answers the research questions, gives the recommendation on the collars that follows from the model, and discusses the limitations of the model and possible directions for future work.'
}

$content['Implementation'] = {
    Body 'This section describes the implementation of each agent type of the model, from the Main agent and the order book to the investors and the news.'
}
