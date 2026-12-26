-- Raw data inspection

CREATE TABLE diabetic_raw_data(
	encounter_id TEXT,
    patient_nbr TEXT,
    race TEXT,
    gender TEXT,
    age TEXT,
    weight TEXT,
    admission_type_id TEXT,
    discharge_disposition_id TEXT,
    admission_source_id TEXT,
    time_in_hospital TEXT,
    payer_code TEXT,
    medical_specialty TEXT,
    num_lab_procedures TEXT,
    num_procedures TEXT,
    num_medications TEXT,
    number_outpatient TEXT,
    number_emergency TEXT,
    number_inpatient TEXT,
    diag_1 TEXT,
    diag_2 TEXT,
    diag_3 TEXT,
    number_diagnoses TEXT,
    max_glu_serum TEXT,
    A1Cresult TEXT,
    metformin TEXT,
    repaglinide TEXT,
    nateglinide TEXT,
    chlorpropamide TEXT,
    glimepiride TEXT,
    acetohexamide TEXT,
    glipizide TEXT,
    glyburide TEXT,
    tolbutamide TEXT,
    pioglitazone TEXT,
    rosiglitazone TEXT,
    acarbose TEXT,
    miglitol TEXT,
    troglitazone TEXT,
    tolazamide TEXT,
    examide TEXT,
    citoglipton TEXT,
    insulin TEXT,
    "glyburide-metformin" TEXT,
    "glipizide-metformin" TEXT,
    "glimepiride-pioglitazone" TEXT,
    "metformin-rosiglitazone" TEXT,
    "metformin-pioglitazone" TEXT,
    "change" TEXT,
    diabetesMed TEXT,
    readmitted TEXT
);

SELECT *
FROM diabetic_raw_data;

-- Investigating total encounters, unique encounters and unique patient IDs

SELECT COUNT (*) AS total_records,
	COUNT (DISTINCT encounter_id) AS unique_entries,
	COUNT(DISTINCT patient_nbr) AS unique_patients     -- There are 101,766 encounters but only 71,518 unique patients.
FROM diabetic_raw_data;

-- Investigating the readmission column

SELECT COUNT(readmitted) AS total_encounters, readmitted
FROM diabetic_raw_data
GROUP BY readmitted
ORDER BY total_encounters DESC;

-- Calculating the 30 day admission rate

SELECT COUNT(*) AS total_records,
	   COUNT(*) FILTER (WHERE readmitted = '<30') AS readmitted_within_30d,
	   ROUND(COUNT(*) FILTER (WHERE readmitted = '<30') * 100.0 / COUNT(*), 2) AS readmission_rate
FROM diabetic_raw_data;

-- Repeated patient encounters - patient-level list

SELECT COUNT(*) AS encounter_count, patient_nbr
FROM diabetic_raw_data
GROUP BY patient_nbr
HAVING COUNT(DISTINCT encounter_id) > 1
ORDER BY encounter_count DESC;

-- Total number of repeat patients

SELECT COUNT(*) AS total_repeat_patient
FROM(
	SELECT  patient_nbr
	FROM diabetic_raw_data
	GROUP BY patient_nbr
	HAVING COUNT(DISTINCT encounter_id) > 1
) AS repeat_patients;

-- Exploring admission types

SELECT admission_type_id, COUNT(*) AS total_encounters
FROM diabetic_raw_data
GROUP BY admission_type_id
ORDER BY total_encounters DESC;

-- Importing the ids table 

-- Admission type mapping
CREATE TABLE admission_type_mapping (
	admission_type_id INTEGER,
	admission_type_description TEXT
);

SELECT *
FROM admission_type_mapping;

-- Discharge mapping
CREATE TABLE discharge_mapping (
	discharge_disposition_id INTEGER,
	discharge_disposition_description TEXT
);

SELECT *
FROM discharge_mapping;

-- Admission source mapping
CREATE TABLE admission_source_mapping(
	admission_source_id INTEGER,
	admission_source_description TEXT
);

SELECT *
FROM admission_source_mapping;

-- Joining the tables

-- Admission type table
SELECT DISTINCT d.admission_type_id, atm.admission_type_description 
FROM diabetic_raw_data AS d
LEFT JOIN admission_type_mapping AS atm
ON d.admission_type_id::INTEGER = atm.admission_type_id::INTEGER;

-- Identifying unmatched records after a join

SELECT DISTINCT d.admission_type_id, atm.admission_type_description 
FROM diabetic_raw_data AS d
LEFT JOIN admission_type_mapping AS atm
ON d.admission_type_id::INTEGER = atm.admission_type_id::INTEGER
WHERE atm.admission_type_id IS NULL
	OR atm.admission_type_description IS NULL;

