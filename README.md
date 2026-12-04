# Synthetic_Fraud_Data_Analysis

Fraud Detection Under Class Imbalance and Concept Drift Using R and Power BI

---

## 1. Project Overview

This academic data analytics project investigates fraudulent financial transactions under conditions of **Class Imbalance** and **Concept Drift**, using a synthetically generated financial transaction dataset.

The project simulates a banking environment and examines fraudulent transaction patterns, customer behavior, geographical characteristics, and changes in fraud-related factors across different temporal periods.

The workflow covers:
* Synthetic data generation and controlled data quality corruption in **R**
* Data cleaning and transformation using **Power Query**
* Interactive analytical dashboards developed in **Power BI** using **DAX**
* A data quality assessment and academic presentation summarizing the methodology and analytical findings

---

## 2. Repository Structure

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
```

---

## 3. Project Objectives
**The main objectives of this project are:**

* Generate a synthetic financial transaction dataset that simulates a realistic banking environment.

* Introduce controlled data quality issues to simulate real-world data imperfections.

* Perform data cleaning and standardization using Power Query.

* Preserve transaction identifiers and fraud classifications throughout the cleaning process.

* Assess data quality and identify inconsistencies in the raw dataset.

* Investigate fraudulent transaction patterns under class imbalance.

* Examine changes in fraud patterns across three distinct concept drift periods.

* Develop interactive Power BI dashboards for data exploration and visualization.

---


## 4. Tools Used

| Tool | Purpose |
| :--- | :--- |
| **R** | Synthetic dataset generation and controlled data corruption |
| **Power BI** | Data analysis and interactive dashboards |
| **Power Query (M)** | Data cleaning and transformation |
| **DAX** | Analytical measures, calculations, and KPIs |
| **CSV** | Dataset storage and data exchange |

## 5. Dataset Overview

The original synthetic dataset was generated using R and contains the following characteristics:

| Dataset Characteristic | Description |
| :--- | :--- |
| **Original transactions** | 500,000 |
| **Customers** | 50,000 |
| **Timeframe** | 12 months |
| **Countries** | 12 European countries |
| **Concept drift periods** | 3 |
| **Target variable** | Fraud |
| **Classification** | Binary (0 = Legitimate, 1 = Fraudulent) |


### Main Dataset Variables

The dataset includes transaction, customer, geographical, behavioral, and fraud-related variables:

* **Transaction Information:** `transaction_id`, `customer_id`, `transaction_time`, `month`, `drift_period`, `amount`, `transaction_type`
* **Geographical and Payment Information:** `merchant_category`, `country`, `foreign_transaction`, `card_present`, `online_transaction`, `distance_from_home`
* **Customer Behavior and Risk Information:** `avg_amount_30d`, `transactions_last_hour`, `account_age_days`, `failed_attempts`, `device_risk`, `customer_risk_profile`
* **Fraud Classification:** `fraud_type`, `fraud` (`0` = Legitimate transaction, `1` = Fraudulent transaction)


## 6. Synthetic Data Generation Using R

The original dataset was generated using R through a custom simulation script.

### Simulation Parameters
* **Transactions:** 500,000 financial transactions across 50,000 simulated customers.
* **Profiles & Geography:** Customer risk profiles (Low, Medium, High) and 12 European countries.
* **Attributes:** Different transaction types, merchant categories, and behavioral indicators.
* **Reproducibility:** A fixed random seed (`2026`) used to ensure reproducible results.



### Concept Drift Simulation
The dataset is divided into three temporal periods:
* **Period 1:** January – April 2025
* **Period 2:** May – August 2025
* **Period 3:** September – December 2025
* Different fraud probability mechanisms and transaction characteristics are applied across these periods to simulate concept drift.

---
### 7. Dirty Data Generation
A second version of the dataset was generated using R to simulate data quality problems commonly encountered in financial transaction systems (~501,500 total records including intentional duplicates).

Introduced data quality issues:

* Missing values in selected numerical and categorical variables.

* Extreme and zero-value transaction amounts.

* European number formatting (periods for thousands, commas for decimals) and EUR suffixes.

* Inconsistent date, timestamp, and country name/abbreviation formats.

* Merchant category spelling errors (e.g., Retial instead of Retail).

* Logical inconsistencies in payment-related variables and duplicate records.
---


## 8. Data Cleaning & Transformation (Power Query)

The raw dataset (`fraud_detection_raw_data.csv`) was imported into Power BI and cleaned using Power Query (M):

1. **Duplicate Removal:** Duplicates removed based on `transaction_id` using `Table.Distinct`.
2. **Date Transformation:** `transaction_time` converted to datetime format and sorted chronologically.
3. **Drift Period Standardization:** Underscores replaced with spaces.
4. **Transaction Amount Cleaning:** Leading/trailing spaces and EUR suffixes removed; converted to currency type.
5. **Merchant Category Standardization:** Whitespace removed, spelling corrected (`Retial` → `Retail`), empty values replaced with `Unknown`.
6. **Country Standardization:** Whitespace removed, abbreviations (`DE`) expanded to `Germany`, capitalization normalized, empty values set to `Unknown`.
7. **Fraud Type Formatting:** Underscores replaced with spaces.

## 9. Research Questions and Analytical Scope

### A. Fraud Analysis
* What percentage of all transactions are fraudulent?
* Which transaction categories present the highest number of fraudulent incidents?
* Which countries exhibit the highest fraud rates?
* Is there a relationship between transaction amount and the likelihood of fraud?
* What is the relationship between online transactions and fraudulent activity?

### B. Concept Drift Analysis
* How does the fraud rate change across the three concept drift periods?
* How do the characteristics of fraudulent transactions change across the three periods?
* Which factors exhibit different relationships with fraud across the three periods?
8. **Column Renaming:** Underscores replaced with spaces for better readability in Power BI.

> **Data Integrity Note:** `transaction_id` and `fraud` variables were strictly preserved to maintain data traceability and original classification.

## 10. Power BI Dashboards

Eight analytical dashboard views were developed to explore transaction patterns and visualize key research findings:

1. **Comprehensive Analysis of Fraud Incidents**
2. **Fraud by Transaction Type**
3. **Geographic Analysis of Fraudulent Transactions by Country**
4. **Investigating the relationship between transaction amount and likelihood of fraud**
5. **Online Transactions and Fraud Analysis**
6. **Evolution of the Fraud Rate in Deviation Periods**
7. **Change in the Fraudulent Transaction Profile in the Three Time Periods**
8. **Changes in Fraud Risk Factors**

## 11. Project Files Summary

| File | Description |
| :--- | :--- |
| `generate_dataset.R` | Generates the original synthetic financial transaction dataset. |
| `generate_dirty_dataset.R` | Introduces controlled data quality issues and generates the raw dataset. |
| `fraud_dataset_standard.csv` | Original dataset exported using standard CSV formatting. |
| `fraud_dataset_european.csv` | Original dataset exported using European CSV formatting. |
| `fraud_detection_raw_data.csv` | Dirty dataset used as input for Power BI data cleaning. |
| `fraud_data_cleaning.pbix` | Power BI project containing the data cleaning workflow and analysis. |

## 12. Methodological Considerations

* **Synthetic Data:** The dataset is entirely synthetic, containing no real customer information or actual banking transactions.
* **Simulated Drift:** The three concept drift periods represent simulated changes in fraud-generating mechanisms rather than empirical observations from a live institution.
* **Scope:** The analysis focuses on descriptive and exploratory investigation under class imbalance and concept drift constraints.

## 13. Academic Purpose

This project demonstrates the application of data analytics techniques to a simulated financial fraud detection scenario, combining synthetic data generation, data quality management, data transformation, and interactive business intelligence reporting.
