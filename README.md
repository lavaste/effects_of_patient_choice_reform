# Improving Performance Through Allocation and Competition: Evidence from a Patient Choice Reform

**Authors**: [Mika Kortelainen](https://sites.google.com/view/mikakorte/home) ⓡ [Liisa T. Laine](https://www.liisalaine.net/) ⓡ [Konsta Lavaste](https://sites.google.com/view/lavaste) ⓡ [Tanja Saxell](https://sites.google.com/site/tsaxell/) ⓡ [Luigi Siciliani](https://sites.google.com/a/york.ac.uk/luigi-siciliani/home)

**Description**: Scripts for a paper which studies the effects of a regional patient choice reform in Finland. This repository contains the scripts which use open source data, while most of the scripts use confidential data that we use in Statistics Finland's remote system Fiona.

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
│   ├── 02_expenditures_data.do
│   ├── 02_expenditures_descriptive.do
│   └── 02_expenditures_estimation.do
├── effects_of_patient_choice_reform.Rproj
├── master_report.md
└── master_report.qmd
```

**Main file**: Run the whole script from `master_report.qmd`.

**Scripts**: The master report calls for R (`.R`) and Stata (`.do`) scripts which are stored in `scripts` folder.

## Output

### 1) Map of Finland with hospital districts and hospital locations

### 2) Analysis on the effects of the patient choice reform on hospital expenditures

## To do list

TBA
