# Margarida: design of the scenario experiments (subsections of Chapter 7) and Appendix G (experiment interfaces).
# Values taken from the Parameter Variation experiments of sandbox/margarida (copy of Matilde's model, commit ba0e318).
# Appendix G: put the AnyLogic screenshots in report/figures with names starting with apG_ (see the list below).
$figDirM = Join-Path $PSScriptRoot 'figures'

$content['Baseline Scenario'] = {
    Body 'All scenarios were set up in AnyLogic as Parameter Variation experiments with the top-level agent Main. Every experiment uses the common settings described above (startDay = 369, initialPrice = 0.3494, shockTime = 30 600, stop at minute 61 200, 30 replications per configuration and the random generator new Random(1000 + getCurrentReplication())), and every parameter that is not listed for an experiment keeps its calibrated value (Appendix A). The collars are selected with the parameter collarSet: 0 switches them off, 1 uses a 2% dynamic and a 5% static threshold, 2 the current thresholds of Euronext Lisbon (3% and 8%), 3 uses 5% and 10%, and 4 uses the thresholds given by the parameters customDyn and customStat. {T:expOverview} summarises the design of the experiments, and their interfaces are shown in Appendix G.'
    Tbl 'Design of the scenario experiments (30 replications per configuration)' @('Experiment', 'Scenario label', 'Parameters varied (other parameters at calibrated values)', 'Configurations', 'Runs') @(
        @('Base', 'base', 'shockOn = false; collarSet 0 and 2', '2', '60'),
        @('Cenario2', 'shock', 'collarSet 0 and 2', '2', '60'),
        @('Cenario3', 'herd', 'nChartists = 60; herdThreshold 1 to 4; collarSet 0 and 2', '8', '240'),
        @('Cenario4', 'grid', 'collarSet 0 to 3; haltShort 3 and 10 min; nChartists 10 to 60 (step 10)', '48', '1 440'),
        @('Limiares (calibrated market)', 'limiares', 'collarSet = 4; customDyn 0.02 to 0.05 (step 0.01); customStat 0.06 to 0.12 (step 0.02)', '16', '480'),
        @('Limiares (market with herding)', 'limiares', 'nChartists = 60, herdThreshold = 2; collarSet = 4; customDyn = 0.03; customStat 0.06 to 0.12 (step 0.02)', '4', '120'),
        @('Sensitivity (5 experiments)', 'shock', 'one parameter at -50% and +50%; collarSet 0 and 2', '4 each', '600'),
        @('Total', '', '', '100', '3 000')
    ) @(3.4, 2.0, 6.6, 2.2, 1.6) 'expOverview'
    Body 'The baseline (experiment Base, scenario = "base") runs the same 120 days with shockOn = false, so that no large shock is applied, without collars (collarSet = 0) and with the current collars (collarSet = 2), giving 2 configurations and 60 runs. It describes an ordinary trading period of the model in the same window and has two uses. First, it is the reference for the shock scenarios: its indicators are measured at the same instant as in the shock scenarios (minute 30 600, the start of day 60), as if the shock had happened, so that any difference can be attributed to the shock and to the reaction of the agents. Second, its one-minute prices are the model data of the one-minute comparison with BCP (Section 6.3).'
}

$content['Large Shock with and without Collars'] = {
    Body 'The experiment Cenario2 (scenario = "shock") asks whether the current collars change the outcome of a large shock in the calibrated market. With shockOn = true the fundamental value falls by 10% at minute 30 600, and on the arrival of the shock each trend follower panics with probability shockPanicProb = 0.3. All agent parameters keep their calibrated values, in particular 13 trend followers and a herding threshold of two sell signals. collarSet takes the values 0 (no collars) and 2 (current collars), giving 2 configurations and 60 runs. The comparison with the baseline isolates the effect of the shock, and the comparison between the two values of collarSet, with the same random seeds, isolates the effect of the current collars. This experiment is also the reference for the sensitivity analysis.'
}

$content['Shock with a High Share of Trend Followers'] = {
    Body 'The experiment Cenario3 (scenario = "herd") repeats the large shock in a fragile market, to study the role of trend following and herding in crashes (research question 1) and whether the collars matter more when crashes are likely. The number of trend followers is raised from 13 to 60 (nChartists = 60), and the herding threshold herdThreshold, the number of sell signals from neighbours that makes a trend follower panic, varies from 1 (the most contagious herding) to 4 in steps of 1. Each herding threshold is run without collars and with the current collars (collarSet 0 and 2), giving 2 x 4 = 8 configurations and 240 runs.'
}

$content['Collar Thresholds and Reservation Duration'] = {
    Body 'The experiment Cenario4 (scenario = "grid") crosses the collar rules with the share of trend followers, so that both research questions can be answered across markets of different fragility. It varies the collar set (collarSet 0 to 3: no collars; 2% dynamic and 5% static; 3% and 8%, the current values; 5% and 10%), the duration of the short reservation (haltShort = 3 minutes, the Euronext rule, and 10 minutes) and the number of trend followers (nChartists from 10 to 60 in steps of 10), with the herding threshold at its calibrated value of two signals. The full factorial design has 4 x 2 x 6 = 48 configurations and 1 440 runs, the largest experiment of the project. For each number of trend followers, every collar configuration is compared with the configuration without collars, which shows how the size and the probability of a crash change with the share of trend followers (research question 1) and which thresholds and reservation durations reduce the fall at the lowest cost in liquidity (research question 2).'
}

