                                            ########### Loading libraries and Data importing #############

## Loading the libraries
library(tidyverse)

## Importing data
diabetic_clean_data <- read_csv("C:/Users/lenov/OneDrive/Desktop/personal projects/Patient_Readmission_Analysis/sql/diabetic_clean_data_v2.csv")

                                                ########### Data quality assessment #############

## Inspecting data's structure and data 
glimpse(diabetic_clean_data)
head(diabetic_clean_data)

## Inspecting missing values ('?) within the data
unknown_values <- diabetic_clean_data %>%
  summarise(
    across(where(is.character), ~ sum(. == "?", na.rm = TRUE)))

unknown_values
## based on the results, we can notice that the weight column has the highest number of missing values followed by medical_specialty and payer_code.

## Inspecting NA values 
missing_values <- diabetic_clean_data %>%
  summarise(
    across(everything(), ~ sum(is.na(.)))
  )

missing_values
## based on the results there are no NA values present in the data set.

## Finding for duplicate values
duplicate_encounter_id <- diabetic_clean_data %>%
  summarise(duplicates = sum(duplicated(encounter_id)))

duplicate_encounter_id

## Checking the distinct patient_nbr ids
distinct_patient_nbr <- diabetic_clean_data %>%
  summarise(unique_patients = n_distinct(patient_nbr))

distinct_patient_nbr

## Converting the data types of encounter_id and patient_nbr from <dbl> to <chr>
diabetic_clean_data <- diabetic_clean_data %>%
  mutate(patient_nbr = as.character(patient_nbr),
         encounter_id = as.character(encounter_id))

glimpse(diabetic_clean_data)

                                          ########### Descriptive statistical analysis ############# 

## Calculating the min, max, mean and sd values of all the numerical variables
stat_values <- diabetic_clean_data %>%
  summarise(
    across(
      all_of(c(
        "time_in_hospital",
        "num_lab_procedures",
        "num_procedures",
        "num_medications",
        "number_outpatient",
        "number_emergency",
        "number_inpatient",
        "number_diagnoses"
      )),
      list(
        min = ~min(.x, na.rm = TRUE),
        max = ~max(.x, na.rm = TRUE),
        mean = ~mean(.x, na.rm = TRUE),
        median = ~median(.x, na.rm = TRUE),
        sd = ~sd(.x, na.rm = TRUE)
      )
    )
  )

print(stat_values, width = Inf)

# Visualizing the distribution

## Inpatient visits
ggplot(diabetic_clean_data, aes(x = number_inpatient)) + geom_histogram()  +
  labs(
    title = "Distribution of Previous Inpatient Visits",
    x = "Number of Previous Inpatient Visits",
    y = "Number of Encounters"
  )
## result: right-skewed (positively skewed) distribution 

## Outpatient visits
ggplot(diabetic_clean_data, aes(x = number_outpatient)) + geom_histogram()  +
  labs(
    title = "Distribution of Previous Outpatient Visits",
    x = "Number of Previous Outpatient Visits",
    y = "Number of Encounters"
  )
## result: right-skewed (positively skewed) distribution 

## Emergency visits
ggplot(diabetic_clean_data, aes(x = number_emergency)) + geom_histogram()  +
  labs(
    title = "Distribution of Emergency Visits",
    x = "Number of Emergency Visits",
    y = "Number of Encounters"
  )
## result: right-skewed (positively skewed) distribution 

                                        ########### Exploratory Data analysis ############# 

# Determining if patients with more previous inpatient visits have a higher 30-day readmission rate?
inpatient_readmission <- diabetic_clean_data %>%
  group_by(number_inpatient) %>%
  summarise(
    total_encounters = n(),
    readmitted_30 = sum(readmitted == "<30", na.rm = TRUE),
    readmission_pct = (readmitted_30 / total_encounters) * 100
  ) %>%
  arrange(number_inpatient)

inpatient_readmission

