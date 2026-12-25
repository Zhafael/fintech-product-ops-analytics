# Fintech Product Operations & User Analytics

**SQL · SQLite · Power BI · DAX | 2026**

An end-to-end product analytics portfolio project examining onboarding, identity verification (KYC), authentication reliability, transaction performance, and user activation in a simulated Indonesian fintech platform.

> **Data disclaimer:** This independent portfolio project uses a synthetic fintech dataset. It does not contain actual customer information, confidential company data, or official business results from any financial services company.

## 1. Project overview

A fintech platform's growth depends not only on acquiring users, but also on successfully guiding them through registration, verification, authentication, and their first transactions. This project investigates where operational friction occurs throughout that journey and translates quantitative findings into practical product recommendations.

The analysis combines SQL-based data exploration, validation, and business analysis with an interactive Power BI report designed for product operations, product analytics, and business stakeholders.

## 2. Business objectives

- Evaluate registration and KYC conversion, stage-level drop-off, and KYC processing time.
- Monitor login reliability by platform, application version, authentication method, error code, and month.
- Assess transaction outcomes and payment method performance.
- Measure activation after KYC approval and end-to-end user conversion.
- Identify operational priorities and propose testable product improvements.

## 3. Dataset description

The synthetic dataset contains **158,960 records across five relational tables**, including 8,000 users.

| Table | Records | Description |
| --- | ---: | --- |
| users | 8,000 | User registration, acquisition, platform, city, and device attributes |
| events | 109,484 | Product events and onboarding activity |
| login_attempts | 29,549 | Authentication attempts, outcomes, application versions, and error codes |
| kyc_records | 6,263 | KYC stages, timestamps, and verification statuses |
| transactions | 5,664 | Deposits, withdrawals, payment methods, amounts, and transaction statuses |
| **Total** | **158,960** | |

The dataset includes two platforms (Android and iOS), five application versions, five acquisition channels, three device tiers, and three payment methods. Transaction amounts are denominated in Indonesian rupiah (IDR).

## 4. Tools and technologies

| Tool | Purpose |
| --- | --- |
| SQLite | Relational data analysis and SQL execution |
| DB Browser for SQLite | Database inspection, query development, and result validation |
| SQL | Joins, aggregations, conditional logic, CTEs, date functions, and window functions |
| Power Query | Data import, profiling, and data type preparation |
| Power BI | Semantic modeling, interactive analysis, and dashboard development |
| DAX | KPI measures, conversion rates, time calculations, and dynamic visual metrics |

## 5. Data quality and methodology

### Data quality assessment

- Inspected table structures, record counts, distinct values, and data types.
- Validated primary-key uniqueness and checked for unmatched user IDs across related tables.
- Identified that foreign-key constraints were not explicitly declared; join-based checks found no unmatched user references.
- Identified 219 duplicate event groups containing 438 rows, equivalent to 219 excess duplicate rows under the examined event key. Raw event data was retained, with distinct-user counts used where appropriate.
- Assessed missing values in the context of each field. For example, successful login attempts are expected to have no error code, while incomplete KYC records may not yet have a submission or approval timestamp.
- Checked transaction amounts for zero or negative values and reviewed timestamp consistency.

### Analytical approach

1. **Database exploration:** profiled source tables and validated the relational structure.
2. **SQL analysis:** developed queries to evaluate onboarding, login reliability, app versions, KYC, transactions, and activation.
3. **User journey analysis:** evaluated milestone timestamps and distinct users, defining activation as a successful transaction after KYC approval.
4. **Power BI modeling:** used the users table as the shared user-level dimension, with active single-direction relationships to the event, login, KYC, and transaction tables. Disconnected stage helper tables support funnel visuals.
5. **Reporting and validation:** developed DAX measures and four report pages, comparing baseline KPIs against the SQL analysis and testing user-based filters and visual interactions.

## 6. Key performance indicators

| KPI | Result |
| --- | ---: |
| Total users | 8,000 |
| Registration completion rate | 87.80% |
| KYC completion rate | 70.00% |
| Login success rate | 94.83% |
| Transaction success rate | 89.35% |
| Post-KYC activation rate | 27.46% |
| End-to-end conversion rate | 15.05% |

Metric definitions:

- **Registration completion rate:** users completing registration / users starting registration.
- **KYC completion rate:** approved users / users starting KYC.
- **Login success rate:** successful login attempts / total login attempts.
- **Transaction success rate:** successful transactions / total transactions, including pending transactions in the denominator.
- **Post-KYC activation rate:** KYC-approved users with a subsequent successful transaction / KYC-approved users.
- **End-to-end conversion rate:** activated users / users starting registration.

## 7. Key business findings

### Onboarding and activation

| Stage | Distinct users | Users not reaching the stage from the previous stage |
| --- | ---: | ---: |
| Registration started | 8,000 | — |
| Registration completed | 7,024 | 976 |
| KYC started | 6,263 | 761 |
| KYC submitted | 5,014 | 1,249 |
| KYC approved | 4,384 | 630 |
| Activated users | 1,204 | 3,180 |

