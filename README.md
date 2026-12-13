# Stressed Value-at-Risk (sVaR) & Expected Shortfall (ES) Regime Analysis: NIFTYBEES.NS

An end-to-end Market Risk and Model Validation pipeline evaluating tail-risk behavior in Indian equities (`NIFTYBEES.NS`) across **Normal (2019)** and **Stressed (2020 COVID-19)** market regimes using **PostgreSQL** and **Python**.

## 1. Objective & Regulatory Context
Models 1-day 99% VaR and 97.5% Expected Shortfall across Normal (2019) and Stressed (2020) market regimes following **Basel III / FRTB tail-risk and stressed-calibration principles** (May 2012 consultative framework & subsequent standards). Static Value-at-Risk (VaR) models calibrated to low-volatility windows frequently underestimate tail losses during liquidity shocks. This project:
1. Engineers a PostgreSQL database (`risk_db`) with generated regime tags (`NORMAL_2019` vs. `STRESSED_2020`) and SQL views (`v_daily_returns`) using window functions (`LAG`).
2. Identifies and remediates a vendor corporate-action feed artifact around the December 19, 2019 10-for-1 ETF split.
3. Compares **Parametric (Gaussian)** vs. **Historical Simulation** **99% VaR** and **97.5% Expected Shortfall (ES)** across regimes.
4. Conducts out-of-sample **Basel Traffic Light** and **Kupiec Proportion of Failures (POF)** backtesting by applying 2019-calibrated VaR models to 2020 daily returns.

---

## 2. Key Quantitative Findings

### Regime Volatility & Tail Summary (`NIFTYBEES.NS`)
| Metric | Normal Regime (2019) | Stressed Regime (2020) | Regime Shift |
| :--- | :---: | :---: | :---: |
| **Trading Days (Return Obs)** | 242 | 251 | — |
| **Annualized Volatility** | 13.09% | 27.36% | **+2.09x** |
| **Worst Single-Day Drop** | -2.14% | -10.16% | **4.75x worse** |
| **Skewness** | +1.385 | -1.412 | Sign inversion |
| **Excess Kurtosis** | 7.397 | 8.231 | Heavy tails |
| **Parametric 99% VaR (1-day)** | 1.875% | 3.887% | +201 bps |
| **Historical 99% VaR (1-day)** | 1.570% | 6.022% | **+445 bps (3.84x)** |
| **Historical 97.5% ES (1-day)** | 1.654% | 5.957% | **+430 bps (3.60x)** |
| **Hist 97.5% ES Loss (₹10L Portfolio)** | ₹16,543 | ₹59,568 | **+₹43,025 buffer** |

### Out-of-Sample Backtest (2019 99% VaR Tested on 2020)
| 2019 Model Tested on 2020 | Expected Breaches (1%) | Actual Breaches | Breach Rate | Kupiec LR Stat | p-value | Basel Zone |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **Historical 99% VaR (1.570%)** | 2.51 | **26** | 10.36% | 76.88 | < 0.0001 | **RED ZONE** |
| **Parametric 99% VaR (1.875%)** | 2.51 | **24** | 9.56% | 67.31 | < 0.0001 | **RED ZONE** |

### Key Takeaways
* **Gaussian Underestimation Under Stress:** In 2020, negative skewness (`-1.412`) and high kurtosis (`8.231`) caused Parametric 99% VaR (`3.887%`) to underestimate actual Historical 99% VaR (`6.022%`) by **213 bps**.
* **Pro-Cyclical VaR Failure:** Relying on a benign 2019 window generated **24–26 VaR exceptions** in 2020 (~10x the expected 2.51 exceptions), placing both models in the **Basel Red Zone** and supporting the shift toward Stressed Expected Shortfall calibration.
* **Data Hygiene & Corporate Action Validation:** Automated SQL jump detection (`ABS(pct_change) > 15%`) flagged two double-split-adjusted rows (`2019-12-19` and `2019-12-20`) from Yahoo Finance prior to return computation, preventing a synthetic `-89.93%` drawdown distortion.

![NIFTYBEES VaR and Expected Shortfall Regime Analysis](niftybees_var_es_regime_analysis.png)

---

## 3. Repository Structure
* `sql/01_setup.sql` — PostgreSQL database (`risk_db`), `market_prices` schema with generated `period_tag` column, and date index.
* `sql/02_data_cleaning.sql` — SQL audit and correction script for the December 2019 10-for-1 split adjustment artifact.
* `market_risk_var_es_analysis.ipynb` — Full ETL ingestion (`yfinance` -> `psycopg2`), SQL View/CTE analytics, VaR/ES calculations, Kupiec POF backtesting, and visualizations.
* `niftybees_var_es_regime_analysis.png` — Two-panel distribution and out-of-sample backtest visualization.

---

## 4. How to Reproduce
1. **Database Setup:** Execute `sql/01_setup.sql` in PostgreSQL (`pgAdmin 4` or `psql`).
2. **Environment Configuration:** Copy `.env.example` to `.env` and fill in your local PostgreSQL password:
   ```env
   DB_NAME=risk_db
   DB_USER=postgres
   DB_PASSWORD=your_postgres_password
   DB_HOST=localhost
   DB_PORT=5432
   ```
3. **Install Dependencies:**
   ```bash
   pip install -r requirements.txt
   ```
4. **Run the Pipeline:** Open market_risk_var_es_analysis.ipynb in Jupyter and run all cells (Kernel -> Restart & Run All) to ingest NIFTYBEES.NS prices into          PostgreSQL, execute the corporate-action data cleaning audit (sql/02_data_cleaning.sql), compute regime VaR/ES metrics, and regenerate
   niftybees_var_es_regime_analysis.png.
   