print(inpatient_readmission, n = Inf)
## Patients with zero previous inpatient visits: 8.59% readmission rate.
## Patients with one previous inpatient visit: 13.3%.
## Patients with four previous inpatient visits: 24.1%.
## Patients with eight previous inpatient visits: 46.2%.

## Visualizing the above results
ggplot(inpatient_readmission, aes(x = number_inpatient, y = readmission_pct)) + geom_col() +
  labs(
  title = "30-Day Readmission Rate by Number of Previous Inpatient Visits",
  x = "Number of Previous Inpatient Visits",
  y = "30-Day Readmission Rate (%)"
)
## A higher number of previous inpatient visits was associated with higher observed 30-day readmission rates. However, this analysis does not establish the reasons behind this association. Further investigation incorporating clinical and patient-level factors would be needed to explore potential explanations.

# Determining if patients with more emergency  visits have a higher 30-day readmission rate?
emergency_readmission <- diabetic_clean_data %>%
  group_by(number_emergency) %>%
  summarise(
    total_encounters = n(),
    readmitted_30 = sum(readmitted == "<30", na.rm = TRUE),
    readmission_pct = (readmitted_30 / total_encounters) * 100
  ) %>%
  arrange(number_emergency)

emergency_readmission

print(emergency_readmission, n = Inf)
## 0 Previous emergency visits: 10.7%
## 1 Previous visit: 14.7%
## 2 previous visits: 18.8%
## 3 previous visits: 20.8%
## 4 previous visits: 30.9%

## Visualizing the above results
ggplot(emergency_readmission, aes(x = number_emergency, y = readmission_pct)) + geom_col() +
  labs(
    title = "30-Day Readmission Rate by Number of Emergency Visits",
    x = "Number of Previous Emergency Visits",
    y = "30-Day Readmission Rate (%)"
  )

# Determining if patients with more outpatient visits have a higher 30-day readmission rate?
outpatient_readmission <- diabetic_clean_data %>%
  group_by(number_outpatient) %>%
  summarise(
    total_encounters = n(),
    readmitted_30 = sum(readmitted == "<30", na.rm = TRUE),
    readmission_pct = (readmitted_30 / total_encounters) * 100
  ) %>%
  arrange(number_outpatient)

outpatient_readmission

print(outpatient_readmission, n = Inf)
## The sample sizes become very small as outpatient visits increase.

## Visualizing the above results
ggplot(outpatient_readmission, aes(x = number_outpatient, y = readmission_pct)) + geom_col() +
  labs(
    title = "30-Day Readmission Rate by Number of Outpatient Visits",
    x = "Number of Previous Outpatient Visits",
    y = "30-Day Readmission Rate (%)"
  )

# Determining if patients with higher number of diagnoses have a higher 30-day readmission rate?
diagnoses_readmission <- diabetic_clean_data %>%
  group_by(number_diagnoses) %>%
  summarise(
    total_encounters = n(),
    readmitted_30 = sum(readmitted == "<30", na.rm = TRUE),
    readmission_pct = (readmitted_30 / total_encounters) * 100
  ) %>%
  arrange(number_diagnoses)

diagnoses_readmission

print(diagnoses_readmission, n = Inf)
## 1 diagnosis: 5.94%
## 5 diagnoses: 9.21%
## 7 diagnoses: 10.9%
## 9 diagnoses: 12.8%

## Visualizing the above results
ggplot(diagnoses_readmission, aes(x = number_diagnoses, y = readmission_pct)) + geom_col() +
  labs(
    title = "30-Day Readmission Rate by Number of Diagnoses",
    x = "Number of Diagnoses",
    y = "30-Day Readmission Rate (%)"
  )

#### Interpretation:
## Patients with more previous inpatient visits generally had higher readmission rates.
## Patients with more previous emergency visits generally had higher readmission rates.
## There was no consistent upward trend, but as the sample sizes become very small as outpatient visits increase.
## The observed 30-day readmission rate generally increased between 1 and 9 recorded diagnoses.



# Analyzing 30-day readmission rates across the 20 most frequently recorded Primary diagnosis codes.