-- Discharge table
SELECT DISTINCT d.discharge_disposition_id, dm.discharge_disposition_description
FROM diabetic_raw_data AS D
LEFT JOIN discharge_mapping AS dm
ON d.discharge_disposition_id::INTEGER =  dm.discharge_disposition_id::INTEGER;

-- Identifying unmatched records after a join

SELECT DISTINCT d.discharge_disposition_id, dm.discharge_disposition_description
FROM diabetic_raw_data AS D
LEFT JOIN discharge_mapping AS dm
ON d.discharge_disposition_id::INTEGER =  dm.discharge_disposition_id::INTEGER
WHERE dm.discharge_disposition_id IS NULL 
  OR dm.discharge_disposition_description IS NULL;

-- Admission source table
SELECT DISTINCT d.admission_source_id, asm.admission_source_description
FROM diabetic_raw_data AS d
LEFT JOIN admission_source_mapping AS asm
ON d.admission_source_id::INTEGER = asm.admission_source_id::INTEGER;

-- Identifying unmatched records after a join

SELECT DISTINCT d.admission_source_id, asm.admission_source_description
FROM diabetic_raw_data AS d
LEFT JOIN admission_source_mapping AS asm
ON d.admission_source_id::INTEGER = asm.admission_source_id::INTEGER
WHERE asm.admission_source_id IS NULL
	OR asm.admission_source_description IS NULL;

-- Data inspection - searching for unknown/? values

SELECT COUNT(*) FILTER(WHERE race = '?') AS unknown_race, 
	   COUNT(*) FILTER(WHERE weight = '?') AS unknown_weight,
	   COUNT(*) FILTER(WHERE payer_code = '?') AS unknown_payer ,
	   COUNT(*) FILTER(WHERE medical_specialty = '?') AS unknown_med_specialty
FROM diabetic_raw_data;

--Age column

SELECT age, COUNT(age) AS encounters
FROM diabetic_raw_data
GROUP BY age
ORDER BY age;

SELECT age
FROM diabetic_raw_data
WHERE age = '?';

-- Gender column

SELECT gender, COUNT(gender) AS encounters
FROM diabetic_raw_data
GROUP BY gender;

SELECT gender
FROM diabetic_raw_data
WHERE gender = '?';

-- Weight column

SELECT weight, COUNT(weight) AS encounters
FROM diabetic_raw_data
GROUP BY weight;

-- Payer code

SELECT payer_code, COUNT(payer_code) AS encounters
FROM diabetic_raw_data
GROUP BY payer_code
ORDER BY encounters DESC;

-- Medical Specialty

SELECT medical_specialty, COUNT(medical_specialty) AS encounters
FROM diabetic_raw_data
GROUP BY medical_specialty
ORDER BY encounters DESC;

-- diabetesMed

SELECT diabetesMed, COUNT(diabetesMed) AS encounters
FROM diabetic_raw_data
GROUP BY diabetesMed
ORDER BY encounters DESC;

-- readmitted

SELECT readmitted, COUNT(readmitted) AS encounters
FROM diabetic_raw_data
GROUP BY readmitted
ORDER BY encounters DESC;

--Medications

SELECT 'metformin' AS medication, metformin AS doses, COUNT(metformin)
FROM diabetic_raw_data
GROUP BY metformin

UNION ALL

SELECT 'insulin' AS medication, insulin AS doses, COUNT(insulin)
FROM diabetic_raw_data
GROUP BY insulin

UNION ALL

SELECT 'glipizide' AS medication, glipizide AS doses, COUNT(glipizide)
FROM diabetic_raw_data
GROUP BY glipizide

UNION ALL

SELECT 'repaglinide' AS medication, repaglinide AS doses, COUNT(repaglinide)
FROM diabetic_raw_data
GROUP BY repaglinide

UNION ALL

SELECT 'nateglinide' AS medication, nateglinide AS doses, COUNT(nateglinide)
FROM diabetic_raw_data
GROUP BY nateglinide

UNION ALL

SELECT 'chlorpropamide' AS medication, chlorpropamide AS doses, COUNT(chlorpropamide)
FROM diabetic_raw_data
GROUP BY chlorpropamide

UNION ALL

SELECT 'glimepiride' AS medication, glimepiride AS doses, COUNT(glimepiride)
FROM diabetic_raw_data
GROUP BY glimepiride

UNION ALL

SELECT 'acetohexamide' AS medication, acetohexamide AS doses, COUNT(acetohexamide)
FROM diabetic_raw_data
GROUP BY acetohexamide

UNION ALL

