# Improving Performance Through Allocation and Competition: Evidence from a Patient Choice Reform

**Authors**: [Mika Kortelainen](https://sites.google.com/view/mikakorte/home) ⓡ [Liisa T. Laine](https://www.liisalaine.net/) ⓡ [Konsta Lavaste](https://sites.google.com/view/lavaste) ⓡ [Tanja Saxell](https://sites.google.com/site/tsaxell/) ⓡ [Luigi Siciliani](https://sites.google.com/a/york.ac.uk/luigi-siciliani/home)

**Description**: Scripts for a paper which studies the effects of a regional patient choice reform in Finland. This repository contains the scripts which use open source data, while most of the scripts use confidential data that we use in Statistics Finland's remote system Fiona. Statistical code for the main analysis will be published as a downloadable replication package.

## Repository structure

```
effects_of_patient_choice_reform/
├── data/
│   ├── expenditure_data/
│   ├── shapefiles/
│   ├── hospital_district_key/
│   └── [timestamped folders]
├── output/
│   └── [timestamped folders]
├── scripts/
│   ├── 00_setup.R
│   ├── 01_maps.R
│   ├── 02_price_index.R
│   ├── 02_expenditure_data.do
│   ├── 02_expenditure_descriptive.do
│   └── 02_expenditure_estimation.do
├── effects_of_patient_choice_reform.Rproj
├── README.md
├── master_report.md
└── master_report.qmd
```

**Master script**: `master_report.qmd`.

**Other scripts**: The master script calls for R (`.R`) and Stata (`.do`) scripts which are stored in the `scripts` folder.

## Output

The master script produces graphs and tables which can be viewed from the master report (`master_report.md`) or from separate files in the timestamped subfolders within the `output` folder. The master report also includes full regression output from Stata.

### 1) Maps

Produces three maps:

1. `map_main.pdf`: Map of Finland with reform and control areas as well as hospitals that performed orthopeadic surgeries in 2004–2010. Reform and control area hospitals are displayed differently.
2. `map_bytype.pdf`: Map of Finland with reform and control areas as well as hospitals that performed orthopeadic surgeries in 2004–2010. Teaching, central, and regional hospitals are displayed differently.
3. `map_excluded.pdf`: Map of reform area displaying the area excluded fromt he baseline analysis due to a hospital closure in the pre-reform period. *NOTE: This figure is not currently displayed in the paper.*

### 2) Analysis on the effects of the patient choice reform on surgical expenditures

Unlike the main analysis, we run this analysis using open source data from Finnish Institute for Health and Welfare (THL) and Statistics Finland:
1. Expenditure data was acquired from THL by email. The newer versions of the data are available from their [website](https://thl.fi/data-ja-tilastot/sote-talous/sairaaloiden-tuottavuus#tuottajatietokannat-1).
2. The expenditures were deflated using [price index of public expenditure](https://stat.fi/en/statistics/jmhi).

The output includes:
1. `sum_costs.tex`: Summary statistics of the estimation sample. *NOTE: This table is not currently displayed in the paper.*
2. `sum_oc_costs_per_spell.tex`: Pre-reform means of the expenditure per patient (€) by hospital type.
3. `sum_oc_costs_total.tex`: Pre-reform means of the total expenditure (€) by hospital type.
4. `results_expenditures_post2007.tex`: Estimation results if we define the post-reform period to begin from **2007**. Ambiguity arises from the fact that (i) we have annual panel data and (ii) the reform began in 1st October 2007.
5. `results_expenditures_post2008.tex`: Estimation results if we define the post-reform period to begin from **2008**. Ambiguity arises from the fact that (i) we have annual panel data and (ii) the reform began in 1st October 2007. *NOTE: This table is not currently displayed in the paper.*
