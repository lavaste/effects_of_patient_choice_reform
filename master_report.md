# Improving Performance Through Allocation and Competition
Konsta Lavaste, Mika Kortelainen, Liisa T. Laine, Tanja Saxell, Luigi
Siciliani

Version: 2026-05-12

Rendered by: Konsta Lavaste

## Preliminaries

``` r
# Fresh start
  rm(list=ls())
  gc()

# Load 'here' package for relative file paths
  library(here)

# Run setup script
  source(here("scripts", "00_setup.R"), echo = FALSE)
```

## Maps

This section will create maps using R. There will be three maps:

1.  Main map showing reform and control areas as well as all hospitals
2.  Map showing locations of different types of hospital (teaching,
    central, and regional)
3.  Map showing which part of the reform area was excluded from the
    baseline analysis due to a hospital closure

``` r
# Which year's hospital districts we want to use
  hospitaldistricts_year <- 2007

# Run the script
  source(here("scripts", "01_maps.R"), echo = FALSE)
```

    Warning: Coercing CRS to epsg:3067 (ETRS89 / TM35FIN)

    Warning: attribute variables are assumed to be spatially constant throughout
    all geometries

    Passing 49 addresses to the Nominatim single address geocoder

    Query completed in: 49.1 seconds

<img src="master_report_files/figure-commonmark/maps-1.png"
data-fig-align="center" />

<img src="master_report_files/figure-commonmark/maps-2.png"
data-fig-align="center" />

<img src="master_report_files/figure-commonmark/maps-3.png"
data-fig-align="center" />

## Effects on hospital expenditures

This part will be performed in Stata, except for importing the price
index, which we will do in R.

First set Stata settings. Create the Stata ptofile file to our here()
directory which will make it Stata’s working directory too:

``` r
# Write an empty profile file for Stata
  writeLines("* Project profile", here("profile.do"))
```

Also, import the price index data using R.

``` r
# Set the base year for price index
  base_year <- 2000

# Run setup script
  source(here("scripts", "02_price_index.R"), echo = FALSE)
```

Now, set up everything we need:

``` stata

// Fresh start
  clear all
  macro drop _all

// Stata version
  version 17

// Install required packages if uninstalled
  foreach pkg in estout require ftools reghdfe {
    capture which `pkg'
    if _rc != 0 {
        ssc install `pkg', replace
    }
  }
  foreach pkg in ftools {
    `pkg', compile
  }

// Retrieve date for folder naming
  global tag = string(date("`c(current_date)'", "DMY"), "%tdCCYY-NN-DD")
```

Next let’s prepare the data:

``` stata

// Set the time span
  global analysis_begin = 2004
  global analysis_end = 2010

// Run the script
  do scripts/02_expenditure_data.do
```

Produce descriptive statistics:

``` stata

// Run the script
  do scripts/02_expenditure_descriptive.do
```

Estimate the results:

``` stata

// Run the script
  do scripts/02_expenditure_estimation.do