SELECT 'glyburide' AS medication, glyburide AS doses, COUNT(glyburide)
FROM diabetic_raw_data
GROUP BY glyburide

UNION ALL

SELECT 'tolbutamide' AS medication, tolbutamide AS doses, COUNT(tolbutamide)
FROM diabetic_raw_data
GROUP BY tolbutamide

UNION ALL

SELECT 'pioglitazone' AS medication, pioglitazone AS doses, COUNT(pioglitazone)
FROM diabetic_raw_data
GROUP BY pioglitazone

UNION ALL

SELECT 'rosiglitazone' AS medication, rosiglitazone AS doses, COUNT(rosiglitazone)
FROM diabetic_raw_data
GROUP BY rosiglitazone

UNION ALL

SELECT 'acarbose' AS medication, acarbose AS doses, COUNT(acarbose)
FROM diabetic_raw_data
GROUP BY acarbose

UNION ALL

SELECT 'miglitol' AS medication, miglitol AS doses, COUNT(miglitol)
FROM diabetic_raw_data
GROUP BY miglitol

UNION ALL

SELECT 'troglitazone' AS medication, troglitazone AS doses, COUNT(troglitazone)
FROM diabetic_raw_data
GROUP BY troglitazone

UNION ALL

SELECT 'tolazamide' AS medication, tolazamide AS doses, COUNT(tolazamide)
FROM diabetic_raw_data
GROUP BY tolazamide

UNION ALL

SELECT 'examide' AS medication, examide AS doses, COUNT(examide)
FROM diabetic_raw_data
GROUP BY examide

UNION ALL

SELECT 'citoglipton' AS medication, citoglipton AS doses, COUNT(citoglipton)
FROM diabetic_raw_data
GROUP BY citoglipton

UNION ALL

SELECT 'glyburide-metformin' AS medication, "glyburide-metformin" AS doses, COUNT("glyburide-metformin")
FROM diabetic_raw_data
GROUP BY "glyburide-metformin"

UNION ALL

SELECT 'glipizide-metformin' AS medication, "glipizide-metformin" AS doses, COUNT("glipizide-metformin")
FROM diabetic_raw_data
GROUP BY "glipizide-metformin"

UNION ALL

SELECT 'glimepiride-pioglitazone' AS medication, "glimepiride-pioglitazone" AS doses, COUNT("glimepiride-pioglitazone")
FROM diabetic_raw_data
GROUP BY "glimepiride-pioglitazone"

UNION ALL

SELECT 'metformin-rosiglitazone' AS medication, "metformin-rosiglitazone" AS doses, COUNT("metformin-rosiglitazone")
FROM diabetic_raw_data
GROUP BY "metformin-rosiglitazone"

UNION ALL

SELECT 'metformin-pioglitazone' AS medication, "metformin-pioglitazone" AS doses, COUNT("metformin-pioglitazone")
FROM diabetic_raw_data
GROUP BY "metformin-pioglitazone"
ORDER BY medication;

-- Change

SELECT change, COUNT(change) AS encounters
FROM diabetic_raw_data
GROUP BY change
ORDER BY encounters DESC;

-- Checking the consistency between Change and DiabetesMed

SELECT change, diabetesMed, COUNT(*) AS total_encounters
FROM diabetic_raw_data
GROUP BY change, diabetesMed;        -- No logical inconsistencies were identified in these combinations.

-- Diagnosis 

-- diagnosis_1
SELECT diag_1, COUNT(diag_1) AS encounters
FROM diabetic_raw_data
GROUP BY diag_1
ORDER BY encounters DESC;


SELECT diag_1, COUNT(*)
FROM diabetic_raw_data
WHERE diag_1 = '?' 
GROUP BY diag_1;

-- diagnosis_2

SELECT diag_2, COUNT(diag_2) AS encounters
FROM diabetic_raw_data
GROUP BY diag_2
ORDER BY encounters DESC;

SELECT diag_2, COUNT(*)
FROM diabetic_raw_data
WHERE diag_2 = '?' 
GROUP BY diag_2;

-- diagnosis_3

SELECT diag_3, COUNT(diag_3) AS encounters
FROM diabetic_raw_data
GROUP BY diag_3
ORDER BY encounters DESC;

SELECT diag_3, COUNT(*)
FROM diabetic_raw_data
WHERE diag_3 = '?' 
GROUP BY diag_3;
-- diagnosis codes are categorical identifiers and should be preserved as TEXT

-- Hospital stay duration

SELECT 
	MIN(time_in_hospital::INTEGER) AS min_time_of_stay, 
	MAX(time_in_hospital::INTEGER) AS max_time_of_stay,
	ROUND(AVG(time_in_hospital::INTEGER), 2) AS avg_time_of_stay
