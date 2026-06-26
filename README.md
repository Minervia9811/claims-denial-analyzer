# Healthcare Claims Denial Analyzer

**Author:** Nicholas Bromley  
**Stack:** SQL Server (SSMS) · Python · Pandas · Scikit-learn · Matplotlib · Seaborn  
**GitHub:** [github.com/Minervia9811](https://github.com/Minervia9811)

---

## Project Overview

End-to-end healthcare analytics pipeline that ingests payer claims data, identifies denial patterns across providers, payers, and diagnosis categories, and builds a machine learning model to predict claim denials before submission.

This project mirrors real-world managed care analytics work — the same analysis used by health systems to reduce revenue leakage from denied claims.

---

## Business Problem

Claim denials cost U.S. health systems an estimated **$262 billion annually**. The average denial rate across payers is 5–10%, with some commercial payers exceeding 20%. Identifying *why* claims are denied — and *predicting* which claims are at risk — directly reduces revenue loss and administrative burden.

**Key questions this project answers:**
- Which payers have the highest denial rates?
- Which providers are struggling most with denials?
- What are the most common denial reasons?
- Can we predict whether a claim will be denied before submission?

---

## Database Design (SQL Server / SSMS)

Five-table relational schema built in SQL Server Express:

| Table | Description |
|---|---|
| `Claims` | 500 synthetic claims — core fact table |
| `Payers` | 8 insurance companies (Medicare, Medicaid, Commercial) |
| `Providers` | 10 healthcare providers across PA and OH |
| `DiagnosisCodes` | 15 ICD-10 codes across 8 clinical categories |
| `DenialReasons` | 8 standard payer denial codes (CO-4, CO-11, CO-16, etc.) |

---

## Key Findings (Descriptive Analysis)

### Denial Rate Distribution
- **28.6%** of claims denied across all payers
- **$4,766** average claim amount for denied claims vs $4,317 for approved
- Mental Health and Respiratory diagnoses showed highest denial rates

### Top Denial Reasons

| Code | Reason |
|---|---|
| CO-16 | Claim lacks information for adjudication |
| CO-50 | Non-covered service |
| CO-4  | Service inconsistent with provider type |

---

## Visualizations

| Chart | Description |
|---|---|
| `01_denial_rate_by_payer.png` | Denial rate % across all 8 payers |
| `02_denial_rate_by_provider.png` | Denial rate % across all 10 providers |
| `03_top_denial_reasons.png` | Volume of denials by reason code |
| `04_denial_by_diagnosis.png` | Denial rate by ICD-10 category |
| `05_monthly_denial_trend.png` | 24-month denial rate trend line |
| `06_model_performance.png` | ROC curves + Random Forest feature importance |
| `07_confusion_matrix.png` | Confusion matrix for best model |

---

## Predictive Modeling

Built two classification models to predict claim denial before submission:

| Model | AUC | Denied Recall |
|---|---|---|
| Logistic Regression (unbalanced) | 0.51 | 0% |
| Logistic Regression (balanced) | 0.52 | **52%** |
| Random Forest (balanced) | 0.44 | 28% |

### Class Imbalance
The dataset reflects a real-world problem: **68% approved vs 28% denied**. The initial Logistic Regression predicted all claims as Approved (0% denied recall). Applying `class_weight='balanced'` corrected this, raising denied recall to 52%.

### Why AUC is Near 0.50
AUC scores near 0.50 are expected with synthetically generated data where claim status was assigned randomly — there are no real patterns to learn. In production healthcare claims data, denial prediction models typically achieve **AUC of 0.70–0.85**, driven by patterns such as:
- Specific payers consistently denying specific diagnosis codes
- Provider-level coding error patterns
- Prior authorization gaps by service type

This project establishes the full pipeline architecture ready for real data.

---

## Project Structure

```
claims-denial-analyzer/
├── sql/
│   ├── 01_create_database.sql
│   ├── 02_create_tables.sql
│   ├── 03_seed_data.sql
│   └── 04_denial_queries.sql
├── notebooks/
│   └── denial_analysis.ipynb
├── visuals/
│   └── (7 charts)
└── README.md
```

---

## How to Run

1. Run SQL scripts 01–04 in SSMS in order against a local SQL Server Express instance
2. Open `notebooks/denial_analysis.ipynb` in VS Code
3. Update the connection string in Cell 1 if your server name differs from `localhost\SQLEXPRESS`
4. Run all cells in order

**Required Python packages:**
```
pip install pandas matplotlib seaborn pyodbc scikit-learn
```

---

## Skills Demonstrated

`SQL Server` `T-SQL` `Python` `Pandas` `Scikit-learn` `Matplotlib` `Seaborn`  
`Logistic Regression` `Random Forest` `Class Imbalance Correction` `ROC-AUC`  
`Healthcare Analytics` `HIPAA Domain Knowledge` `ICD-10` `Claims Processing`  
`End-to-End Pipeline` `Feature Engineering` `Model Evaluation`

---

## Next Steps

- [ ] Integrate real de-identified claims dataset (CMS SynPUFs)
- [ ] Add SMOTE oversampling to further address class imbalance
- [ ] Tune hyperparameters with GridSearchCV
- [ ] Deploy predictive output as SQL Server stored procedure
- [ ] Phase 2: Population Health Risk Stratification model
