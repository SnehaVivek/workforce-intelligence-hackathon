# workforce-intelligence-hackathon
Workforce Intelligence is a hackathon project focused on analysing employee attrition, workforce demographics, compensation, satisfaction and performance using Python, SQL, Excel and Power BI. It transforms HR data into actionable insights and evidence-based recommendations to support better workforce planning and employee retention.


## Python preprocessing
Run from the repo root:

```
pip install pandas numpy openpyxl matplotlib seaborn jupyter
python Python/preprocess.py
```

- Input: Dataset/Dataset Upgrad Hackathon.xlsx (sheets Dataset-1 and Dataset-2)
- Output: Dataset/joined_cleaned.csv (main analysis file), plus employees_cleaned.csv and enrollees_cleaned.csv
- EDA: Python/01_eda.ipynb

### Cleaning steps
**Dataset-1 (employees):** no nulls or duplicates; dropped 3 constant columns (EmployeeCount, Over18, StandardHours); added attrition/overtime flags, readable labels, and age, experience and income bands.

**Dataset-2 (enrollees):** restored 172 company_size values that Excel had turned into the date 2049-10-01 (should be 10-49); filled missing company_size (622) and company_type (634) with "Unknown"; fixed the "relevent" spelling; added city ID, development and training bands.

### Joined dataset
Dataset-1 is LEFT JOINED to Dataset-2 on EmployeeNumber = enrollee_id (one-to-one). All 1,470 employees are kept, with 53 columns and no nulls.