FROM diabetic_raw_data;

SELECT time_in_hospital, COUNT(*)
FROM diabetic_raw_data
WHERE time_in_hospital = '?'
	OR time_in_hospital IS NULL
	OR time_in_hospital::INTEGER > 14
	OR time_in_hospital::INTEGER < 1
GROUP BY time_in_hospital;

-- Resource utilisation

-- Laboratory procedures
SELECT 
	MIN(num_lab_procedures::INTEGER),
	MAX(num_lab_procedures::INTEGER),
	ROUND(AVG(num_lab_procedures::INTEGER), 2)
FROM diabetic_raw_data;

SELECT num_lab_procedures, COUNT(*)
FROM diabetic_raw_data
WHERE num_lab_procedures = '?'
GROUP BY num_lab_procedures;

-- Non-laboratory procedures
SELECT 
	MIN(num_procedures::INTEGER),
	MAX(num_procedures::INTEGER),
	ROUND(AVG(num_procedures::INTEGER), 2)
FROM diabetic_raw_data;

SELECT num_procedures, COUNT(*)
FROM diabetic_raw_data
WHERE num_procedures = '?'
GROUP BY num_procedures;

-- Medications
SELECT 
	MIN(num_medications::INTEGER),
	MAX(num_medications::INTEGER),
	ROUND(AVG(num_medications::INTEGER), 2)
FROM diabetic_raw_data;

SELECT num_medications, COUNT(*)
FROM diabetic_raw_data
WHERE num_medications = '?'
GROUP BY num_medications;

-- Recorded Diagnoses
SELECT 
	MIN(number_diagnoses::INTEGER),
	MAX(number_diagnoses::INTEGER),
	ROUND(AVG(number_diagnoses::INTEGER), 2)
FROM diabetic_raw_data;

SELECT number_diagnoses, COUNT(*)
FROM diabetic_raw_data
WHERE number_diagnoses = '?'
GROUP BY number_diagnoses;

-- Admission and Discharge patterns

-- Discharge dispositon: matters when defining who is eligible for readmission.
SELECT d.discharge_disposition_id, dm.discharge_disposition_description, COUNT(*) AS encounters
FROM diabetic_raw_data AS D
LEFT JOIN discharge_mapping AS dm
ON d.discharge_disposition_id::INTEGER =  dm.discharge_disposition_id::INTEGER
GROUP BY d.discharge_disposition_id, dm.discharge_disposition_description
ORDER BY encounters DESC;

SELECT 
	d.discharge_disposition_id, 
	dm.discharge_disposition_description, 
	COUNT(*) AS encounters,
	ROUND(COUNT(*) FILTER(WHERE d.readmitted = '<30') * 100.0 / COUNT(*), 2) AS readmission_30d_rate
FROM diabetic_raw_data AS D                                        
LEFT JOIN discharge_mapping AS dm
ON d.discharge_disposition_id::INTEGER =  dm.discharge_disposition_id::INTEGER
GROUP BY d.discharge_disposition_id, dm.discharge_disposition_description
ORDER BY readmission_30d_rate DESC;
 -- There were few patients who were expired or hospised 

-- Patients who were hospices/expired (thus we need to recorrect our encounter baseline by finding the percentage of readmissions without these IDs)
SELECT 
	d.discharge_disposition_id, 
	dm.discharge_disposition_description, 
	COUNT(*) AS encounters,
	ROUND(COUNT(*) FILTER(WHERE d.readmitted = '<30') * 100.0 / COUNT(*), 2) AS readmission_30d_rate
FROM diabetic_raw_data AS D
LEFT JOIN discharge_mapping AS dm
ON d.discharge_disposition_id::INTEGER =  dm.discharge_disposition_id::INTEGER
WHERE d.discharge_disposition_id::INTEGER IN (11, 13, 14, 19, 20)
GROUP BY d.discharge_disposition_id, dm.discharge_disposition_description
ORDER BY readmission_30d_rate DESC;

-- Readmission percentage by discharge disposition among eligible encounters (where the hospised/expired patients are excluded)
SELECT 
	d.discharge_disposition_id, 
	dm.discharge_disposition_description, 
	COUNT(*) AS encounters,
	ROUND(COUNT(*) FILTER(WHERE d.readmitted = '<30') * 100.0 / COUNT(*), 2) AS readmission_30d_rate
FROM diabetic_raw_data AS D
LEFT JOIN discharge_mapping AS dm
ON d.discharge_disposition_id::INTEGER =  dm.discharge_disposition_id::INTEGER
WHERE d.discharge_disposition_id::INTEGER NOT IN (11, 13, 14, 19, 20)
GROUP BY d.discharge_disposition_id, dm.discharge_disposition_description
ORDER BY readmission_30d_rate DESC;