primary_diagnosis_readmission <- diabetic_clean_data %>%
  filter(diag_1 != "?") %>%
  group_by(diag_1) %>%
  summarise(
    total_encounters = n(),
    readmitted_30 = sum(readmitted == "<30", na.rm = TRUE),
    readmission_pct = (readmitted_30 / total_encounters) * 100
  ) %>%
  arrange(desc(total_encounters))

primary_diagnosis_readmission

print(primary_diagnosis_readmission, n = 15)

## picking out the top 20 frequently recorded diagnosis codes 
top_20_diagnoses_1 <- primary_diagnosis_readmission %>%
  slice_head(n = 20)

top_20_diagnoses_1

## Visualizing the above results
ggplot(top_20_diagnoses_1, aes(x = reorder(diag_1, readmission_pct), y = readmission_pct)) + 
  geom_col() + 
  scale_y_continuous(expand = expansion(mult = c(0, 0.15))) +
  coord_flip() + geom_text(
    aes(label = paste0(round(readmission_pct, 1), "%")),
    hjust = -0.2,
    size = 3.5
  ) +
  labs(title = "30-Day Readmission Rate by Top 20 Primary Diagnosis Codes",
       x = "Primary Diagnosis Codes",
       y = "30-Day Readmission Rate (%)") + 
  theme(
    plot.title = element_text(size = 12, face = "bold")
  )

# Analyzing 30-day readmission rates across the 20 most frequently recorded Secondary diagnosis codes.

secondary_diagnosis_readmission <- diabetic_clean_data %>%
  filter(diag_2 != "?") %>%
  group_by(diag_2) %>%
  summarise(
    total_encounters = n(),
    readmitted_30 = sum(readmitted == "<30", na.rm = TRUE),
    readmission_pct = (readmitted_30 / total_encounters) * 100
  ) %>%
  arrange(desc(total_encounters))

secondary_diagnosis_readmission

print(secondary_diagnosis_readmission, n = 15)

## picking out the top 20 frequently recorded diagnosis codes 
top_20_diagnoses_2 <- secondary_diagnosis_readmission %>%
  slice_head(n = 20)

top_20_diagnoses_2

## Visualizing the above results
ggplot(top_20_diagnoses_2, aes(x = reorder(diag_2, readmission_pct), y = readmission_pct)) + 
  geom_col() + 
  scale_y_continuous(expand = expansion(mult = c(0, 0.15))) +
  coord_flip() + geom_text(
    aes(label = paste0(round(readmission_pct, 1), "%")),
    hjust = -0.2,
    size = 3.5
  ) +
  labs(title = "30-Day Readmission Rate by Top 20 Secondary Diagnosis Codes",
       x = "Secondary Diagnosis Codes",
       y = "30-Day Readmission Rate (%)") + 
  theme(
    plot.title = element_text(size = 12, face = "bold")
  )

# Analyzing 30-day readmission rates across the 20 most frequently recorded Additional diagnosis codes.

additional_diagnosis_readmission <- diabetic_clean_data %>%
  filter(diag_3 != "?") %>%
  group_by(diag_3) %>%
  summarise(
    total_encounters = n(),
    readmitted_30 = sum(readmitted == "<30", na.rm = TRUE),
    readmission_pct = (readmitted_30 / total_encounters) * 100
  ) %>%
  arrange(desc(total_encounters))

additional_diagnosis_readmission

print(additional_diagnosis_readmission, n = 15)

## picking out the top 20 frequently recorded  diagnosis codes 
top_20_diagnoses_3 <- additional_diagnosis_readmission %>%
  slice_head(n = 20)

top_20_diagnoses_3

