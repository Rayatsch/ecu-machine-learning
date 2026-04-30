# ecu-machine-learning
ecu machine learning assignment work
# MAT6206 – Machine Learning
## WACY-COM Cyber Threat Detection | Abdul Syarif bin Abdul Halim (10677158)

> **Unit:** MAT6206 Machine Learning | **Institution:** Edith Cowan University  
> **Dataset:** WACY-COM Honeypot Cyber-Attack Dataset (200,000 records)  
> **Objective:** Determine whether APT (Advanced Persistent Threat) activity can be inferred from attack parameters using statistical and machine learning techniques.

---

## Repository Structure

```
MAT6206-Machine-Learning/
│
├── README.md
│
├── Assignment1-EDA/
│   ├── assignmentCode.R          # R script: data exploration & cleaning
│   ├── mydata.csv                # Sub-sample of 400 observations (seed: 10677158)
│   └── Assignment1_Report.pdf    # Submitted report (EDA findings)
│
├── Assignment3-ML/
│   ├── assignment3Code.R         # R script: data cleaning + ML modelling
│   ├── train_data.csv            # 30% training split (seed: 10677158)
│   ├── test_data.csv             # 70% test split (seed: 10677158)
│   └── Assignment3_Report.pdf    # Submitted report (ML findings)
│
└── Data/
    └── WACY-COM.csv              # ⚠️ NOT UPLOADED – see note below
```

> ⚠️ **Note on `WACY-COM.csv`:** The raw dataset is provided by ECU/WACY-COM and is not redistributed in this repository. To reproduce results, place `WACY-COM.csv` in the same working directory as the R scripts before running.

---

## Assignment 1 – Data Exploration and Preparation

**File:** `Assignment1-EDA/assignmentCode.R`

### What it does

1. Loads `WACY-COM.csv` and sets seed `10677158` to draw a reproducible 400-row sub-sample (`mydata`).
2. Summarises all **categorical/binary variables** (Port, Protocol, Target Honeypot Server OS, Source OS Detected, Source Port Range, Source IP Type Detected, APT) — reporting frequency N and percentage per category including missing values.
3. Summarises all **numeric/continuous variables** (Hits, Average Request Size, Attack Window, Average Attacker Payload Entropy, Attack Source IP Address Count, Average Ping, Average Ping Variability, Individual URLs Requested, IP Range Trust Score) — reporting N, % missing, Min, Max, Mean, Median, and Skewness.
4. Identifies **invalid categories** and **outliers**, with justification for treatment decisions.

### Key Libraries

| Library | Purpose |
|---|---|
| `tidyverse` | Data manipulation and summarisation |
| `moments` | Skewness calculation |

### How to Run

```r
# 1. Set your working directory to the folder containing WACY-COM.csv
setwd("path/to/your/folder")

# 2. Open assignmentCode.R in RStudio and run the full script
source("assignmentCode.R")
```

---

## Assignment 3 – Machine Learning Modelling

**File:** `Assignment3-ML/assignment3Code.R`

### What it does

#### Part 1 – Data Preparation & Cleaning
1. Loads the full `WACY-COM.csv` master dataset.
2. Replaces `-1` sentinel values with `NA` across all columns.
3. Imputes missing numeric values with column means.
4. **Merges OS categories** using `forcats::fct_collapse()`:
   - `Source.OS.Detected`: `Windows 10` + `Windows Server 2008` → `Windows_All`
   - `Target.Honeypot.Server.OS`: `Windows (Desktops)` + `Windows (Servers)` → `Windows_DeskServ`; `Linux` + `MacOS (ALL)` → `MacOS_Linux`
5. **Applies transformations** to reduce skew:
   - `log()` → `Average.ping.variability`
   - `sqrt()` → `Hits`, `Attack.Source.IP.Address.Count`, `Average.ping.to.attacking.IP.milliseconds`, `Individual.URLs.requested`
6. Removes incomplete cases with `na.omit()` → produces `WACY_COM_cleaned`.
7. Partitions data: **30% training / 70% test** (seed: `10677158`). Exports both splits as `.csv`.

#### Part 2 – ML Model Comparison

Models selected by seed `10677158`:

| # | Model | Type |
|---|---|---|
| 1 | **Logistic Ridge Regression** | Penalised logistic regression (`glmnet`, α = 0) |
| 2 | **Random Forest** | Ensemble tree model (`ranger`) |
| 3 | **Classification Tree** | Single CART model (`rpart`) |

**Hyperparameter tuning** uses 5-fold cross-validation via `caret::train()`:

- **Ridge:** Lambda tuned via `cv.glmnet()` — optimal `lambda.min` selected.
- **Random Forest:** Grid search over `mtry` ∈ {2, 4, 6} × `min.node.size` ∈ {1, 5, 10}, `splitrule = "gini"`.
- **Classification Tree:** Grid search over `cp` ∈ {0.001, 0.0055, 0.01}.

Performance evaluated on the test set using confusion matrices, **Sensitivity** (APT detection rate), **Specificity** (non-APT detection rate), and **Overall Accuracy**.

### Key Libraries

| Library | Purpose |
|---|---|
| `tidyverse` | Data wrangling |
| `caret` | ML training pipeline and cross-validation |
| `glmnet` | Penalised logistic regression (Ridge) |
| `ranger` | Random Forest |
| `rpart` / `rpart.plot` | Classification Tree |
| `forcats` | Factor level merging |
| `pROC` | AUC/ROC computation |
| `ggplot2` | Visualisation |

### How to Run

```r
# 1. Set your working directory to the folder containing WACY-COM.csv
setwd("path/to/your/folder")

# 2. Install required packages if not already installed
install.packages(c("tidyverse", "caret", "e1071", "forcats",
                   "rpart", "rpart.plot", "ranger", "pROC", "glmnet", "ggplot2"))

# 3. Run the full script
source("assignment3Code.R")

# Outputs:
#   train_data.csv  – 30% training set
#   test_data.csv   – 70% test set
#   Console output  – CV results, confusion matrices, accuracy metrics
```

---

## Reproducibility

All results are fully reproducible using `set.seed(10677158)` throughout both scripts. No results will differ across runs provided the same `WACY-COM.csv` source file is used.

---

## Academic Integrity

This repository contains original work submitted for MAT6206 at Edith Cowan University. The scenario and dataset were provided by ECU/WACY-COM for educational purposes. All code is the author's own work. Any external references are cited in APA 7th edition format within the submitted reports.

**Do not copy or reuse this work for your own ECU submissions.**

---

## Author

**Abdul Syarif bin Abdul Halim**  
Master of Cyber Security | Edith Cowan University  
Student ID: 10677158  
📧 syarifabd99@gmail.com  
🔗 [linkedin.com/in/abdul-syarif-abdul-halim-18649927b](https://linkedin.com/in/abdul-syarif-abdul-halim-18649927b)