-- Revised Denominator Calculation
SELECT  
	COUNT(*) AS encounters,
	COUNT(*) FILTER(WHERE d.readmitted = '<30') AS readmissions_30d,
	ROUND(COUNT(*) FILTER(WHERE d.readmitted = '<30') * 100.0 / COUNT(*), 2) AS readmission_30d_rate
FROM diabetic_raw_data AS D
WHERE d.discharge_disposition_id::INTEGER NOT IN (11, 13, 14, 19, 20);

-- Admission Source
SELECT d.admission_source_id, asm.admission_source_description, COUNT(*) AS encounters
FROM diabetic_raw_data AS d
LEFT JOIN admission_source_mapping AS asm
ON d.admission_source_id::INTEGER = asm.admission_source_id::INTEGER
WHERE d.discharge_disposition_id::INTEGER NOT IN (11, 13, 14, 19, 20)
GROUP BY d.admission_source_id, asm.admission_source_description
ORDER BY encounters DESC;

-- Calculating readmission percentage
SELECT d.admission_source_id, 
	   asm.admission_source_description,  
	   COUNT(*) AS encounters, 
	   ROUND(COUNT(*) FILTER(WHERE d.readmitted = '<30') * 100.0 / COUNT(*), 2) AS readmission_30d_percentage 
FROM diabetic_raw_data AS d
LEFT JOIN admission_source_mapping AS asm
ON d.admission_source_id::INTEGER = asm.admission_source_id::INTEGER
WHERE d.discharge_disposition_id::INTEGER NOT IN (11, 13, 14, 19, 20)
GROUP BY d.admission_source_id, asm.admission_source_description
ORDER BY readmission_30d_percentage DESC;

-- Admission type mapping
SELECT d.admission_type_id, atm.admission_type_description, COUNT(*) AS encounters 
FROM diabetic_raw_data AS d
LEFT JOIN admission_type_mapping AS atm
ON d.admission_type_id::INTEGER = atm.admission_type_id::INTEGER
GROUP BY d.admission_type_id, atm.admission_type_description;

SELECT d.admission_type_id, 
	   atm.admission_type_description, 
	   COUNT(*) AS encounters,
	   COUNT(*) FILTER(WHERE d.readmitted = '<30') AS readmissions_30d,
	   ROUND(COUNT(*) FILTER(WHERE d.readmitted = '<30') * 100.0 / COUNT(*), 2) AS readmissions_30d_rate
FROM diabetic_raw_data AS d
LEFT JOIN admission_type_mapping AS atm
ON d.admission_type_id::INTEGER = atm.admission_type_id::INTEGER
WHERE d.discharge_disposition_id::INTEGER NOT IN (11, 13, 14, 19, 20)
GROUP BY d.admission_type_id, atm.admission_type_description;

-- Patient level analysis

-- Counting unique patients amongst eligible encounters
-- grouping all eligible encounters belonging to the same patient.
SELECT d.patient_nbr, COUNT(*) AS encounters
FROM diabetic_raw_data AS d
WHERE d.discharge_disposition_id::INTEGER NOT IN (11, 13, 14, 19, 20)
GROUP BY d.patient_nbr;

-- Counting distinct patients having at least two eligible encounters.
SELECT d.patient_nbr, COUNT(*) AS encounters
FROM diabetic_raw_data AS d
WHERE d.discharge_disposition_id::INTEGER NOT IN (11, 13, 14, 19, 20)
GROUP BY d.patient_nbr
HAVING COUNT(*) >= 2;

-- Total number of unique patients with atleast 1 eligible encounter
SELECT COUNT(DISTINCT patient_nbr)
FROM(
SELECT d.patient_nbr, COUNT(*) AS encounters
FROM diabetic_raw_data AS d
WHERE d.discharge_disposition_id::INTEGER NOT IN (11, 13, 14, 19, 20)
GROUP BY d.patient_nbr
) AS patient_counts;
-- Therefore 69990 patients had 1 or more eligible encounter

-- Total number of patients with exactly 1 eligible encounter
SELECT COUNT(*)
FROM(
SELECT d.patient_nbr, COUNT(*) AS encounters
FROM diabetic_raw_data AS d
WHERE d.discharge_disposition_id::INTEGER NOT IN (11, 13, 14, 19, 20)
GROUP BY d.patient_nbr
HAVING COUNT(*) = 1
) AS patient_counts;
-- Therefore 53649 patients had exactly 1 encounter

