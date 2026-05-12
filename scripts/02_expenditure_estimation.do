

*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*
* TABLE SETTINGS
*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*

// What statistics we want to display
  local stats "ymean premean N, labels("%mean($ y_{ht} $)" "mean($ y_{ht} | \text{Post}_t=0 $)" "N") fmt(%12.3f %12.3f %12.0fc)"
  
// Other settings
  local table_settings "fragment label nolines nomtitles nonum nogaps collab(none) b(%12.3f) se(%12.3f) starlevels(* 0.10 ** 0.05 *** 0.01) substitute("\_" "_") tex"

// File path
  local filepath "output/${tag}/"


*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*
* RUN THE ESTIMATIONS
*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*

// Re-open the data
  use data/${tag}/final/expenditure_data_final.dta, clear

// Check the uniqueness
  isid paltu year

// Controls
  local controls "casemix"
  local absorb "paltu year"
  
// The level of SE clustering
  local cluster hd_num

// Outcomes
  local outcomes "oc_costs_pspel_wn oc_costs_pspel_wy oc_costs_deflated"

// Estimate

  foreach post_year in 2007 2008 {
  foreach outcome in `outcomes' {

    // Message
      local label: variable label `outcome'
      di " " _n(3) "Difference-in-differences (post-reform x reform area) results for:" _n "`label'" _n(1)

    // Normal DiD
      reghdfe `outcome' post_`post_year'##reform `controls', vce(cluster `cluster') absorb(`absorb')
      quietly{
        * Add outcome mean
          estadd ysumm
          eststo did_`outcome'_`post_year'
        * Add pre-treatment outcome mean
          summ `outcome' if e(sample) & post_`post_year' == 0
          * reghdfe `outcome' post_`post_year'##reform `controls' if post_`post_year' == 0, vce(cluster `cluster') absorb(`absorb')
          * estadd ysumm
          * local premean = `e(ymean)'
          local premean = r(mean)
          est restore did_`outcome'_`post_year'
          estadd scalar premean = `premean'
          macro drop premean
      }
  
    // Message
      di " " _n(3) "Triple-DiD (post-reform x reform area x university hospital) results for:" _n "`label'" _n(1)

    // Triple DiD
      reghdfe `outcome' post_`post_year'##reform##univ `controls', vce(cluster `cluster') absorb(`absorb') 
      quietly{
        * Add outcome mean
          estadd ysumm
          eststo ddd_`outcome'_`post_year'
        * Add pre-treatment outcome mean
          summ `outcome' if e(sample) & post_`post_year' == 0
          * reghdfe `outcome' post_`post_year'##reform##univ `controls' if post_`post_year'==0, vce(cluster `cluster') absorb(`absorb')
          * estadd ysumm
          * local premean = `e(ymean)'
          local premean = r(mean)
          est restore ddd_`outcome'_`post_year'
          estadd scalar premean = `premean'
          macro drop premean
      }
  
  }
  }


*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*
* TABULATE
*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*

// Tables
  foreach post_year in 2007 2008 {
    esttab ///
    did_oc_costs_deflated_`post_year' ///
    ddd_oc_costs_deflated_`post_year' ///
    did_oc_costs_pspel_wy_`post_year' ///
    ddd_oc_costs_pspel_wy_`post_year' ///
    using `filepath'results_expenditures_post`post_year'.tex, ///
      replace ///
      keep(1.post_`post_year'#1.reform 1.post_`post_year'#1.reform#1.univ) ///
      coeflabels(1.post_`post_year'#1.reform "$\text{Treated}_h \times \text{Post}_t$" ///
                 1.post_`post_year'#1.reform#1.univ "$\text{Treated}_h \times \text{Post}_t \times \text{Teaching}_h$") ///
      stats(`stats') ///
      `table_settings'
  }