```

    Running /home/klod/projektit/Muut/effects_of_patient_choice_reform/profile.do .

    > ..












      5. 
      6.       quietly{
      7.         * Add outcome mean
     16. 
     17.       quietly{
     18.         * Add outcome mean
     


    Difference-in-differences (post-reform x reform area) results for:
    Surgical expenditures per spell

    (MWFE estimator converged in 5 iterations)
    note: 1bn.post_2007 is probably collinear with the fixed effects (all partialle
    > d-out values are close to zero; tol = 1.0e-09)
    note: 1bn.reform is probably collinear with the fixed effects (all partialled-o
    > ut values are close to zero; tol = 1.0e-09)

    HDFE Linear regression                            Number of obs   =        300
    Absorbing 2 HDFE groups                           F(   2,     19) =       8.09
    Statistics robust to heteroskedasticity           Prob > F        =     0.0029
                                                      R-squared       =     0.8831
                                                      Adj R-squared   =     0.8573
                                                      Within R-sq.    =     0.4271
    Number of clusters (hd_num)  =         20         Root MSE        =   118.2889

                                    (Std. err. adjusted for 20 clusters in hd_num)
    ------------------------------------------------------------------------------
                 |               Robust
    oc_costs_p~n | Coefficient  std. err.      t    P>|t|     [95% conf. interval]
    -------------+----------------------------------------------------------------
     1.post_2007 |          0  (omitted)
        1.reform |          0  (omitted)
                 |
       post_2007#|
          reform |
            1 1  |    23.1969    22.2622     1.04   0.310    -23.39842    69.79221
                 |
         casemix |   565.5138   141.6128     3.99   0.001     269.1147    861.9129
           _cons |  -194.9324   201.8775    -0.97   0.346    -617.4668     227.602
    ------------------------------------------------------------------------------

    Absorbed degrees of freedom:
    -----------------------------------------------------+
     Absorbed FE | Categories  - Redundant  = Num. Coefs |
    -------------+---------------------------------------|
           paltu |        47          47           0    *|
            year |         7           1           6     |
    -----------------------------------------------------+
    * = FE nested within cluster; treated as redundant for DoF computation
     


    Triple-DiD (post-reform x reform area x university hospital) results for:
    Surgical expenditures per spell

    (MWFE estimator converged in 5 iterations)
    note: 1bn.post_2007 is probably collinear with the fixed effects (all partialle
    > d-out values are close to zero; tol = 1.0e-09)
    note: 1bn.reform is probably collinear with the fixed effects (all partialled-o
    > ut values are close to zero; tol = 1.0e-09)
    note: 1bn.univ is probably collinear with the fixed effects (all partialled-out
    >  values are close to zero; tol = 1.0e-09)
    note: 1bn.reform#1bn.univ is probably collinear with the fixed effects (all par
    > tialled-out values are close to zero; tol = 1.0e-09)

    HDFE Linear regression                            Number of obs   =        300
    Absorbing 2 HDFE groups                           F(   4,     19) =      90.08
    Statistics robust to heteroskedasticity           Prob > F        =     0.0000
                                                      R-squared       =     0.8848
                                                      Adj R-squared   =     0.8582
                                                      Within R-sq.    =     0.4356
    Number of clusters (hd_num)  =         20         Root MSE        =   117.8929

                                    (Std. err. adjusted for 20 clusters in hd_num)
    ------------------------------------------------------------------------------
                 |               Robust
    oc_costs_p~n | Coefficient  std. err.      t    P>|t|     [95% conf. interval]
    -------------+----------------------------------------------------------------
     1.post_2007 |          0  (omitted)
        1.reform |          0  (omitted)
                 |
       post_2007#|
          reform |
            1 1  |    7.63959   16.59327     0.46   0.650    -27.09052     42.3697
                 |
          1.univ |          0  (omitted)
                 |
       post_2007#|
            univ |
            1 1  |   20.19119   28.20357     0.72   0.483    -38.83956    79.22194
                 |
     reform#univ |
            1 1  |          0  (omitted)
                 |
       post_2007#|
     reform#univ |
          1 1 1  |   164.3631   73.37804     2.24   0.037     10.78112    317.9451
                 |
         casemix |   587.4652    142.437     4.12   0.001     289.3411    885.5892
           _cons |  -227.2877   204.1027    -1.11   0.279    -654.4797    199.9042
    ------------------------------------------------------------------------------

    Absorbed degrees of freedom:
    -----------------------------------------------------+
     Absorbed FE | Categories  - Redundant  = Num. Coefs |
    -------------+---------------------------------------|
           paltu |        47          47           0    *|
            year |         7           1           6     |
    -----------------------------------------------------+
    * = FE nested within cluster; treated as redundant for DoF computation
     


    Difference-in-differences (post-reform x reform area) results for:
    Surgical expenditures per DRG-weighted spell

    (MWFE estimator converged in 5 iterations)
    note: 1bn.post_2007 is probably collinear with the fixed effects (all partialle
    > d-out values are close to zero; tol = 1.0e-09)
    note: 1bn.reform is probably collinear with the fixed effects (all partialled-o
    > ut values are close to zero; tol = 1.0e-09)

    HDFE Linear regression                            Number of obs   =        300
    Absorbing 2 HDFE groups                           F(   2,     19) =       1.69
    Statistics robust to heteroskedasticity           Prob > F        =     0.2112
                                                      R-squared       =     0.5660
                                                      Adj R-squared   =     0.4704
                                                      Within R-sq.    =     0.0422
    Number of clusters (hd_num)  =         20         Root MSE        =    76.7193

                                    (Std. err. adjusted for 20 clusters in hd_num)
    ------------------------------------------------------------------------------
                 |               Robust
    oc_costs_p~y | Coefficient  std. err.      t    P>|t|     [95% conf. interval]
    -------------+----------------------------------------------------------------
     1.post_2007 |          0  (omitted)
        1.reform |          0  (omitted)
                 |
       post_2007#|
          reform |
            1 1  |   3.542554   9.473522     0.37   0.713    -16.28576    23.37086
                 |
         casemix |  -88.38426   56.34346    -1.57   0.133    -206.3125    29.54396
           _cons |   548.0277   80.30304     6.82   0.000     379.9515    716.1039
    ------------------------------------------------------------------------------

    Absorbed degrees of freedom:
    -----------------------------------------------------+
     Absorbed FE | Categories  - Redundant  = Num. Coefs |
    -------------+---------------------------------------|
           paltu |        47          47           0    *|
            year |         7           1           6     |
    -----------------------------------------------------+
    * = FE nested within cluster; treated as redundant for DoF computation
     


    Triple-DiD (post-reform x reform area x university hospital) results for:
    Surgical expenditures per DRG-weighted spell

    (MWFE estimator converged in 5 iterations)
    note: 1bn.post_2007 is probably collinear with the fixed effects (all partialle
    > d-out values are close to zero; tol = 1.0e-09)
    note: 1bn.reform is probably collinear with the fixed effects (all partialled-o
    > ut values are close to zero; tol = 1.0e-09)
    note: 1bn.univ is probably collinear with the fixed effects (all partialled-out
    >  values are close to zero; tol = 1.0e-09)
    note: 1bn.reform#1bn.univ is probably collinear with the fixed effects (all par
    > tialled-out values are close to zero; tol = 1.0e-09)

    HDFE Linear regression                            Number of obs   =        300
    Absorbing 2 HDFE groups                           F(   4,     19) =      22.40
    Statistics robust to heteroskedasticity           Prob > F        =     0.0000
                                                      R-squared       =     0.5663
                                                      Adj R-squared   =     0.4664
                                                      Within R-sq.    =     0.0428
    Number of clusters (hd_num)  =         20         Root MSE        =    77.0098

                                    (Std. err. adjusted for 20 clusters in hd_num)
    ------------------------------------------------------------------------------
                 |               Robust
    oc_costs_p~y | Coefficient  std. err.      t    P>|t|     [95% conf. interval]
    -------------+----------------------------------------------------------------
     1.post_2007 |          0  (omitted)
        1.reform |          0  (omitted)
                 |
       post_2007#|
          reform |
            1 1  |   2.632984   10.17062     0.26   0.799    -18.65438    23.92034
                 |
          1.univ |          0  (omitted)
                 |
       post_2007#|
            univ |
            1 1  |  -12.01847   11.91519    -1.01   0.326    -36.95725    12.92031
                 |
     reform#univ |
            1 1  |          0  (omitted)
                 |
       post_2007#|
     reform#univ |
          1 1 1  |   4.372274   29.76784     0.15   0.885    -57.93253    66.67708
                 |
         casemix |   -90.2521   60.99291    -1.48   0.155    -217.9117    37.40753
           _cons |   551.5503   87.36192     6.31   0.000     368.6997    734.4009
    ------------------------------------------------------------------------------

    Absorbed degrees of freedom:
    -----------------------------------------------------+
     Absorbed FE | Categories  - Redundant  = Num. Coefs |
    -------------+---------------------------------------|
           paltu |        47          47           0    *|
            year |         7           1           6     |
    -----------------------------------------------------+
    * = FE nested within cluster; treated as redundant for DoF computation
     


    Difference-in-differences (post-reform x reform area) results for:
    Total surgical expenditures

    (MWFE estimator converged in 5 iterations)
    note: 1bn.post_2007 is probably collinear with the fixed effects (all partialle
    > d-out values are close to zero; tol = 1.0e-09)
    note: 1bn.reform is probably collinear with the fixed effects (all partialled-o
    > ut values are close to zero; tol = 1.0e-09)

    HDFE Linear regression                            Number of obs   =        300
    Absorbing 2 HDFE groups                           F(   2,     19) =       0.89
    Statistics robust to heteroskedasticity           Prob > F        =     0.4260
                                                      R-squared       =     0.9964
                                                      Adj R-squared   =     0.9956
                                                      Within R-sq.    =     0.0291
    Number of clusters (hd_num)  =         20         Root MSE        =     2.4872

                                    (Std. err. adjusted for 20 clusters in hd_num)
    ------------------------------------------------------------------------------
                 |               Robust
    oc_costs_d~d | Coefficient  std. err.      t    P>|t|     [95% conf. interval]
    -------------+----------------------------------------------------------------
     1.post_2007 |          0  (omitted)
        1.reform |          0  (omitted)
                 |
       post_2007#|
          reform |
            1 1  |  -.1085011   1.040383    -0.10   0.918    -2.286048    2.069046
                 |
         casemix |  -2.386263    1.96756    -1.21   0.240    -6.504413    1.731887
           _cons |   27.08324   2.738211     9.89   0.000      21.3521    32.81438
    ------------------------------------------------------------------------------

    Absorbed degrees of freedom:
    -----------------------------------------------------+
     Absorbed FE | Categories  - Redundant  = Num. Coefs |
    -------------+---------------------------------------|
           paltu |        47          47           0    *|
            year |         7           1           6     |
    -----------------------------------------------------+
    * = FE nested within cluster; treated as redundant for DoF computation
     


    Triple-DiD (post-reform x reform area x university hospital) results for:
    Total surgical expenditures

    (MWFE estimator converged in 5 iterations)
    note: 1bn.post_2007 is probably collinear with the fixed effects (all partialle
    > d-out values are close to zero; tol = 1.0e-09)
    note: 1bn.reform is probably collinear with the fixed effects (all partialled-o
    > ut values are close to zero; tol = 1.0e-09)
    note: 1bn.univ is probably collinear with the fixed effects (all partialled-out
    >  values are close to zero; tol = 1.0e-09)
    note: 1bn.reform#1bn.univ is probably collinear with the fixed effects (all par
    > tialled-out values are close to zero; tol = 1.0e-09)

    HDFE Linear regression                            Number of obs   =        300
    Absorbing 2 HDFE groups                           F(   4,     19) =    1116.53
    Statistics robust to heteroskedasticity           Prob > F        =     0.0000
                                                      R-squared       =     0.9977
                                                      Adj R-squared   =     0.9972
                                                      Within R-sq.    =     0.3775
    Number of clusters (hd_num)  =         20         Root MSE        =     1.9998

                                    (Std. err. adjusted for 20 clusters in hd_num)
    ------------------------------------------------------------------------------
                 |               Robust
    oc_costs_d~d | Coefficient  std. err.      t    P>|t|     [95% conf. interval]
    -------------+----------------------------------------------------------------
     1.post_2007 |          0  (omitted)
        1.reform |          0  (omitted)
                 |
       post_2007#|
          reform |
            1 1  |  -.9949205   .6097105    -1.63   0.119    -2.271059    .2812182
                 |
          1.univ |          0  (omitted)
                 |
       post_2007#|
            univ |
            1 1  |   5.378956   3.323382     1.62   0.122    -1.576963    12.33487
                 |
     reform#univ |
            1 1  |          0  (omitted)
                 |
       post_2007#|
     reform#univ |
          1 1 1  |    11.0429   3.401587     3.25   0.004     3.923298    18.16251
                 |
         casemix |  -.1259735   .4830727    -0.26   0.797    -1.137056    .8851093
           _cons |   23.50516   .7184672    32.72   0.000     22.00139    25.00893
    ------------------------------------------------------------------------------

    Absorbed degrees of freedom:
    -----------------------------------------------------+
     Absorbed FE | Categories  - Redundant  = Num. Coefs |
    -------------+---------------------------------------|
           paltu |        47          47           0    *|
            year |         7           1           6     |
    -----------------------------------------------------+
    * = FE nested within cluster; treated as redundant for DoF computation
     


    Difference-in-differences (post-reform x reform area) results for:
    Surgical expenditures per spell

    (MWFE estimator converged in 5 iterations)
    note: 1bn.post_2008 is probably collinear with the fixed effects (all partialle
    > d-out values are close to zero; tol = 1.0e-09)
    note: 1bn.reform is probably collinear with the fixed effects (all partialled-o
    > ut values are close to zero; tol = 1.0e-09)

    HDFE Linear regression                            Number of obs   =        300
    Absorbing 2 HDFE groups                           F(   2,     19) =       8.13
    Statistics robust to heteroskedasticity           Prob > F        =     0.0028
                                                      R-squared       =     0.8828
                                                      Adj R-squared   =     0.8570
                                                      Within R-sq.    =     0.4260
    Number of clusters (hd_num)  =         20         Root MSE        =   118.4012

                                    (Std. err. adjusted for 20 clusters in hd_num)
    ------------------------------------------------------------------------------
                 |               Robust
    oc_costs_p~n | Coefficient  std. err.      t    P>|t|     [95% conf. interval]
    -------------+----------------------------------------------------------------
     1.post_2008 |          0  (omitted)
        1.reform |          0  (omitted)
                 |
       post_2008#|
          reform |
            1 1  |  -1.193588   17.71825    -0.07   0.947    -38.27831    35.89114
                 |
         casemix |   563.0277   141.5324     3.98   0.001      266.797    859.2585
           _cons |  -187.8767   200.1728    -0.94   0.360    -606.8433    231.0898
    ------------------------------------------------------------------------------

    Absorbed degrees of freedom:
    -----------------------------------------------------+
     Absorbed FE | Categories  - Redundant  = Num. Coefs |
    -------------+---------------------------------------|
           paltu |        47          47           0    *|
            year |         7           1           6     |
    -----------------------------------------------------+
    * = FE nested within cluster; treated as redundant for DoF computation
     


    Triple-DiD (post-reform x reform area x university hospital) results for:
    Surgical expenditures per spell

    (MWFE estimator converged in 5 iterations)
    note: 1bn.post_2008 is probably collinear with the fixed effects (all partialle
    > d-out values are close to zero; tol = 1.0e-09)
    note: 1bn.reform is probably collinear with the fixed effects (all partialled-o
    > ut values are close to zero; tol = 1.0e-09)
    note: 1bn.univ is probably collinear with the fixed effects (all partialled-out
    >  values are close to zero; tol = 1.0e-09)
    note: 1bn.reform#1bn.univ is probably collinear with the fixed effects (all par
    > tialled-out values are close to zero; tol = 1.0e-09)

    HDFE Linear regression                            Number of obs   =        300
    Absorbing 2 HDFE groups                           F(   4,     19) =     170.62
    Statistics robust to heteroskedasticity           Prob > F        =     0.0000
                                                      R-squared       =     0.8831
                                                      Adj R-squared   =     0.8561
                                                      Within R-sq.    =     0.4271
    Number of clusters (hd_num)  =         20         Root MSE        =   118.7695

                                    (Std. err. adjusted for 20 clusters in hd_num)
    ------------------------------------------------------------------------------
                 |               Robust
    oc_costs_p~n | Coefficient  std. err.      t    P>|t|     [95% conf. interval]
    -------------+----------------------------------------------------------------
     1.post_2008 |          0  (omitted)
        1.reform |          0  (omitted)
                 |
       post_2008#|
          reform |
            1 1  |  -8.693057   19.48484    -0.45   0.661    -49.47529    32.08918
                 |
          1.univ |          0  (omitted)
                 |
       post_2008#|
            univ |
            1 1  |   -12.0034      17.06    -0.70   0.490    -47.71039    23.70358
                 |
     reform#univ |
            1 1  |          0  (omitted)
                 |
       post_2008#|
     reform#univ |
          1 1 1  |   74.85154   64.44289     1.16   0.260    -60.02898    209.7321
                 |
         casemix |   567.3825    145.507     3.90   0.001      262.833    871.9321
           _cons |  -193.3698   206.0634    -0.94   0.360    -624.6654    237.9259
    ------------------------------------------------------------------------------

    Absorbed degrees of freedom:
    -----------------------------------------------------+
     Absorbed FE | Categories  - Redundant  = Num. Coefs |
    -------------+---------------------------------------|
           paltu |        47          47           0    *|
            year |         7           1           6     |
    -----------------------------------------------------+
    * = FE nested within cluster; treated as redundant for DoF computation
     


    Difference-in-differences (post-reform x reform area) results for:
    Surgical expenditures per DRG-weighted spell

    (MWFE estimator converged in 5 iterations)
    note: 1bn.post_2008 is probably collinear with the fixed effects (all partialle
    > d-out values are close to zero; tol = 1.0e-09)
    note: 1bn.reform is probably collinear with the fixed effects (all partialled-o
    > ut values are close to zero; tol = 1.0e-09)

    HDFE Linear regression                            Number of obs   =        300
    Absorbing 2 HDFE groups                           F(   2,     19) =       1.30
    Statistics robust to heteroskedasticity           Prob > F        =     0.2964
                                                      R-squared       =     0.5660
                                                      Adj R-squared   =     0.4704
                                                      Within R-sq.    =     0.0422
    Number of clusters (hd_num)  =         20         Root MSE        =    76.7172

                                    (Std. err. adjusted for 20 clusters in hd_num)
    ------------------------------------------------------------------------------
                 |               Robust
    oc_costs_p~y | Coefficient  std. err.      t    P>|t|     [95% conf. interval]
    -------------+----------------------------------------------------------------
     1.post_2008 |          0  (omitted)
        1.reform |          0  (omitted)
                 |
       post_2008#|
          reform |
            1 1  |   4.210889   12.89833     0.33   0.748    -22.78563    31.20741
                 |
         casemix |  -88.37334   56.01743    -1.58   0.131    -205.6192    28.87249
           _cons |   548.0686   79.37373     6.90   0.000     381.9375    714.1998
    ------------------------------------------------------------------------------

    Absorbed degrees of freedom:
    -----------------------------------------------------+
     Absorbed FE | Categories  - Redundant  = Num. Coefs |
    -------------+---------------------------------------|
           paltu |        47          47           0    *|
            year |         7           1           6     |
    -----------------------------------------------------+
    * = FE nested within cluster; treated as redundant for DoF computation
     


    Triple-DiD (post-reform x reform area x university hospital) results for:
    Surgical expenditures per DRG-weighted spell

    (MWFE estimator converged in 5 iterations)
    note: 1bn.post_2008 is probably collinear with the fixed effects (all partialle
    > d-out values are close to zero; tol = 1.0e-09)
    note: 1bn.reform is probably collinear with the fixed effects (all partialled-o
    > ut values are close to zero; tol = 1.0e-09)
    note: 1bn.univ is probably collinear with the fixed effects (all partialled-out
    >  values are close to zero; tol = 1.0e-09)
    note: 1bn.reform#1bn.univ is probably collinear with the fixed effects (all par
    > tialled-out values are close to zero; tol = 1.0e-09)

    HDFE Linear regression                            Number of obs   =        300
    Absorbing 2 HDFE groups                           F(   4,     19) =       1.20
    Statistics robust to heteroskedasticity           Prob > F        =     0.3429
                                                      R-squared       =     0.5672
                                                      Adj R-squared   =     0.4675
                                                      Within R-sq.    =     0.0448
    Number of clusters (hd_num)  =         20         Root MSE        =    76.9272

                                    (Std. err. adjusted for 20 clusters in hd_num)
    ------------------------------------------------------------------------------
                 |               Robust
    oc_costs_p~y | Coefficient  std. err.      t    P>|t|     [95% conf. interval]
    -------------+----------------------------------------------------------------
     1.post_2008 |          0  (omitted)
        1.reform |          0  (omitted)
                 |
       post_2008#|
          reform |
            1 1  |   6.603816   15.38318     0.43   0.673    -25.59354    38.80117
                 |
          1.univ |          0  (omitted)
                 |
       post_2008#|
            univ |
            1 1  |  -13.73123   16.48849    -0.83   0.415    -48.24204    20.77958
                 |
     reform#univ |
            1 1  |          0  (omitted)
                 |
       post_2008#|
     reform#univ |
          1 1 1  |  -30.31857   28.57854    -1.06   0.302    -90.13414      29.497
                 |
         casemix |  -93.29308   59.23271    -1.58   0.132    -217.2686    30.68242
           _cons |   555.7652   84.12418     6.61   0.000     379.6913    731.8391
    ------------------------------------------------------------------------------

    Absorbed degrees of freedom:
    -----------------------------------------------------+
     Absorbed FE | Categories  - Redundant  = Num. Coefs |
    -------------+---------------------------------------|
           paltu |        47          47           0    *|
            year |         7           1           6     |
    -----------------------------------------------------+
    * = FE nested within cluster; treated as redundant for DoF computation
     


    Difference-in-differences (post-reform x reform area) results for:
    Total surgical expenditures

    (MWFE estimator converged in 5 iterations)
    note: 1bn.post_2008 is probably collinear with the fixed effects (all partialle
    > d-out values are close to zero; tol = 1.0e-09)
    note: 1bn.reform is probably collinear with the fixed effects (all partialled-o
    > ut values are close to zero; tol = 1.0e-09)

    HDFE Linear regression                            Number of obs   =        300
    Absorbing 2 HDFE groups                           F(   2,     19) =       0.85
    Statistics robust to heteroskedasticity           Prob > F        =     0.4438
                                                      R-squared       =     0.9964
                                                      Adj R-squared   =     0.9956
                                                      Within R-sq.    =     0.0291
    Number of clusters (hd_num)  =         20         Root MSE        =     2.4872

                                    (Std. err. adjusted for 20 clusters in hd_num)
    ------------------------------------------------------------------------------
                 |               Robust
    oc_costs_d~d | Coefficient  std. err.      t    P>|t|     [95% conf. interval]
    -------------+----------------------------------------------------------------
     1.post_2008 |          0  (omitted)
        1.reform |          0  (omitted)
                 |
       post_2008#|
          reform |
            1 1  |  -.1006622    .782334    -0.13   0.899    -1.738106    1.536782
                 |
         casemix |   -2.38408   1.983913    -1.20   0.244    -6.536458    1.768298
           _cons |   27.07531   2.786743     9.72   0.000     21.24259    32.90803
    ------------------------------------------------------------------------------

    Absorbed degrees of freedom:
    -----------------------------------------------------+
     Absorbed FE | Categories  - Redundant  = Num. Coefs |
    -------------+---------------------------------------|
           paltu |        47          47           0    *|
            year |         7           1           6     |
    -----------------------------------------------------+
    * = FE nested within cluster; treated as redundant for DoF computation
     


    Triple-DiD (post-reform x reform area x university hospital) results for:
    Total surgical expenditures

    (MWFE estimator converged in 5 iterations)
    note: 1bn.post_2008 is probably collinear with the fixed effects (all partialle
    > d-out values are close to zero; tol = 1.0e-09)
    note: 1bn.reform is probably collinear with the fixed effects (all partialled-o
    > ut values are close to zero; tol = 1.0e-09)
    note: 1bn.univ is probably collinear with the fixed effects (all partialled-out
    >  values are close to zero; tol = 1.0e-09)
    note: 1bn.reform#1bn.univ is probably collinear with the fixed effects (all par
    > tialled-out values are close to zero; tol = 1.0e-09)

    HDFE Linear regression                            Number of obs   =        300
    Absorbing 2 HDFE groups                           F(   4,     19) =    1110.84
    Statistics robust to heteroskedasticity           Prob > F        =     0.0000
                                                      R-squared       =     0.9974
                                                      Adj R-squared   =     0.9968
                                                      Within R-sq.    =     0.2906
    Number of clusters (hd_num)  =         20         Root MSE        =     2.1348

                                    (Std. err. adjusted for 20 clusters in hd_num)
    ------------------------------------------------------------------------------
                 |               Robust
    oc_costs_d~d | Coefficient  std. err.      t    P>|t|     [95% conf. interval]
    -------------+----------------------------------------------------------------
     1.post_2008 |          0  (omitted)
        1.reform |          0  (omitted)
                 |
       post_2008#|
          reform |
            1 1  |  -.7853794   .4897351    -1.60   0.125    -1.810407    .2396479
                 |
          1.univ |          0  (omitted)
                 |
       post_2008#|
            univ |
            1 1  |   4.767819   2.968045     1.61   0.125     -1.44437    10.98001
                 |
     reform#univ |
            1 1  |          0  (omitted)
                 |
       post_2008#|
     reform#univ |
          1 1 1  |   8.982756   3.070955     2.93   0.009     2.555175    15.41034
                 |
         casemix |  -.8077307   .8525827    -0.95   0.355    -2.592207    .9767454
           _cons |   24.58912   1.224529    20.08   0.000     22.02615    27.15209
    ------------------------------------------------------------------------------

    Absorbed degrees of freedom:
    -----------------------------------------------------+
     Absorbed FE | Categories  - Redundant  = Num. Coefs |
    -------------+---------------------------------------|
           paltu |        47          47           0    *|
            year |         7           1           6     |
    -----------------------------------------------------+
    * = FE nested within cluster; treated as redundant for DoF computation

      3.   }
    (file output/2026-05-12/results_expenditures_post2007.tex not found)
    (output written to output/2026-05-12/results_expenditures_post2007.tex)
    (file output/2026-05-12/results_expenditures_post2008.tex not found)
    (output written to output/2026-05-12/results_expenditures_post2008.tex)

## Package bibliography

``` r
# Create
  bibliography <- cite_packages(output = "table",
                                out.dir = ".",
                                omit = NULL,
                                include.RStudio = FALSE,
                                cite.tidyverse = TRUE,
                                dependencies = FALSE,
                                pkgs = "Session"
                                )