-- Total number of patients with multiple eligible encounters
SELECT COUNT(*)
FROM(
SELECT d.patient_nbr, COUNT(*) AS encounters
FROM diabetic_raw_data AS d
WHERE d.discharge_disposition_id::INTEGER NOT IN (11, 13, 14, 19, 20)
GROUP BY d.patient_nbr
HAVING COUNT(*) >= 2
) AS patient_counts;
-- Therefore 16341 patients had multiple (2 or more) eligible encounters

-- Understanding the relationship between repeat encounters and readmission

SELECT patient_nbr, encounter_id, readmitted, COUNT(*) OVER (PARTITION BY patient_nbr) AS total_encounters,
	CASE 
		WHEN COUNT(*) OVER (PARTITION BY patient_nbr) = 1 THEN 'Single'
		ELSE 'Multiple'
		END AS patient_group
FROM diabetic_raw_data
WHERE discharge_disposition_id::INTEGER NOT IN (11,13,14,19,20);

-- Do patients with multiple encounters have a different percentage of encounters labelled <30 compared with patients with a single encounter?

SELECT 	
	patient_group, 
	COUNT(DISTINCT patient_nbr) AS total_patients, 
	COUNT(*) AS total_encounters, 
	COUNT(*) FILTER(WHERE readmitted = '<30') readmitted_under_30,
	ROUND(COUNT(*) FILTER(WHERE readmitted = '<30') * 100.0 / COUNT(*), 2) AS readmission_percentage
FROM (
	SELECT patient_nbr, encounter_id, readmitted, COUNT(*) OVER (PARTITION BY patient_nbr) AS total_encounters,
		CASE 
			WHEN COUNT(*) OVER (PARTITION BY patient_nbr) = 1 THEN 'Single'
			ELSE 'Multiple'
			END AS patient_group
	FROM diabetic_raw_data
	WHERE discharge_disposition_id::INTEGER NOT IN (11,13,14,19,20)
) AS patient_data
GROUP BY patient_group;

/*
Patients with multiple eligible hospital encounters had a higher proportion of encounters labelled as 
readmitted within 30 days (19.76%) compared with patients having only one eligible encounter (4.26%). 
This indicates an association between repeat hospital utilisation and recorded early readmission labels, 
although it does not establish causality.
*/

/* this is the end of inspection of raw data */


-- Creating a clean table after raw data inspection

-- Here we will be excluding the hospiced/expired patients 
CREATE TABLE diabetic_clean_data AS (
	SELECT *
	FROM diabetic_raw_data
	WHERE discharge_disposition_id::INTEGER NOT IN (11,13,14,19,20)
);

-- Validating the clean table

SELECT *
FROM diabetic_clean_data
WHERE discharge_disposition_id::INTEGER IN (11,13,14,19,20);
-- there are no hospised/expired patients present in the dataset

-- Inspecting the data types
SELECT column_name, data_type
FROM INFORMATION_SCHEMA.COLUMNS
WHERE table_name = 'diabetic_clean_data';

/* In the diabetic_clean_data, data types are reatianed as TEXT and the only thing here is it is filtered with hospised/expired
patients removed from the data sets. Keeping this version of clean data intact as it is*/


-- Creating a new table with proper data types + filtered data set with no hospised/expired patients

CREATE TABLE diabetic_clean_data_v2 AS
SELECT
    encounter_id,
    patient_nbr,
    race,
    gender,
    age,
    weight,
    admission_type_id,
    discharge_disposition_id,
    admission_source_id,
    time_in_hospital::INTEGER AS time_in_hospital,
    payer_code,
    medical_specialty,
    num_lab_procedures::INTEGER AS num_lab_procedures,
    num_procedures::INTEGER AS num_procedures,
    num_medications::INTEGER AS num_medications,
    number_outpatient::INTEGER AS number_outpatient,
    number_emergency::INTEGER AS number_emergency,
    number_inpatient::INTEGER AS number_inpatient,
    diag_1,
    diag_2,
    diag_3,
    number_diagnoses::INTEGER AS number_diagnoses,
    max_glu_serum,
    A1Cresult,
    metformin,
    repaglinide,
    nateglinide,
    chlorpropamide,
    glimepiride,
    acetohexamide,
    glipizide,
    glyburide,
    tolbutamide,
    pioglitazone,
    rosiglitazone,
    acarbose,
    miglitol,
    troglitazone,
    tolazamide,
    examide,
    citoglipton,
    insulin,
    "glyburide-metformin" AS glyburide_metformin,
    "glipizide-metformin" AS glipizide_metformin,
    "glimepiride-pioglitazone" AS glimepiride_pioglitazone,
    "metformin-rosiglitazone" AS metformin_rosiglitazone,
    "metformin-pioglitazone" AS metformin_pioglitazone,
    change,
    CASE
        WHEN diabetesMed = 'Yes' THEN TRUE
        WHEN diabetesMed = 'No' THEN FALSE
    END AS diabetesMed,
    readmitted