Activation represents the largest observed conversion gap: **3,180 KYC-approved users (72.54%)** did not complete a successful post-KYC transaction during the observed period. Only **15.05%** of users who started registration reached activation.

KYC submission is another important opportunity, with 1,249 users starting but not submitting verification. Average total KYC processing time was approximately **54.20 hours** among records with completed approval timestamps.

### Authentication reliability

Of 29,549 login attempts, 28,021 succeeded and 1,528 failed, yielding a 5.17% overall failure rate.

- Application version 6.0.0 recorded the highest overall failure rate among the five versions (6.66%).
- Android version 6.0.0 recorded a **19.20% failure rate in May 2026** (244 failures out of 1,271 attempts).
- May's overall login failure rate reached 7.21%.
- OTP_TIMEOUT was the most common failure reason: 618 failed attempts, or 40.45% of all login failures.

These patterns identify segments for investigation; they do not establish a technical root cause.

### Transaction and payment performance

| Transaction outcome | Count | Share |
| --- | ---: | ---: |
| Successful | 5,061 | 89.35% |
| Failed | 276 | 4.87% |
| Pending | 327 | 5.77% |
| **Total** | **5,664** | **100%** |

Reported status percentages may not sum to exactly 100% due to rounding.

- Total transaction value: **Rp15,238,400,000**.
- Successful transaction value: **Rp13,576,100,000**.
- E-wallet deposits recorded a 5.93% failure rate, while virtual account withdrawals recorded a 5.73% failure rate.
- 1,067 KYC-approved users completed a successful deposit after approval, equivalent to a 24.34% deposit conversion rate.

Transaction value represents processed or attempted monetary volume, not company revenue or profit. Pending transactions are not classified as successful.

## 8. Power BI dashboard previews

The report consists of four pages, combining executive summaries with detailed operational analysis.

### Executive Overview

Consolidated product KPIs, the end-to-end user journey, stage-level conversion gaps, key findings, and strategic recommendations.

![Executive Overview](screenshots/01_Executive_Overview.png)

### Login & Authentication

Login outcomes, monthly failure trends, application version and platform comparisons, error codes, and interactive segmentation.

![Login and Authentication](screenshots/02_Login_Authentication.png)

### Registration & KYC

Registration and KYC funnels, conversion rates, stage-level drop-off, processing time, platform, and acquisition-channel performance.

![Registration and KYC](screenshots/03_Registration_KYC.png)

### Transaction & Activation

Transaction outcomes and values, monthly volume and failure trends, payment method performance, and post-KYC activation.

![Transaction and Activation](screenshots/04_Transaction_Activation.png)

## 9. Strategic recommendations

| Priority | Observed issue | Proposed action |
| --- | --- | --- |
| 1 | Low post-KYC activation | Test first-transaction onboarding, deposit guidance, and targeted reminders; measure activation uplift by cohort. |
| 2 | KYC submission gap | Investigate abandonment reasons, simplify document submission, and test clearer verification instructions. |
| 3 | Login reliability spike | Investigate Android version 6.0.0 and OTP-related errors; strengthen release monitoring and regression testing. |
| 4 | Payment friction | Investigate e-wallet deposit failures and virtual account withdrawal failures; monitor payment-provider performance and pending transaction resolution. |

Recommendations are hypotheses for further investigation and experimentation, not demonstrated causal effects.

## 10. Repository structure

```text
Fintech Product Operations and User Analytics/
├── data/           # Five source CSV datasets
├── database/       # SQLite database
├── sql/            # Nine SQL scripts
├── dashboard/      # Power BI report (.pbix)
├── screenshots/    # Four dashboard previews
└── README.md
```

### How to explore the project

1. Download or clone the repository.
2. Open the SQLite database in DB Browser for SQLite or another SQLite-compatible client.
3. Open the SQL scripts in the `sql/` folder and execute the relevant queries.
4. Open the `.pbix` report in Power BI Desktop to explore the interactive dashboards.
5. If refreshing the report, update the Power Query source paths to point to the local copies of the five CSV files, as source paths can differ between computers.
6. Use the screenshots above to review the report without Power BI.

## 11. Limitations and conclusion

This analysis describes simulated product behavior within the available observation period. Users who had not activated by the end of observation should not be interpreted as permanently churned. Transaction failures, pending outcomes, and monthly rates may be affected by sample size, cohort differences, time available to activate, or incomplete observation windows. The analysis is descriptive and diagnostic rather than causal.

The project demonstrates an end-to-end product analytics workflow: data quality assessment, relational SQL analysis, user journey measurement, Power BI reporting, and the translation of operational findings into actionable recommendations.

## Author

**Christopher Holliday**

Independent portfolio project | Product Operations Analytics · Business Intelligence · Data Analytics
