

*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*
* IMPORT THE DATA
*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*

// Import the data
  use data/${tag}/final/expenditure_data_final.dta, clear


*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*
* TABLE SETTINGS
*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*

// Set how numbers in the table are formatted
  local format "%3.2f"
  
// Set other table settings
  local settings nolines stats() nonumber nomtitles nonote label booktabs noobs f collabels(none) nolines


*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*
* LIST THE VARIABLES WE ARE INTERESTED IN
*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*

// List outcomes
  local outcomes "oc_costs_pspel_wn oc_costs_pspel_wy oc_costs_deflated"


*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*
* SUM STATS OF THE ESTIMATION DATA
*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*

// Clear estimations
  eststo clear

// Calculate descriptive statistics
  quietly {
      //Whole sample
        eststo desc_all: estpost tabstat `outcomes', c(s) stat(mean sd N)
      //Reform and control areas separately
        foreach area in reform control {
          eststo desc_`area': estpost tabstat `outcomes' if `area'==1, c(s) stat(mean sd N)
        }
  }

// File path
  local filepath "output/${tag}/sum_costs.tex"

// Tabulate
    esttab ///
    desc_all desc_reform desc_control ///
    using `filepath', ///
      replace ///
      cells("mean(fmt(`format')) sd(fmt(`format')) count(fmt(%10.0fc))") ///
      `settings'


*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*
* CALCULATE PRE-REFORM MEANS BY HOSPITAL TYPE
*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*

// Clear estimations from memory
  eststo clear

// Keep only pre-reform observations
  keep if post_2007 == 0

// Calculate descriptive statistics
    foreach outcome in `outcomes' {
      foreach type in all univ central other {
        quietly eststo `outcome'_`type': estpost tabstat `outcome' if `type' == 1, c(s) stat(mean sd N)
      }
    }

// Models
  * Expenditures perspell
      local models_perspell ///
        oc_costs_pspel_wn_all ///
        oc_costs_pspel_wn_univ ///
        oc_costs_pspel_wn_central ///
        oc_costs_pspel_wn_other ///
        oc_costs_pspel_wy_all ///
        oc_costs_pspel_wy_univ ///
        oc_costs_pspel_wy_central ///
        oc_costs_pspel_wy_other
  * Total expenditures
      local models_total ///
        oc_costs_deflated_all ///
        oc_costs_deflated_univ ///
        oc_costs_deflated_central ///
        oc_costs_deflated_other

// Define file paths
  foreach type in perspell total {
      local filepath_`type' "output/${tag}/sum_oc_costs_`type'.tex"
  }

// Tabulate
  foreach type in perspell total {

    // First write the means to the first row
      esttab ///
      `models_`type'' ///
      using `filepath_`type'', ///
        replace ///
        cells("mean(fmt(`format'))") ///
        rename(oc_costs_pspel_wn "\hspace{1em}Mean" oc_costs_pspel_wy "\hspace{1em}Mean" oc_costs_deflated "\hspace{1em}Mean") ///
        `settings'

    // Then add the standard deviations to the second row
      esttab ///
      `models_`type'' ///
      using `filepath_`type'', ///
        append ///
        cells(sd(par("(" ")") fmt(`format'))) ///
        rename(oc_costs_pspel_wn "\hspace{1em}SD" oc_costs_pspel_wy "\hspace{1em}SD" oc_costs_deflated "\hspace{1em}SD") ///
        `settings'

    // Then add the observation counts to the third row
      esttab ///
      `models_`type'' ///
      using `filepath_`type'', ///
        append ///
        cells(count(fmt(%10.0fc))) ///
        rename(oc_costs_pspel_wn "\hspace{1em}N" oc_costs_pspel_wy "\hspace{1em}N" oc_costs_deflated "\hspace{1em}N") ///
        `settings'

  }