FROM diabetic_clean_data;


-- Validate the cleaned data (v2)

SELECT * 
FROM diabetic_clean_data_v2;

-- validating date types
SELECT column_name, data_type
FROM INFORMATION_SCHEMA.COLUMNS
WHERE table_name = 'diabetic_clean_data_v2';

-- validating how many TRUE and FALSE values are in Diabetesmed after the data type was changed to BOOLEAN
SELECT diabetesmed, COUNT(*) 
FROM diabetic_clean_data_v2
GROUP BY diabetesmed;

-- validating any NULL values contained on the columns that were converted to INTEGER data type

SELECT
    COUNT(*) FILTER (WHERE time_in_hospital IS NULL) AS time_in_hospital_nulls,
    COUNT(*) FILTER (WHERE num_lab_procedures IS NULL) AS num_lab_procedures_nulls,
    COUNT(*) FILTER (WHERE num_procedures IS NULL) AS num_procedures_nulls,
    COUNT(*) FILTER (WHERE num_medications IS NULL) AS num_medications_nulls,
    COUNT(*) FILTER (WHERE number_outpatient IS NULL) AS number_outpatient_nulls,
    COUNT(*) FILTER (WHERE number_emergency IS NULL) AS number_emergency_nulls,
    COUNT(*) FILTER (WHERE number_inpatient IS NULL) AS number_inpatient_nulls,
    COUNT(*) FILTER (WHERE number_diagnoses IS NULL) AS number_diagnoses_nulls
FROM diabetic_clean_data_v2;

-- final verification if hospised/expired patients are included or not

SELECT *
FROM diabetic_clean_data_v2
WHERE discharge_disposition_id::INTEGER IN (11, 13, 14, 19, 20);

/* this is the end of creation and validation of our cleaned dataset */



-- Exploratory Data Analysis

-- Among the 99,343 eligible encounters, what percentage were readmitted within 30 days?

SELECT ROUND(COUNT(*) FILTER(WHERE readmitted = '<30') * 100.0 / COUNT(*), 2) AS readmission_percentage
FROM diabetic_clean_data_v2;

-- Investigating whether age group is associated with 30-day readmission.

SELECT
	age, 
	ROUND(COUNT(*) FILTER(WHERE readmitted = '<30') * 100.0 / COUNT(*), 2) AS readmission_percentage, 
	COUNT(*) AS total_encounters,
	COUNT(*) FILTER(WHERE readmitted = '<30') AS encounters_within_30d
FROM diabetic_clean_data_v2
GROUP BY age
ORDER BY readmission_percentage DESC;
-- The 20–30 group has the highest rate (14.31%), but only 236 readmissions.
-- The 70–80 group has a lower rate (12.06%), but the highest number of readmissions (3,054).
-- The 70–80 and 80–90 groups together account for 5,119 early readmissions.

-- Investigating whether gender is associated with 30-day readmission.

SELECT
	gender, 
	ROUND(COUNT(*) FILTER(WHERE readmitted = '<30') * 100.0 / COUNT(*), 2) AS readmission_percentage, 
	COUNT(*) AS total_encounters,
	COUNT(*) FILTER(WHERE readmitted = '<30') AS encounters_within_30d
FROM diabetic_clean_data_v2
GROUP BY gender
ORDER BY readmission_percentage DESC;
-- Female encounters have a slightly higher readmission rate than male encounters.
-- The difference is only 0.16 percentage points, which is very small.

-- Investigating whether admission type is associated with 30-day readmission.

SELECT 
	d.admission_type_id, 
	a.admission_type_description, 
	COUNT(*) AS total_encounters, 
	ROUND(COUNT(*) FILTER(WHERE d.readmitted = '<30') * 100.0 / COUNT(*), 2) AS readmission_percentage
FROM diabetic_clean_data_v2 AS d
LEFT JOIN admission_type_mapping AS a
ON d.admission_type_id::INTEGER = a.admission_type_id::INTEGER
GROUP BY d.admission_type_id, a.admission_type_description
ORDER BY readmission_percentage DESC;
-- Emergency admissions have the highest readmission rate among the major admission categories.
--  Emergency admissions also account for the largest number of encounters.
-- Elective admissions have a lower rate than emergency and urgent admissions.
-- Newborn and Trauma Center categories have very small sample sizes.

-- Investigating whether discharge disposition is associated with 30-day readmission.

