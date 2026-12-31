# Cloud-Based Data Warehouse & BI Dashboard

Project 6 by **Harshada Dhumal**

[Open the live dashboard](https://datastudio.google.com/reporting/369ab9ee-19fc-4c67-b86d-b1d7c7b3d9f7)

![Dashboard](images/dashboard.png)

## Overview
Sales analytics on the [Superstore dataset](https://www.kaggle.com/datasets/vivek468/superstore-dataset-final) (9,994 rows).

**Tools:** Google BigQuery, SQL, Data Studio

**Flow:** CSV -> BigQuery raw table -> star schema (1 fact, 4 dimensions) -> view -> dashboard

## Results
- Total sales: 2,297,200.86
- Total profit: 286,397.02
- West is the top region by sales
- A summary table cut data processed from 451.46 KB to 8.4 KB

## Files
- `queries.sql`: transformation and optimization queries
- `Project_Report.pdf`: full report
