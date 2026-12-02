"""Clean Dataset-1 and Dataset-2, then join them (EmployeeNumber = enrollee_id). Reads Dataset/*.xlsx, writes cleaned CSVs to Dataset/."""
from pathlib import Path
import numpy as np
import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
RAW = next((ROOT / "Dataset").glob("Dataset*Upgrad*Hackathon*.xlsx"))
OUT = ROOT / "Dataset"
OUT.mkdir(parents=True, exist_ok=True)


def clean_employees(df: pd.DataFrame) -> pd.DataFrame:
    """Dataset-1: employee attrition data (1470 rows)."""
    df = df.copy()
    df.columns = df.columns.str.strip()
    df = df.drop_duplicates()

    # Constant columns carry no information
    const_cols = [c for c in df.columns if df[c].nunique() == 1]
    df = df.drop(columns=const_cols)

    # Binary flags -> 0/1
    df["AttritionFlag"] = df["Attrition"].map({"Yes": 1, "No": 0})
    df["OverTimeFlag"] = df["OverTime"].map({"Yes": 1, "No": 0})

    # Readable labels for coded columns
    df["EducationLevel"] = df["Education"].map(
        {1: "Below College", 2: "College", 3: "Bachelor", 4: "Master", 5: "Doctor"})
    sat = {1: "Low", 2: "Medium", 3: "High", 4: "Very High"}
    for c in ["EnvironmentSatisfaction", "JobSatisfaction", "JobInvolvement",
              "RelationshipSatisfaction"]:
        df[c + "Label"] = df[c].map(sat)
    df["WorkLifeBalanceLabel"] = df["WorkLifeBalance"].map(
        {1: "Bad", 2: "Good", 3: "Better", 4: "Best"})
    df["PerformanceLabel"] = df["PerformanceRating"].map(
        {1: "Low", 2: "Good", 3: "Excellent", 4: "Outstanding"})

    # Bands (used later for SQL experience-band summaries and Power BI slicers)
    df["ExperienceBand"] = pd.cut(
        df["TotalWorkingYears"], bins=[-1, 2, 5, 10, 20, np.inf],
        labels=["0-2 yrs", "3-5 yrs", "6-10 yrs", "11-20 yrs", "20+ yrs"])
    df["AgeGroup"] = pd.cut(
        df["Age"], bins=[17, 25, 35, 45, 55, 100],
        labels=["18-25", "26-35", "36-45", "46-55", "55+"])
    df["IncomeBand"] = pd.qcut(
        df["MonthlyIncome"], 4, labels=["Low", "Lower-Mid", "Upper-Mid", "High"])
    return df


def clean_enrollees(df: pd.DataFrame) -> pd.DataFrame:
    """Dataset-2: training enrollees (2129 rows)."""
    df = df.copy()
    df.columns = df.columns.str.strip()
    df = df.drop_duplicates()

    # Fix spelling in column name and values
    df = df.rename(columns={"relevent_experience": "relevant_experience"})
    df["relevant_experience"] = df["relevant_experience"].str.replace(
        "relevent", "relevant", regex=False)

    # Excel auto-converted the range "10-49" into the date 2049-10-01 -> restore it
    def fix_size(v):
        if pd.isna(v):
            return np.nan
        if hasattr(v, "year"):
            return "10-49"
        return str(v).strip()

    df["company_size"] = df["company_size"].map(fix_size)

    # Missing categoricals -> explicit 'Unknown' (don't drop ~30% of rows)
    df["company_size"] = df["company_size"].fillna("Unknown")
    df["company_type"] = df["company_type"].fillna("Unknown")

    order = ["<10", "10-49", "50-99", "100-500", "500-999", "1000-4999",
             "5000-9999", "10000+", "Unknown"]
    df["company_size"] = pd.Categorical(df["company_size"], categories=order, ordered=True)

    df["city_id"] = df["city"].str.replace("city_", "", regex=False).astype(int)
    df["development_band"] = pd.cut(
        df["city_development_index"], bins=[0, 0.6, 0.8, 0.9, 1.0],
        labels=["Low", "Medium", "High", "Very High"])
    df["training_band"] = pd.cut(
        df["training_hours"], bins=[0, 24, 48, 96, np.inf],
        labels=["<=24h", "25-48h", "49-96h", "96h+"])
    return df


if __name__ == "__main__":
    xl = pd.ExcelFile(RAW)
    emp = clean_employees(xl.parse("Dataset-1"))
    enr = clean_enrollees(xl.parse("Dataset-2"))
    # LEFT JOIN: every employee kept; Dataset-2 columns attached by ID (as in Table_Join.Py)
    joined = emp.merge(
        enr.rename(columns={"enrollee_id": "EmployeeNumber"}),
        on="EmployeeNumber", how="left", validate="one_to_one")
    assert len(joined) == len(emp), "join changed row count"
    joined.to_csv(OUT / "joined_cleaned.csv", index=False)
    print("joined_cleaned.csv", joined.shape, "| nulls:", int(joined.isna().sum().sum()))
    emp.to_csv(OUT / "employees_cleaned.csv", index=False)
    enr.to_csv(OUT / "enrollees_cleaned.csv", index=False)
    print("employees_cleaned.csv", emp.shape)
    print("enrollees_cleaned.csv", enr.shape)