SELECT 
	d.discharge_disposition_id, 
	dm.discharge_disposition_description, 
	COUNT(*) AS total_encounters, 
	ROUND(COUNT(*) FILTER(WHERE d.readmitted = '<30') * 100.0 / COUNT(*), 2) AS readmission_percentage
FROM diabetic_clean_data_v2 AS d
LEFT JOIN discharge_mapping AS dm
ON d.discharge_disposition_id::INTEGER = dm.discharge_disposition_id::INTEGER
GROUP BY d.discharge_disposition_id, dm.discharge_disposition_description
ORDER BY readmission_percentage DESC;
-- Patients discharged to SNFs have a higher readmission rate than patients discharged directly home.
-- Patients discharged with home health services also have a higher rate than those discharged home.
-- Rehabilitation and inpatient transfer categories show elevated percentages, although the underlying reasons aren't established by this analysis.

-- Investigating whether hospital stay duration is associated with 30-day readmission.

SELECT 
	time_in_hospital, 
	COUNT(*) AS total_encounters,
	COUNT(*) FILTER(WHERE readmitted = '<30') AS encounters_within_30d,
	ROUND(COUNT(*) FILTER(WHERE readmitted = '<30') * 100.0 / COUNT(*), 2) AS readmission_percentage
FROM diabetic_clean_data_v2
GROUP BY time_in_hospital
ORDER BY time_in_hospital DESC;
-- Shorter stays have lower readmission rate
-- The rates generally increase through the first 10 days
-- The pattern becomes less consistent after 10 days.

-- Investigating inpatient number is associated with 30-day readmission.

SELECT 
	number_inpatient, 
	COUNT(*) AS total_encounters,
	COUNT(*) FILTER(WHERE readmitted = '<30') AS encounters_within_30d,
	ROUND(COUNT(*) FILTER(WHERE readmitted = '<30') * 100.0 / COUNT(*), 2) AS readmission_percentage
FROM diabetic_clean_data_v2
GROUP BY number_inpatient
ORDER BY readmission_percentage DESC;
-- Patients with zero previous inpatient visits: 8.59%
-- Patients with one previous inpatient visit: 13.25%
-- Patients with four previous inpatient visits: 24.14%
-- Patients who had more previous hospitalisations tended to have higher readmission rates in this dataset.

-- Investigating if emergency visits are associated with 30-day readmission.

SELECT 
	number_emergency, 
	COUNT(*) AS total_encounters,
	COUNT(*) FILTER(WHERE readmitted = '<30') AS encounters_within_30d,
	ROUND(COUNT(*) FILTER(WHERE readmitted = '<30') * 100.0 / COUNT(*), 2) AS readmission_percentage
FROM diabetic_clean_data_v2
GROUP BY number_emergency
ORDER BY readmission_percentage DESC;
/* Patients with a history of more frequent emergency department visits generally showed higher 30-day readmission rates. 
The rate increased from 10.69% among patients with no previous emergency visits to 30.89% among those with four previous visits. 
This suggests an association between prior emergency utilisation and early readmission.
Although smaller group sizes make estimates at higher visit counts less reliable. */

-- Investigating outpatient number is associated with 30-day readmission.

SELECT 
	number_outpatient, 
	COUNT(*) AS total_encounters,
	COUNT(*) FILTER(WHERE readmitted = '<30') AS encounters_within_30d,
	ROUND(COUNT(*) FILTER(WHERE readmitted = '<30') * 100.0 / COUNT(*), 2) AS readmission_percentage
FROM diabetic_clean_data_v2
GROUP BY number_outpatient
ORDER BY readmission_percentage DESC;
-- Zero previous outpatient visits: 10.89%.
-- One previous visit: 14.21%.
-- Two previous visits: 14.08%.
-- Three previous visits: 12.52%.
-- Four previous visits: 15.41%.
-- The percentages fluctuate rather than steadily increasing.
-- This suggests that previous outpatient visits have a less clear relationship with early readmission in this dataset.

-- Investigating outpatient number is associated with 30-day readmission.

SELECT 
	number_diagnoses, 
	COUNT(*) AS total_encounters,
	COUNT(*) FILTER(WHERE readmitted = '<30') AS encounters_within_30d,
	ROUND(COUNT(*) FILTER(WHERE readmitted = '<30') * 100.0 / COUNT(*), 2) AS readmission_percentage
FROM diabetic_clean_data_v2
GROUP BY number_diagnoses
ORDER BY readmission_percentage DESC;
-- One diagnosis: 5.94%
-- Three diagnoses: 7.40%
-- Five diagnoses: 9.21%
-- Seven diagnoses:  10.92%
-- 9 diagnoses: 12.76%
-- Thus, encounters with more recorded diagnoses tended to have higher 30-day readmission rates.