$content['Optimal Thresholds'] = {
    Body 'The experiment Limiares (scenario = "limiares") searches for the thresholds that minimise the maximum fall for an acceptable loss of liquidity. It uses collarSet = 4, in which the dynamic and static thresholds are given directly by the parameters customDyn and customStat, and it was run in two markets. In the calibrated market (13 trend followers) the dynamic threshold varies from 2% to 5% in steps of 1 point and the static threshold from 6% to 12% in steps of 2 points, giving 4 x 4 = 16 configurations and 480 runs. In the market with 60 trend followers and a herding threshold of two signals, where the current collars had a significant effect in Cenario3, the static threshold varies from 6% to 12% in steps of 2 points with the dynamic threshold fixed at its current value of 3%, giving 4 configurations and 120 runs. In both markets each configuration is compared with the same market without collars and the same random seeds (Cenario2 and Cenario3 with collarSet = 0), and the configurations are ranked with the multi-criteria analysis described above.'
}

$content['Sensitivity Analysis'] = {
    Body 'The sensitivity analysis checks whether the effect of the collars depends on the parameters that could not be observed. The five parameters with the largest effects in the ANOVA and in the screening experiment of the calibration (Section 6.3) were changed one at a time to -50% and +50% of their calibrated values ({T:expSens}), with all other parameters calibrated. Each parameter has its own experiment, a copy of Cenario2 in which the parameter varies over its two values and collarSet takes the values 0 and 2, giving 2 x 2 = 4 configurations and 120 runs per experiment, 600 runs in total. The quantity of interest is the effect of the current collars, that is, the difference between the runs with and without collars: the recommendation is considered robust if this effect does not change sign or size substantially when the parameters change.'
    Tbl 'Parameters of the sensitivity analysis (one experiment per parameter)' @('Parameter', 'Meaning', 'Calibrated value', '-50%', '+50%', 'Experiment') @(
        @('orderLife', 'Mean lifetime of an order (min)', '35', '17.5', '52.5', 'Sens_orderLife'),
        @('noiseRate', 'Orders per minute of each noise trader', '1', '0.5', '1.5', 'sensibilidade_noiseRate'),
        @('nChartists', 'Number of trend followers', '13', '7', '20', 'Sens_nChartists'),
        @('trendThreshold', 'Gap to the moving average that triggers a trend follower', '0.005', '0.0025', '0.0075', 'Sens_trendThreshold'),
        @('nNoise', 'Number of noise traders', '30', '15', '45', 'Sens_nNoise')
    ) @(2.6, 5.2, 2.0, 1.6, 1.6, 3.4) 'expSens'
    Body 'The number of trend followers is an integer, so its values at -50% and +50% were rounded to 7 and 20.'
}

$content['APPENDIX G: Experiment Interfaces (Parameter Variation and Monte Carlo)'] = {
    Body 'The figures below show the Parameter Variation experiments of the scenarios in AnyLogic: the table of parameters (fixed values and ranges), the model time, the replications and the random number generator. The design of each experiment is described in Chapter 7.'
    $shots = @(
        @('apG_base', 'Parameter Variation experiment Base (baseline)'),
        @('apG_cenario2', 'Parameter Variation experiment Cenario2 (large shock with and without collars)'),
        @('apG_cenario3', 'Parameter Variation experiment Cenario3 (shock with 60 trend followers and herding)'),
        @('apG_cenario4', 'Parameter Variation experiment Cenario4 (collar thresholds, reservation duration and trend followers)'),
        @('apG_limiares', 'Parameter Variation experiment Limiares (optimal thresholds)'),
        @('apG_sens_orderLife', 'Parameter Variation experiment Sens_orderLife (sensitivity to the order lifetime)'),
        @('apG_sens_noiseRate', 'Parameter Variation experiment sensibilidade_noiseRate (sensitivity to the order rate of noise traders)'),
        @('apG_sens_nChartists', 'Parameter Variation experiment Sens_nChartists (sensitivity to the number of trend followers)'),
        @('apG_sens_trendThreshold', 'Parameter Variation experiment Sens_trendThreshold (sensitivity to the trend threshold)'),
        @('apG_sens_nNoise', 'Parameter Variation experiment Sens_nNoise (sensitivity to the number of noise traders)')
    )
    # size: each image at most 7 cm high (three per page) and 15 cm wide
    Add-Type -AssemblyName System.Drawing
    $maxH = 7.0; $maxW = 15.0
    foreach ($s in $shots) {
        # one or more images per experiment: apG_base.png, or apG_base_1.png, apG_base_2.png, ...
        $files = @(Get-ChildItem -Path $figDirM -Filter "$($s[0])*.png" -ErrorAction SilentlyContinue |
                   Where-Object { $_.BaseName -eq $s[0] -or $_.BaseName -match "^$($s[0])_\d+$" } | Sort-Object Name)
        $n = $files.Count
        for ($i = 0; $i -lt $n; $i++) {
            $cap = $s[1]
            if ($n -gt 1) { $cap = "$cap, part $($i + 1) of $n" }
            $img = [System.Drawing.Image]::FromFile($files[$i].FullName)
            $w = [Math]::Min($maxW, $maxH * $img.Width / $img.Height)
            $img.Dispose()
            Fig $files[$i].FullName $cap $w
        }
    }
}
