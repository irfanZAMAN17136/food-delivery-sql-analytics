# Source and SSMS import

Use the files from [Delivery Center · Food & Goods orders in Brazil](https://www.kaggle.com/datasets/nosbielcs/brazilian-delivery-center). The Kaggle [dataset metadata](https://www.kaggle.com/api/v1/datasets/view/nosbielcs/brazilian-delivery-center) lists **Data files © Original Authors**. No redistribution permission is assumed. Keep original CSVs outside this repository. Only aggregate query outputs belong under results.

| Input | Rows without header | Columns |
|---|---:|---:|
| hubs.csv | 32 | 6 |
| stores.csv | 951 | 7 |
| channels.csv | 40 | 3 |
| orders.csv | 368,999 | 29 |

The [column inventory](../docs/database_relationships.md) lists types, keys and blanks. The files inspected have comma delimiters, Windows line endings, a single header and no quoted fields. Windows code page 1252 preserves accents such as São Paulo. The order file uses month/day/year with AM and PM. Keep the original files intact.

## Reproduce on a fresh SQL Server instance

1. In SSMS connect to the local Database Engine with Windows Authentication. For a local Express instance try `.\SQLEXPRESS`. Use SQL Server 2017 or later for TRIM. The tested environment used SQL Server 2025 Express.
2. Open [01](../sql/01_database_setup.sql) with File → Open → File and press F5. Refresh Databases. Confirm Food_Delivery_Analytics is selected and empty before running [02](../sql/02_create_tables.sql). If it already contains this project, skip setup and import.
3. Open [03](../sql/03_data_import.sql). Copy the text to a new, unsaved query window. Replace the sample folder `E:\DeliveryCenter` in all four FROM paths with the folder holding the four files. Leave the filenames and single quotes in place. Keep personal paths out of the saved project.
4. Run the whole batch once. BULK INSERT reads files from the SQL Server computer. The executing account needs bulk import permission and the effective Windows account must be able to read the folder. For an access error, verify that account's read access and the server-side path. Do not grant broad folder permissions.
5. The batch checks for empty tables and exact source counts. A failed import should roll back. If SSMS reports an error, check the four counts before retrying. Do not append another copy. For a conversion error check the original column order, month-first dates, encoding and CRLF endings.
6. Run [04](../sql/04_data_cleaning.sql). Expect empty duplicate and unmatched result sets. Then run [10](../sql/10_views.sql) to create the FOOD view. Run [11](../sql/11_data_validation.sql) and compare with [the validation notes](../results/README.md).
7. Run 05 through 09. To practice one question, select its entire statement including any WITH clause and press F5 with Food_Delivery_Analytics selected. For Q9 and Q13 include the CTEs.
8. To save a result, enable column headers for grid exports in SSMS query results options. Open a new query window if needed. Right-click a result grid, choose Save Results As and select CSV. Check the header, non-English accents and decimal separator before sharing.

The database holds four tables and one view. No scripts drop or truncate tables. Reuse the installed database by running 05–09 and 11 directly.
