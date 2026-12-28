# Patient Readmission Analysis

## Project Overview

Hospital readmissions are an important area of healthcare analytics because they can provide insights into patient outcomes, healthcare utilisation and patterns in hospital admissions.

This project explores **30-day hospital readmissions among patients with diabetes** using the Diabetes 130-US Hospitals dataset. The objective was to investigate patient demographics, hospital admission characteristics, previous healthcare utilisation and diagnosis categories associated with readmission within 30 days.

The project follows an end-to-end data analytics workflow using **PostgreSQL, R and Microsoft Power BI**, covering data inspection and validation, data cleaning, exploratory analysis, statistical visualization and interactive dashboard development.

## Project Objectives

- Analyse the distribution of hospital readmission outcomes.
- Examine relationships between patient demographics and 30-day readmission.
- Investigate whether previous inpatient, emergency and outpatient visits are associated with readmission.
- Explore the relationship between hospital stay duration, number of diagnoses and readmission rates.
- Examine frequently recorded primary, secondary and additional diagnosis categories.
- Present key findings through an interactive Power BI dashboard.

## Dataset

**Dataset:** [Diabetes 130-US Hospitals for Years 1999–2008](https://archive.ics.uci.edu/dataset/296/diabetes)

**Source:** UCI Machine Learning Repository

The dataset contains 101,766 hospital encounters involving patients with diabetes across 130 US hospitals between 1999 and 2008.

Each row represents a hospital encounter. The dataset includes:

- Patient demographics
- Admission and discharge information
- Length of hospital stay
- Laboratory procedures and medications
- Previous outpatient, emergency and inpatient visits
- Primary, secondary and additional diagnosis codes
- Readmission outcomes

### Readmission outcome categories

- `<30`: Readmitted within 30 days.
- `>30`: Readmitted after 30 days.
- `NO`: No readmission recorded in the dataset's observation window.

## Tools and Technologies

| Tool | Purpose |
|---|---|
| PostgreSQL | Data cleaning, transformation and exploratory SQL analysis |
| R | Statistical analysis, data exploration and visualisation |
| Tidyverse | Data manipulation and analysis |
| ggplot2 | Statistical visualisation |
| Microsoft Power BI | Interactive dashboard development |
| Git & GitHub | Version control and project documentation |

---

## Project Workflow

### 1. SQL – Data Cleaning and Exploratory Analysis

**Tool:** PostgreSQL

The raw dataset was imported into PostgreSQL, with the original data preserved in a separate raw table.

#### Data preparation

- Imported the original dataset into `diabetic_raw_data`.
- Created separate mapping tables for admission type, discharge disposition and admission source.
- Used mapping tables to interpret categorical identifiers.
- Converted numeric variables into appropriate data types.
- Converted the diabetes medication indicator into a Boolean variable.
- Preserved diagnosis codes and categorical identifiers as text.
- Created a cleaned analysis table named `diabetic_clean_data_v2`.

#### Handling exclusions

Five discharge disposition categories were excluded from the analysis cohort:

`11, 13, 14, 19, 20`

These categories correspond to hospice or expired discharge dispositions.

After applying these project-specific exclusions, the cleaned dataset contained **99,343 encounters**.

#### SQL analysis

The SQL analysis explored:

- Overall readmission distribution.
- Missing and unavailable values.
- Patient encounter frequency.
- Age and gender distribution.
- Admission types and discharge dispositions.
- Length of hospital stay.
- Previous healthcare utilisation.
- Number of diagnoses.
- Frequently recorded diagnosis codes.

SQL was also used to calculate encounter counts and readmission rates for different patient and admission categories.

### 2. R – Exploratory Data Analysis and Statistical Visualisation

**Tool:** R

The cleaned dataset was imported into R for further exploratory and statistical analysis.

#### Data quality assessment

- Checked dataset dimensions and variable types.
- Identified missing-value placeholders (`?`).
- Checked for actual missing values.
- Verified duplicate encounter IDs.
- Examined the distribution of numerical variables.
- Calculated descriptive statistics, including mean, median, standard deviation, minimum and maximum.

#### Healthcare utilisation analysis

Investigated the relationship between previous healthcare utilisation and 30-day readmission rates.

Variables analysed:

- `number_inpatient`
- `number_emergency`
- `number_outpatient`

The analysis examined how readmission rates varied with the number of previous visits.

#### Patient and encounter characteristics

Explored readmission patterns across:

- Number of diagnoses.
- Length of hospital stay.
- Patient age and other encounter characteristics.

#### Diagnosis analysis

Analysed primary, secondary and additional diagnosis codes separately.

- Identified the 20 most frequently recorded diagnosis codes for each diagnosis position.
- Calculated encounter counts and 30-day readmission rates.
- Mapped diagnosis codes to descriptive disease labels using ICD-9-CM descriptions.
- Used `dplyr` joins to combine diagnosis descriptions with the analysis results.
- Created visualisations using `ggplot2`.

The top 20 diagnoses were selected based on encounter frequency rather than readmission rate, reducing the emphasis on categories with potentially very small sample sizes.

#### Visualisations

Created statistical visualisations to examine:

- Previous inpatient visits and readmission rates.
- Previous emergency visits and readmission rates.
- Previous outpatient visits and readmission rates.
- Number of diagnoses and readmission rates.
- Readmission rates across frequently recorded diagnosis categories.

### 3. Power BI – Interactive Dashboard

**Tool:** Microsoft Power BI

The analysis results were brought into Power BI to create a four-page dashboard presenting the major findings.

#### Page 1 – Readmission Overview

- Total eligible encounters.
- Number of encounters readmitted within 30 days.
- Overall 30-day readmission rate.
- Unique patients.
- Distribution of readmission outcomes.
- Readmission rates by age group and gender.

#### Page 2 – Healthcare Utilisation

- 30-day readmission rates by previous inpatient visits.
- 30-day readmission rates by previous emergency visits.
- 30-day readmission rates by previous outpatient visits.

Categories with fewer than 30 encounters were hidden from these charts for visual readability. The underlying analysis data were retained.

#### Page 3 – Patient and Encounter Characteristics

- Readmission rates by length of hospital stay.
- Readmission rates by admission type.
- Readmission rates by number of diagnoses.

#### Page 4 – Diagnosis Analysis

- Readmission rates across the 20 most frequently recorded primary diagnoses.
- Readmission rates across the 20 most frequently recorded secondary diagnoses.
- Readmission rates across the 20 most frequently recorded additional diagnoses.

The dashboard uses DAX measures to calculate total encounters, 30-day readmissions, readmission rate and unique patients.

---

## Key Findings

The analysis identified several patterns in the eligible encounter cohort.

### Overall readmission

- 99,343 eligible encounters were included.
- 11,314 encounters were labelled as readmitted within 30 days.
- The overall 30-day readmission proportion was **11.39%**.
- The cohort contained 69,990 unique patients.

### Patient characteristics

- The `[20-30)` age group had the highest observed 30-day readmission rate at approximately 14.31%.
- Female and male encounters showed similar readmission rates.

### Healthcare utilisation

- Higher numbers of previous inpatient visits generally corresponded to higher observed 30-day readmission rates.
- Previous emergency visits showed a similar upward pattern.
- Previous outpatient visits did not demonstrate a consistent upward trend.

### Hospital stay and diagnoses

- Longer hospital stays generally showed higher observed readmission rates, although the pattern was not perfectly consistent.
- Readmission rates generally increased across lower diagnosis counts, with some fluctuations at higher counts.

### Diagnosis categories

- Readmission rates varied across frequently recorded primary, secondary and additional diagnosis categories.
- Among the 20 most frequently recorded primary diagnoses, diabetes with neurological manifestations had the highest observed 30-day readmission rate at 18.61%. In the additional diagnosis analysis, it also showed a high rate of 17.88%, followed by chronic kidney disease at 17.36%.
- Among the selected secondary diagnoses, hypertensive renal disease had the highest observed readmission rate at 15.60%.

*Note: These are descriptive findings from the analysed dataset and should not be interpreted as evidence of causation.*

## Limitations and Considerations

- The analysis uses encounter-level observations; multiple encounters may belong to the same patient.
- The five discharge disposition exclusions were applied as a project-specific rule, not as an official readmission-measure definition.
- The `?` values represent missing or unavailable information in the source dataset and were not automatically treated as zero.
- Some diagnosis categories and higher healthcare utilisation groups have relatively small encounter counts, which can produce unstable percentages.
- Diagnosis descriptions were manually mapped using ICD-9-CM references; one code (38) remained unverified.
- Observed associations do not establish causation.
- The overall 11.39% figure is a descriptive proportion for this project's eligible cohort, not an official hospital quality metric.

## Conclusion

This project demonstrates an end-to-end approach to healthcare data analysis, combining SQL-based data preparation, statistical exploration in R and interactive reporting in Power BI.

## Dashboard Preview

The Power BI dashboard is organised into four pages covering readmission outcomes, healthcare utilisation, patient and encounter characteristics, and diagnosis analysis.

### 1. Readmission Overview

![Readmission Overview](images/readmission_overview.png)

### 2. Healthcare Utilisation

![Healthcare Utilisation](images/healthcare_utilization.png)

### 3. Patient and Encounter Characteristics

![Patient and Encounter Characteristics](images/patient_and_encounter.png)

### 4. Diagnosis Analysis

**Primary and Secondary Diagnoses**

![Primary and Secondary Diagnosis Analysis](images/diagnosis_a_1_2.png)

**Additional Diagnoses**

![Additional Diagnosis Analysis](images/diagnosis_a_additional.png)
