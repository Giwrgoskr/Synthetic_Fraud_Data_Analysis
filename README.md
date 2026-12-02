# Synthetic_Fraud_Data_Analysis
An academic data analysis project investigating fraud detection mechanisms on synthetic financial transaction data under conditions of class imbalance and concept drift. The project covers the full pipeline from synthetic data generation and intentional data quality corruption to data cleaning via Power Query/Power BI, advanced analytical dashboards, and an 8-slide academic presentation.

```
Synthetic_Fraud_Data_Analysis/
│
├── README.md
│
├── R/
│   ├── generate_dataset.R
│   └── generate_dirty_dataset.R
│
├── fraud_dataset/
│   ├── fraud_dataset_standard.csv
│   ├── fraud_dataset_european.csv
│   └── fraud_detection_raw_data.csv
│
├── screenshot_dashboard/
│   ├── Comprehensive Analysis of Fraud Incidents.png
│   ├── Fraud by Transaction Type.png
│   ├── Geographic analysis of fraudulent transactions by country.png
│   ├── Investigating the relationship between transaction amount and likelihood of fraud.png
│   ├── Online Transactions and Fraud Analysis.png
│   ├── Evolution of the Fraud Rate in Deviation Periods.png
│   ├── Change in the Fraudulent Transaction Profile in the Three Time Periods.png
│   └── Changes in Fraud Risk Factors.png
│
└── PowerBI/
    └── fraud_data_cleaning.pbix