## Visualizing the above results
ggplot(top_20_diagnoses_3, aes(x = reorder(diag_3, readmission_pct), y = readmission_pct)) + 
  geom_col() + 
  scale_y_continuous(expand = expansion(mult = c(0, 0.15))) +
  coord_flip() + geom_text(
    aes(label = paste0(round(readmission_pct, 1), "%")),
    hjust = -0.2,
    size = 3.5
  ) +
  labs(title = "30-Day Readmission Rate by Top 20 Additional Diagnosis Codes",
       x = "Additional Diagnosis Codes",
       y = "30-Day Readmission Rate (%)") +
  theme(
    plot.title = element_text(size = 12, face = "bold")
  )

# Mapping the diagnosis codes to the names for better clinical understanding

## Extract the top 20 diagnosis codes
top20_diag1 <- primary_diagnosis_readmission %>%
  slice_max(order_by = total_encounters, n = 20, with_ties = FALSE)

top20_diag1

top20_diag2 <- secondary_diagnosis_readmission %>%
  slice_max(order_by = total_encounters, n = 20, with_ties = FALSE)

top20_diag2

top20_diag3 <- additional_diagnosis_readmission %>%
  slice_max(order_by = total_encounters, n = 20, with_ties = FALSE)

top20_diag3

## Combine the codes into one list
all_diagnosis_codes <- bind_rows(
  top20_diag1 %>% select(diagnosis_code = diag_1),
  top20_diag2 %>% select(diagnosis_code = diag_2),
  top20_diag3 %>% select(diagnosis_code = diag_3)
) %>%
  distinct(diagnosis_code) %>%
  arrange(diagnosis_code)

## Inspect the result

print(all_diagnosis_codes, n = Inf)
nrow(all_diagnosis_codes)
## 35 unique ICD-9-CM codes are present across the three top-20 lists.

## Creating the ICD-9-CM diagnosis look up table:

##Diagnosis code mapping: ICD-9-CM diagnosis codes were manually mapped to their corresponding descriptions to improve clinical interpretability.
## Code 38 could not be reliably identified and was retained as unverified. The descriptions are intended to provide general clinical context.

# 1. Create the initial diagnosis lookup table
diagnosis_lookup <- tibble(
  diagnosis_code = c(
    "250", "250.01", "250.02", "250.6",
    "250.8", "272", "276", "285",
    "305", "38", "401", "403"
  ),
  
  diagnosis_name = c(
    "Diabetes mellitus",
    "Type 1 diabetes without complications",
    "Type 2 diabetes without complications, uncontrolled",
    "Diabetes with neurological manifestations",
    "Diabetes with other specified manifestations",
    "Disorders of lipid metabolism",
    "Disorders of fluid, electrolyte and acid-base balance",
    "Other and unspecified anemias",
    "Nondependent abuse of drugs",
    "Unmapped / code requires verification",
    "Essential hypertension",
    "Hypertensive renal disease"
  )
)

# 2. Verify diagnosis code 38
# Inspect records containing code 38 in any diagnosis position

diabetic_clean_data %>%
  filter(
    diag_1 == "38" |
      diag_2 == "38" |
      diag_3 == "38"
  ) %>%
  select(diag_1, diag_2, diag_3) %>%
  head(10)

# 3. Add additional diagnosis descriptions

additional_diagnoses <- tibble(
  diagnosis_code = c(
    "410", "411", "414", "424",
    "425", "427", "428", "434",
    "486", "491", "496", "584"
  ),
  
  diagnosis_name = c(
    "Acute myocardial infarction",
    "Other acute and subacute forms of ischemic heart disease",
    "Other forms of chronic ischemic heart disease",
    "Other diseases of endocardium",
    "Cardiomyopathy",
    "Cardiac dysrhythmias",
    "Heart failure",
    "Occlusion of cerebral arteries",
    "Pneumonia, organism unspecified",
    "Chronic bronchitis",
    "Chronic airway obstruction, not elsewhere classified",
    "Acute kidney failure"
  )
)

# 4. Combine diagnosis descriptions

diagnosis_lookup <- bind_rows(
  diagnosis_lookup,
  additional_diagnoses
)

# 5. Inspect the combined lookup table
print(diagnosis_lookup, n = Inf)

# Check the number of mapped diagnosis codes
nrow(diagnosis_lookup)

