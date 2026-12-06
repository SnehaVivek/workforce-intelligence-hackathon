
import pandas as pd
import os
from sqlalchemy import create_engine, URL, text

# MySQL connection details
username = "root"
password = "1234"

connection_url = URL.create(
    drivername="mysql+pymysql",
    username=username,
    password=password,
    host="localhost",
    port=3306,
    database="workforce_intelligence"
)

engine = create_engine(connection_url)

# All 12 analytical tables
tables = [
    "workforce_overview",
    "department_summary",
    "JobRole_summary",
    "Demographics",
    "job_satisfaction",
    "Overtime",
    "Compensation_department",
    "Income_Range",
    "Performance_Analysis",
    "Employee_Experience",
    "Training_Development",
    "Workforce_analysis"
]

# Excel output folder
output_folder = r"C:\Users\HP\Downloads\UpGrad Hackathon Project\Dataset"

os.makedirs(output_folder, exist_ok=True)

output_file = os.path.join(
    output_folder,
    "anaylsis dataset.xlsx"
)

try:
    with engine.connect() as connection:

        # Check available tables in MySQL
        result = connection.execute(
            text("""
                SELECT TABLE_NAME
                FROM information_schema.tables
                WHERE TABLE_SCHEMA = :db_name
            """),
            {"db_name": "workforce_intelligence"}
        )

        available_tables = {
            row[0].lower(): row[0]
            for row in result
        }

        exported_count = 0
        missing_tables = []

        # Export tables to separate Excel sheets
        with pd.ExcelWriter(
            output_file,
            engine="openpyxl"
        ) as writer:

            for table in tables:

                if table.lower() not in available_tables:
                    print(f"Table not found: {table}")
                    missing_tables.append(table)
                    continue

                actual_table = available_tables[table.lower()]

                # Read data from MySQL
                df = pd.read_sql_query(
                    text(f"SELECT * FROM `{actual_table}`"),
                    connection
                )

                # Export to Excel
                df.to_excel(
                    writer,
                    sheet_name=table[:31],
                    index=False
                )

                # Format worksheet
                worksheet = writer.sheets[table[:31]]
                worksheet.freeze_panes = "A2"
                worksheet.auto_filter.ref = worksheet.dimensions

                # Adjust column widths
                for column_cells in worksheet.columns:
                    max_length = max(
                        len(str(cell.value)) if cell.value is not None else 0
                        for cell in column_cells
                    )

                    column_letter = column_cells[0].column_letter

                    worksheet.column_dimensions[
                        column_letter
                    ].width = min(max_length + 3, 35)

                exported_count += 1

                print(f"Exported successfully: {actual_table}")

    print("\n---------- EXPORT SUMMARY ----------")
    print(f"Total tables expected: {len(tables)}")
    print(f"Tables exported: {exported_count}")
    print(f"Tables missing: {len(missing_tables)}")

    if missing_tables:
        print("\nMissing tables:")
        for table in missing_tables:
            print(table)

    print(f"\nExcel file saved successfully:\n{output_file}")

except Exception as error:
    print("\nExport failed!")
    print("Error:", error)

finally:
    engine.dispose()