# Print
  knitr::kable(bibliography)
```

| Package       | Version | Citation                                  |
|:--------------|:--------|:------------------------------------------|
| base          | 4.6.0   | R Core Team (2026)                        |
| collapse      | 2.1.6   | Krantz (2024a); Krantz (2025)             |
| data.table    | 1.18.4  | Barrett et al. (2026)                     |
| extrafont     | 0.20    | Chang (2025)                              |
| fastplyr      | 0.9.92  | Christofides (2026)                       |
| fastverse     | 0.3.4   | Krantz (2024b)                            |
| geofi         | 1.2.1   | Kainu et al. (2026)                       |
| ggrepel       | 0.9.8   | Slowikowski (2026)                        |
| ggspatial     | 1.1.10  | Dunnington (2025)                         |
| ggthemes      | 5.2.0   | Arnold (2025)                             |
| grateful      | 0.3.0   | Rodriguez-Sanchez and Jackson (2025)      |
| here          | 1.0.2   | Müller (2025)                             |
| janitor       | 2.2.1   | Firke (2024)                              |
| kit           | 0.0.21  | Jacob (2026)                              |
| pxweb         | 0.17.0  | Magnusson et al. (2019)                   |
| sf            | 1.1.1   | Pebesma (2018); Pebesma and Bivand (2023) |
| Statamarkdown | 0.9.6   | Hemken (2025)                             |
| tidygeocoder  | 1.0.6   | Cambon et al. (2021)                      |
| tidyverse     | 2.0.0   | Wickham et al. (2019)                     |

<div id="refs" class="references csl-bib-body hanging-indent"
entry-spacing="0">

<div id="ref-ggthemes" class="csl-entry">

Arnold, Jeffrey B. 2025. *<span class="nocase">ggthemes</span>: Extra
Themes, Scales and Geoms for “<span class="nocase">ggplot2</span>”*.
<https://doi.org/10.32614/CRAN.package.ggthemes>.

</div>

<div id="ref-datatable" class="csl-entry">

Barrett, Tyson, Matt Dowle, Arun Srinivasan, Jan Gorecki, Michael
Chirico, Toby Hocking, Benjamin Schwendinger, and Ivan Krylov. 2026.
*<span class="nocase">data.table</span>: Extension of
“<span class="nocase">data.frame</span>”*.
<https://doi.org/10.32614/CRAN.package.data.table>.

</div>

<div id="ref-tidygeocoder" class="csl-entry">

Cambon, Jesse, Diego Hernangómez, Christopher Belanger, and Daniel
Possenriede. 2021. “<span class="nocase">tidygeocoder</span>: An r
Package for Geocoding.” *Journal of Open Source Software* 6 (65): 3544.
<https://doi.org/10.21105/joss.03544>.

</div>

<div id="ref-extrafont" class="csl-entry">

Chang, Winston. 2025. *<span class="nocase">extrafont</span>: Tools for
Using Fonts*. <https://doi.org/10.32614/CRAN.package.extrafont>.

</div>

<div id="ref-fastplyr" class="csl-entry">

Christofides, Nick. 2026. *<span class="nocase">fastplyr</span>: Fast
Alternatives to “<span class="nocase">tidyverse</span>” Functions*.
<https://doi.org/10.32614/CRAN.package.fastplyr>.

</div>

<div id="ref-ggspatial" class="csl-entry">

Dunnington, Dewey. 2025. *<span class="nocase">ggspatial</span>: Spatial
Data Framework for Ggplot2*.
<https://doi.org/10.32614/CRAN.package.ggspatial>.

</div>

<div id="ref-janitor" class="csl-entry">

Firke, Sam. 2024. *<span class="nocase">janitor</span>: Simple Tools for
Examining and Cleaning Dirty Data*.
<https://doi.org/10.32614/CRAN.package.janitor>.

</div>

<div id="ref-Statamarkdown" class="csl-entry">

Hemken, Doug. 2025. *Statamarkdown: “Stata” Markdown*.
<https://doi.org/10.32614/CRAN.package.Statamarkdown>.

</div>

<div id="ref-kit" class="csl-entry">

Jacob, Morgan. 2026. *<span class="nocase">kit</span>: Data Manipulation
Functions Implemented in c*.
<https://doi.org/10.32614/CRAN.package.kit>.

</div>

<div id="ref-geofi" class="csl-entry">

Kainu, Markus, Joona Lehtomaki, Juuso Parkkinen, Jani Miettinen, Pyry
Kantanen, Sampo Vesanen, and Leo Lahti. 2026.
*<span class="nocase">geofi: Access Finnish Geospatial Data</span>*
(version 1.2.1). <https://doi.org/10.32614/CRAN.package.geofi>.

</div>

<div id="ref-collapse2024" class="csl-entry">

Krantz, Sebastian. 2024a. “<span class="nocase">collapse</span>:
Advanced and Fast Statistical Computing and Data Transformation in r.”
<https://arxiv.org/abs/2403.05038>.

</div>

<div id="ref-fastverse" class="csl-entry">

———. 2024b. *<span class="nocase">fastverse</span>: A Suite of
High-Performance Packages for Statistics and Data Manipulation*.
<https://doi.org/10.32614/CRAN.package.fastverse>.

</div>

<div id="ref-collapse2025" class="csl-entry">

———. 2025. *<span class="nocase">collapse</span>: Advanced and Fast Data
Transformation in r*. <https://doi.org/10.5281/zenodo.8433090>.

</div>

<div id="ref-pxweb" class="csl-entry">

Magnusson, Mans, Markus Kainu, Janne Huovari, and Leo Lahti. 2019.
“<span class="nocase">pxweb</span>: R Tools for PX-WEB API.”

</div>

<div id="ref-here" class="csl-entry">

Müller, Kirill. 2025. *<span class="nocase">here</span>: A Simpler Way
to Find Your Files*. <https://doi.org/10.32614/CRAN.package.here>.

</div>

<div id="ref-sf2018" class="csl-entry">

Pebesma, Edzer. 2018. “<span class="nocase">Simple Features for R:
Standardized Support for Spatial Vector Data</span>.” *The R Journal* 10
(1): 439–46. <https://doi.org/10.32614/RJ-2018-009>.

</div>

<div id="ref-sf2023" class="csl-entry">

Pebesma, Edzer, and Roger Bivand. 2023. *<span class="nocase">Spatial
Data Science: With applications in R</span>*. Chapman and Hall/CRC.
<https://doi.org/10.1201/9780429459016>.

</div>

<div id="ref-base" class="csl-entry">

R Core Team. 2026. *R: A Language and Environment for Statistical
Computing*. Vienna, Austria: R Foundation for Statistical Computing.
<https://doi.org/10.32614/R.manuals>.

</div>

<div id="ref-grateful" class="csl-entry">

Rodriguez-Sanchez, Francisco, and Connor P. Jackson. 2025.
*<span class="nocase">grateful</span>: Facilitate Citation of R
Packages*. <https://pakillo.github.io/grateful/>.

</div>

<div id="ref-ggrepel" class="csl-entry">

Slowikowski, Kamil. 2026. *<span class="nocase">ggrepel</span>:
Automatically Position Non-Overlapping Text Labels with
“<span class="nocase">ggplot2</span>”*.
<https://doi.org/10.32614/CRAN.package.ggrepel>.

</div>

<div id="ref-tidyverse" class="csl-entry">

Wickham, Hadley, Mara Averick, Jennifer Bryan, Winston Chang, Lucy
D’Agostino McGowan, Romain François, Garrett Grolemund, et al. 2019.
“Welcome to the <span class="nocase">tidyverse</span>.” *Journal of Open
Source Software* 4 (43): 1686. <https://doi.org/10.21105/joss.01686>.

</div>

</div>