# 6. Add remaining diagnosis descriptions

remaining_diagnoses <- tibble(
  diagnosis_code = c(
    "585", "599", "682", "707",
    "715", "780", "786", "820",
    "996", "V45", "V57"
  ),
  
  diagnosis_name = c(
    "Chronic kidney disease",
    "Other disorders of urinary system",
    "Other cellulitis and abscess",
    "Chronic ulcer of skin",
    "Osteoarthritis and allied disorders",
    "General symptoms",
    "Symptoms involving respiratory system and other chest symptoms",
    "Fracture of neck of femur",
    "Complications peculiar to certain specified procedures",
    "Other postprocedural states",
    "Encounter for rehabilitation procedures"
  )
)

# 7. Combine all diagnosis descriptions

diagnosis_lookup <- bind_rows(
  diagnosis_lookup,
  remaining_diagnoses
)

# 8. Check the completed lookup table

print(diagnosis_lookup, n = Inf)
nrow(diagnosis_lookup)

# Check for duplicate diagnosis codes
diagnosis_lookup %>%
  count(diagnosis_code) %>%
  filter(n > 1)

# 9. Check for diagnosis codes missing from the lookup

all_diagnosis_codes %>%
  anti_join(diagnosis_lookup, by = "diagnosis_code")

diagnosis_lookup %>%
  anti_join(all_diagnosis_codes, by = "diagnosis_code")

# 10. Join the descriptions to your three top-20 tables

## Primary diagnosis
top20_diag1_named <- top20_diag1 %>%
  left_join(diagnosis_lookup, by = c("diag_1" = "diagnosis_code"))

top20_diag1_named

## Secondary diagnosis
top20_diag2_named <- top20_diag2 %>%
  left_join(diagnosis_lookup, by = c("diag_2" = "diagnosis_code"))

top20_diag2_named

## Additional diagnosis
top20_diag3_named <- top20_diag3 %>%
  left_join(diagnosis_lookup, by = c("diag_3" = "diagnosis_code"))

top20_diag3_named

                                                                ########### End ############# 


                                                ########### Exporting data for Power BI #############


write_csv(
  diabetic_clean_data,
  "C:/Users/lenov/OneDrive/Desktop/personal projects/Patient_Readmission_Analysis/powerbi_data/diabetic_clean_data.csv"
)

##### Export the healthcare utilisation summaries
## Inpatient
write_csv(
  inpatient_readmission,
  "C:/Users/lenov/OneDrive/Desktop/personal projects/Patient_Readmission_Analysis/powerbi_data/inpatient_readmission.csv"
)

## Emergency 
write_csv(
  emergency_readmission,
  "C:/Users/lenov/OneDrive/Desktop/personal projects/Patient_Readmission_Analysis/powerbi_data/emergency_readmission.csv"
)

## Outpatient
write_csv(
  outpatient_readmission,
  "C:/Users/lenov/OneDrive/Desktop/personal projects/Patient_Readmission_Analysis/powerbi_data/outpatient_readmission.csv"
)


##### Export diagnosis analysis

write_csv(
  diagnoses_readmission,
  "C:/Users/lenov/OneDrive/Desktop/personal projects/Patient_Readmission_Analysis/powerbi_data/diagnoses_readmission.csv"
)

# top 20 primary
write_csv(
  top20_diag1_named,
  "C:/Users/lenov/OneDrive/Desktop/personal projects/Patient_Readmission_Analysis/powerbi_data/top20_primary_diagnoses.csv"
)

## top 20 secondary
write_csv(
  top20_diag2_named,
  "C:/Users/lenov/OneDrive/Desktop/personal projects/Patient_Readmission_Analysis/powerbi_data/top20_secondary_diagnoses.csv"
)

## top 20 additional
write_csv(
  top20_diag3_named,
  "C:/Users/lenov/OneDrive/Desktop/personal projects/Patient_Readmission_Analysis/powerbi_data/top20_additional_diagnoses.csv"
)
