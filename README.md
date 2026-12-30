# Airline Operational Intelligence & Process Optimisation

**An independent Business Analysis and Business Intelligence portfolio project by Aditi Sharma.**

## Project Overview

This project evaluates US airline operational performance, identifies key flight disruption drivers and recommends data-driven process improvements.

## Dataset

- Source: U.S. Bureau of Transportation Statistics
- Period: July–September 2026
- Total records analysed: 1,812,922 across 12 airlines
- Detailed benchmarking: 747,365 flights across American Airlines, Delta Air Lines and United Airlines

## Key Business Findings

- Delta achieved the highest on-time performance at 78.03%.
- American Airlines recorded an on-time performance of 70.61%, representing a 7.42 percentage-point gap against Delta.
- United Airlines recorded the lowest cancellation rate at 1.26%.
- Late aircraft was the largest recorded delay category.
- Weather was the leading cancellation cause.

## Operational Improvement Scenarios

| Reduction Target | Estimated Cancellations Avoided | Estimated Delay Hours Avoided | Projected Cancellation Rate |
|---|---:|---:|---:|
| Baseline | 0 | 0 | 1.36% |
| 5% | 151 | 4,053 | 1.34% |
| 10% | 302 | 8,105 | 1.32% |
| 15% | 452 | 12,158 | 1.30% |

These scenarios represent estimated benefits from reducing carrier-related disruptions, not realised operational outcomes.

## Project Deliverables

| Component | Deliverable |
|---|---|
| [SQL](SQL/) | 13 analytical queries and Python notebook |
| [SQL Results](SQL_Results/) | Analytical outputs |
| [Excel](Excel/) | KPI analysis and scenario modelling |
| [Power BI](Power_BI/) | Four interactive dashboard pages |
| [Business Requirements](Business_Requirements/) | BRD, FRD and project plan |
| [Process Mapping](Process_Mapping/) | AS-IS and TO-BE workflows |
| [Jira & UAT](Jira_UAT/) | Work item management and validation report |
| [Executive Presentation](Executive_Presentation/) | Findings and recommendations |

## Tools and Skills

- SQL, SQLite, Python and Pandas
- Microsoft Excel
- Power BI and DAX
- Jira and Confluence
- Draw.io
- Business requirements gathering
- Competitive benchmarking
- Process mapping and scenario modelling
- User acceptance testing

## Validation

12 of 12 documented test cases passed during independent functional self-validation. No external stakeholder acceptance testing was performed.

## Business Recommendations

- Investigate high-delay routes using flight volumes and delay rates.
- Prioritise controllable carrier-related disruptions.
- Introduce structured KPI monitoring and corrective action tracking.
- Pilot proposed improvements before wider implementation.

## Data Availability

The original raw datasets and SQLite database backup are not included due to file size. Source datasets are available through the U.S. Bureau of Transportation Statistics.

The SQL notebook requires the database backup to reproduce its analysis. Saved analytical outputs are included for review.

## Author

Aditi Sharma

Business Analysis | Business Intelligence | Process Optimisation
