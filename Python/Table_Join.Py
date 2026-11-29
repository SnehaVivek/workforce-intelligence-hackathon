# Joining the two wooksheet and creating separate workbook
# Dataset-1 and Dataset-2 into Joined Data

import pandas as pd
import os

# Load the Excel workbook
file_path = "Dataset Upgrad Hackathon.xlsx"

df1 = pd.read_excel("C:/Users/HP/Downloads/UpGrad Hackathon Project/Dataset/Dataset Upgrad Hackathon.xlsx", sheet_name="Dataset-1")
df2 = pd.read_excel("C:/Users/HP/Downloads/UpGrad Hackathon Project/Dataset/Dataset Upgrad Hackathon.xlsx", sheet_name="Dataset-2")

# Display dataset information
print("Dataset 1:", df1.shape)
print("Dataset 2:", df2.shape)

# Identify common columns
common_columns = set(df1.columns).intersection(set(df2.columns))

print("\nCommon columns:")
print(common_columns)

# Rename Dataset-2 ID column
# Uploaded workbook has enrollee_id, not employee_id
if "enrollee_id" in df2.columns:
    df2.rename(columns={"enrollee_id": "employee_id"}, inplace=True)

# Check employee identifiers
print("\nDataset 1 EmployeeNumber:")
print(df1["EmployeeNumber"].head())

print("\nDataset 2 employee_id:")
print(df2["employee_id"].head())

# Remove duplicate records
df1 = df1.drop_duplicates()
df2 = df2.drop_duplicates()

# Check duplicate IDs
print("\nDuplicate IDs in Dataset 1:",
      df1["EmployeeNumber"].duplicated().sum())

print("Duplicate IDs in Dataset 2:",
      df2["employee_id"].duplicated().sum())

# Perform LEFT JOIN (VLOOKUP-style)
joined_df = pd.merge(
    df1,
    df2,
    left_on="EmployeeNumber",
    right_on="employee_id",
    how="left",
    validate="one_to_one"
)

# Remove duplicate ID column
joined_df.drop(columns=["employee_id"], inplace=True)
joined_df.drop(columns=["enrolled_university"], inplace=True)

# Create Dataset folder
os.makedirs("dataset", exist_ok=True)

# Export separate joined workbook
output_path = os.path.join("dataset", "Joined Data.xlsx")

joined_df.to_excel(output_path, index=False, engine="openpyxl")

# Display the rows and columns
print("\nJoined workbook exported successfully!")
print("Total rows:", joined_df.shape[0])
print("Total columns:", joined_df.shape[1])

# Workbook is saved at Dataset Folder
print("Saved at:", output_path)
