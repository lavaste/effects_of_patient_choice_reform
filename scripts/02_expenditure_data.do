

*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*
* IMPORT THE DATA
*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*

// Import the expenditure data from two files
  * eakuutio_ot_0408.xls: covers years 2004-2008
  * eakuutio_ot_0610.xls: covers years 2006-2010
  * Data is so old that it is not publicly available. We have acquired it from Finnish Insitute for Health and Welfare by email.
  * Newer versions of the data are available here: https://thl.fi/data-ja-tilastot/sote-talous/sairaaloiden-tuottavuus#tuottajatietokannat-1

// Loop through both files
  foreach file in 0610 0408 {
  
  	// Import
  		import excel using data/expenditure_data/eakuutio_ot_`file'.xls, case(lower) clear sheet("eakuutio") firstrow cellrange(A4)
  
  	// Drop empty rows
  		drop if missing(sairaala)
  
  	// Destring as many vars as possible
  		quietly ds, has(type string)
  		destring `r(varlist)', replace
  
  	// Drop vars
  		keep sairaalakoodi vuosi sairaalatyyppi shpkoodi shpnnimi sairaala erikoisala painotetutepisoditlkm episoditlkm painotetutavojahoitojaksot* avojalaitoshoitojaksotlkm casemixindeksi hoitopäiväthoitojaksotlkm episodituoslkm hoitojaksotuotosdrglkm kustannukset
  
  	// Rename vars
  		rename sairaalakoodi paltu
  		rename vuosi year
  		rename sairaalatyyppi hosp_type
  		rename shpkoodi hd_num
  		rename shpnnimi hd_name
  		rename sairaala hosp_name
  		rename erikoisala specialty
  		rename painotetutepisoditlkm episodes_wy
  		rename episoditlkm episodes_wn
  		capture: rename painotetutavojahoitojaksotl spells_wy
  		capture: rename painotetutavojahoitojaksot spells_wy
  		rename avojalaitoshoitojaksotlkm spells_wn
  		rename casemixindeksi casemix
  		rename hoitopäiväthoitojaksotlkm LOS
  		rename episodituoslkm episode_product
  		rename hoitojaksotuotosdrglkm spell_product
  		rename kustannukset costs

  	// Compress and save
  		compress
  		save data/${tag}/processed/temp_`file'.dta, replace
  		
  }


*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*
* APPEND
*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*

// Open the first file
	use data/${tag}/processed/temp_0408.dta, clear
	
// Keep only 2004-2005 (rest of the years are in the second file)
	keep if year <= 2005
	
// Add the second file
	append using data/${tag}/processed/temp_0610.dta

// Keep only the years which belong to our estimation period
  keep if year >= ${analysis_begin} & year <= ${analysis_end}

// Sort
	sort paltu year
	
// Add price index
	merge m:1 year using data/${tag}/processed/price_index.dta, keep(match) assert(match using) nogenerate keepusing(priceindex)


*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*
* APPLY SAMPLE RESTRICTIONS
*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*

// Only surgical ward expenditures
	keep if specialty=="20 KIRURGIA"

// Same restrictions as in the main data
	drop if inlist(hosp_name, "SAIRAALA ORTON", "REUMASÄÄTIÖ SAIRAALA")


*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*
* MODIFY AND CLEAN THE DATA
*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*

// Compile HUS-region
	replace hd_num = "25" if inlist(hd_num, "25", "HY", "LU", "LO", "PO")

// Manually add hospital district ID for health centre hospitals
  replace hd_num = "09" if paltu == 90176
  replace hd_num = "13" if paltu == 90280
  replace hd_num = "18" if paltu == 90286
  replace hd_num = "06" if paltu == 90375
  replace hd_num = "04" if paltu == 90424
  replace hd_num = "06" if paltu == 90532
  replace hd_num = "13" if paltu == 90572
  replace hd_num = "05" if paltu == 90614
  replace hd_num = "07" if paltu == 90615
  replace hd_num = "18" if paltu == 90643
  replace hd_num = "10" if paltu == 90667
  replace hd_num = "16" if paltu == 90676
  replace hd_num = "08" if paltu == 90709
  * Verify that all hospitals have hospital district IDs
    assert !inlist(hd_num, "TK", "")

// Iisalmen sairaala (40402) and Ylä-Savon terveyskeskus (90748) are the same. The name and ID changed at some point between 2004-2010.
  replace paltu = 40402 if paltu == 90748

// Deflate the expenditures
	gen costs_deflated = costs / (priceindex / 100)
	format costs_deflated %15.0f

// Hospital type indicators
	// University hospital
		gen univ = (hosp_type == "Yliopistosairaala")
	// Central hospital
		gen central = (hosp_type == "Keskussairaala")
	// Other hospitals
		gen other = (univ == 0 & central == 0)
	// Quality check
		gen temp=univ + central + other
		assert temp==1
		drop temp

// Post-reform dummy
  // The reform was implemented in 1st October 2007 so it is not clear which is the first reform year. We can try both 2007 and 2008.
    gen post_2007 = (year >= 2007)
    gen post_2008 = (year >= 2008)

// Reform and control area dummies
	gen reform = (inlist(hd_num, "15", "16", "06", "07"))
	gen control = (reform == 0)

// Indicator for all hospitals
  gen all = 1

// Outcomes
	* Costs per spell
	  foreach x in y n {
		  gen oc_costs_pspel_w`x' = costs_deflated / spells_w`x'
	  }
	* Total costs
		rename costs_deflated oc_costs_deflated

// Outcome labels
  label variable oc_costs_pspel_wy "Surgical expenditures per DRG-weighted spell"
  label variable oc_costs_pspel_wn "Surgical expenditures per spell"
  label variable oc_costs_deflated "Total surgical expenditures"

// Rescale costs: millions of euros
	replace oc_costs_deflated = oc_costs_deflated / 1000000

// Destring hospital district number
	destring hd_num, replace
	
// Keep only variables we need
  keep year hd_num paltu hosp_name reform control post_* univ central other all casemix oc_* 

// Save the data
  compress
  save data/${tag}/final/expenditure_data_final.dta, replace

