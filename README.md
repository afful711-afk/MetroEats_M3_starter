# MetroEats | Dimensional Data Warehouse and Business Analytics

**Author:** Gifty Afful  
**Course:** ALY 6600 – Data Warehousing, Northeastern University  
**Final project:** Milestones 1–4 | December 2026

## 1. Project overview

MetroEats is a food-delivery marketplace connecting customers, restaurants and delivery drivers. This project transforms an imperfect transactional extract into a dimensional warehouse for reporting and decision-making. It uses Python to load the source data, DuckDB as the database, dbt Core for transformations and quality checks, and Power BI for interactive reporting.

The analysis addresses three business questions:

1. Which cities have the highest average number of delivered orders per registered customer?
2. How does monthly gross ordered value change when unusual quantities are excluded?
3. How does cuisine performance vary across reporting periods and under alternative attribution and outlier rules?

The objective is to preserve traceability while making analytical assumptions explicit, rather than treating every source transaction as unquestionably correct.

## 2. Source data and project organization

The five course-provided CSV files are `orders.csv`, `customers.csv`, `restaurants.csv`, `menu_items.csv` and `drivers.csv`. The orders extract is at order-line grain. Customer, restaurant, item and driver files provide descriptive context.

```text
MetroEats_M3_starter/
├── data/                 # Local course data; not for public Git distribution
├── models/               # Staging, intermediate and dimensional models
├── snapshots/            # Customer SCD Type 2 and demonstration
├── tests/                # Custom SQL quality checks
├── sql/                  # Analytical SQL and schema-related files
├── documentation/        # Design documentation
├── screenshots/          # Execution and reporting evidence
├── dbt_project.yml
├── profiles.yml
├── requirements.txt
├── load_raw.py
├── generate_ddl.py
├── metroeats.duckdb       # Local generated database
└── README.md
```

Repository: <https://github.com/afful711-afk/MetroEats_M3_starter> (as recorded in the Milestone 3 report).

## 3. Reproducing the warehouse

### Prerequisites

- Python, PowerShell, and the packages in `requirements.txt` (including dbt and the DuckDB adapter).
- The five authorized course CSV files in the local project data directory.
- Power BI Desktop and the 64-bit DuckDB ODBC driver to refresh the report.

### Local setup and execution

Open PowerShell in the folder containing `dbt_project.yml`. For a fresh local environment, use the starter project's setup commands below. Check the paths in `load_raw.py` and `profiles.yml` against your local folders before loading. Work on a copy of any existing database if you are reproducing the project; do not overwrite existing snapshot history.

```powershell
py -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe load_raw.py
.\.venv\Scripts\dbt.exe debug --profiles-dir .
```

The customer snapshot needs its upstream staging data. The following is a dependency-aware execution sequence to use after the source load. If dbt is already installed on PATH, `dbt` can replace the full executable path.

```powershell
.\.venv\Scripts\dbt.exe run --select "stg_*" --profiles-dir .
.\.venv\Scripts\dbt.exe snapshot --profiles-dir .
.\.venv\Scripts\dbt.exe run --profiles-dir .
.\.venv\Scripts\dbt.exe test --profiles-dir .
.\.venv\Scripts\dbt.exe docs generate --profiles-dir .
.\.venv\Scripts\dbt.exe docs serve --profiles-dir .
```

The final project previously ran locally. The sequence above is documented for reproduction but has not been rerun against a fresh copy during this README update. Confirm any separate demonstration-snapshot prerequisites in the project before rerunning it. Keep the demonstration data separate from the business data. Generating documentation does not replace reviewing the resulting lineage and test evidence.

## 4. Four-step dimensional design (Kimball)

### Step 1: Select the business process

Model food order placement and fulfillment. The operational events generate order headers and item-level records, including payment method, status, quantities, prices and discounts. This process supports customer engagement, order value and cuisine analysis.

### Step 2: Declare the grain

| Fact table | Grain | Rows in the Milestone 3 extract |
|---|---|---:|
| `fct_orders` | One row per recorded order | 2,600 |
| `fct_order_lines` | One row per recorded source order line, including flagged duplicates | 5,011 |

Separating the two grains prevents order-level tips from being repeated for every line item. A monthly grain would lose transaction detail. A finer event grain would require delivery or payment events that are not present in the extract.

### Step 3: Identify dimensions

| Dimension | Key | Descriptive context |
|---|---|---|
| `dim_customer` | `customer_key` | Customer ID, first and last name, city, state, ZIP, loyalty tier, signup date and version metadata |
| `dim_date` | `date_key` | Full date, year, quarter, month, month name, day number/name and weekend flag |
| `dim_driver` | `driver_key` | Driver ID, name, vehicle type, region, hire date and status |
| `dim_restaurant` | `restaurant_key` | Restaurant ID, name, cuisine, location, commission rate and active status |
| `dim_menu_item` | `menu_item_key` | Item ID, name, category, base price, catalog restaurant ID/name and catalog cuisine |

`order_id` is a degenerate dimension stored in the facts for transaction traceability. Payment method and order status are descriptive transaction fields. Cancellation reasons are not available in the source.

### Step 4: Identify facts and additivity

| Measure | Grain | Additivity and interpretation |
|---|---|---|
| `gross_ordered_value` | Order and line | Additive within one fact table across disjoint groups; never sum the two fact-table totals together |
| `tip` | Order | Additive for known tips; missing values remain unknown |
| `order_count`, `order_line_count`, `unusual_quantity_count` | Order | Additive counts across disjoint orders |
| `quantity`, `line_count`, `discount` | Line | Additive across disjoint lines; missing discounts are not assumed to be zero |
| `unit_price` | Line | Non-additive; use an appropriate weighted average for aggregation |
| Average orders, distinct order counts across overlapping categories, outlier percentage and growth percentage | Derived | Non-additive across overlapping groups; recompute the ratio or distinct count at the requested grain |

No implemented balance or periodic inventory fact requires semi-additive treatment. A future periodic customer lifetime-value balance would be additive across customers, but not across successive reporting dates. IDs, timestamps, status and flags are not ordinary additive business measures; quality flags can be counted at their own grain.

Gross ordered value is recorded quantity multiplied by recorded transaction unit price, before discounts. It is not net revenue, commission or profit. The source does not specify a currency.

## 5. Conformed dimensions and relationships

The warehouse is a fact constellation with two facts that share four conformed dimensions. The same dimension definitions and surrogate keys are reused so comparable filters have consistent meaning across the two facts.

| Dimension | `fct_orders` | `fct_order_lines` |
|---|---|---|
| Customer | `customer_key` | `customer_key` |
| Date | `date_key` | `date_key` |
| Driver | `driver_key` | `driver_key` |
| Restaurant (recorded order restaurant) | `restaurant_key` | `restaurant_key` |
| Menu item | Not applicable | `menu_item_key` |

For example, filtering by customer city and year allows delivered order counts from `fct_orders` and gross ordered value from `fct_order_lines` to be compared without joining the fact tables directly. The facts must be aggregated separately before combining totals.

The line fact also retains `catalog_restaurant_key`, a separate role of the restaurant dimension. The menu dimension includes catalog cuisine. The recorded restaurant and catalog restaurant are not interchangeable because source records frequently disagree. These two roles must be explicitly named in reporting.

Power BI uses one-to-many, single-direction relationships from the dimensions to the facts. The automatically detected fact-to-fact `order_id` relationship was observed as inactive. A direct fact-to-fact relationship is not required for the report. dbt validates logical integrity through tests; the separate constrained SQL DDL is a proposed physical design and should only be executed in a new, empty database.

## 6. Slowly changing dimensions (SCD)

Type 0 retains an original attribute, Type 1 keeps the latest value, and Type 2 preserves successive versions. The customer snapshot uses a check strategy with `customer_id` as its unique business key and checks `city`, `state`, `zip` and `loyalty_tier` for changes.

| Dimension | Attribute | SCD policy | Reason |
|---|---|---|---|
| Customer | `customer_id` | 0 | Stable business identity |
| Customer | `first_name` | 1 (proposed) | Reflect name corrections |
| Customer | `last_name` | 1 (proposed) | Reflect name corrections |
| Customer | `city` | 2 | Preserve historical city attribution |
| Customer | `state` | 2 | Preserve historical regional attribution |
| Customer | `zip` | 2 | Preserve historical postal geography |
| Customer | `loyalty_tier` | 2 | Preserve tier-based purchasing history |
| Customer | `signup_date` | 0 (proposed) | Retain original registration date |
| Restaurant | `restaurant_id` | 0 | Stable source identity |
| Restaurant | `restaurant_name` | 1 | Current business name |
| Restaurant | `cuisine` | 1 | Current cuisine classification |
| Restaurant | `zip` | 1 | Current postal location |
| Restaurant | `city` | 1 | Current city |
| Restaurant | `state` | 1 | Current state |
| Restaurant | `commission_rate` | 1 | Current agreement; historical rates would need separate tracking |
| Restaurant | `is_active` | 1 | Current operating status |
| Driver | `driver_id` | 0 | Stable source identity |
| Driver | `driver_name` | 1 | Current driver name |
| Driver | `vehicle_type` | 1 | Current vehicle |
| Driver | `region` | 1 | Current assignment region |
| Driver | `hire_date` | 0 (proposed) | Retain original hire date |
| Driver | `status` | 1 | Current status |
| Menu item | `item_id` | 0 | Stable source identity |
| Menu item | `item_name` | 1 | Current item label |
| Menu item | `item_category` | 1 | Current item classification |
| Menu item | `base_price` | 1 | Current catalog price; actual price remains in fact |
| Menu item | `catalog_restaurant_id` | 1 | Current catalog ownership |
| Menu item | `catalog_restaurant_name` | 1 | Current restaurant name in catalog |
| Menu item | `catalog_cuisine` | 1 | Current catalog cuisine |
| Date | `full_date` | 0 | Immutable calendar date |
| Date | `year_number` | 0 | Fixed calendar year for date |
| Date | `quarter_number` | 0 | Fixed quarter for date |
| Date | `month_number` | 0 | Fixed month number for date |
| Date | `month_name` | 0 | Fixed month label for date |
| Date | `day_number` | 0 | Fixed day number for date |
| Date | `day_name` | 0 | Fixed weekday label for date |
| Date | `is_weekend` | 0 | Fixed weekend status for date |

Surrogate keys and SCD administrative fields are system-generated metadata rather than independent SCD attributes. Type 1 name updates and Type 0 immutability for original dates are design intentions, not separately enforced by the current snapshot. Non-customer Type 1 dimensions represent current master data rather than a historical record.

### Type 2 demonstration

The separate demonstration changes customer 1's loyalty tier from Bronze to Gold without changing the real source records. The earlier version is closed using `expiration_date` and `is_current = false`; the new version has a new surrogate key, the change boundary as `effective_date`, no expiration date and `is_current = true`. This allows observed changes to be represented historically rather than rewriting the old loyalty tier.

The source extract does not provide full customer change history before the first snapshot. Earlier attribution uses a baseline assumption and is flagged. The demonstration illustrates the mechanism, not an observed real customer event. Exact version keys and timestamps should be read from the actual snapshot evidence, not invented.

## 7. dbt pipeline and lineage (DAG)

The implementation has 16 models: six staging views, three intermediate models and seven dimensional marts.

```mermaid
flowchart TD
    R[Five raw source tables] --> S[Six staging models]
    S --> I[Three intermediate models]
    S --> H[Customer Type 2 snapshot]
    H --> C[Customer dimension]
    S --> D[Date, driver, restaurant and menu dimensions]
    I --> F[Order and order-line facts]
    C --> F
    D --> F
    C --> P[Power BI report]
    D --> P
    F --> P
```

This diagram is a conceptual summary, not an exact dbt-generated DAG. Use the dbt documentation lineage graph as the detailed dependency evidence.

| Layer | Models |
|---|---|
| Staging | `stg_customers`, `stg_drivers`, `stg_menu_items`, `stg_orders`, `stg_restaurants`, `stg_order_duplicate_flags` |
| Intermediate | `int_order_headers`, `int_order_lines`, `int_order_line_keys` |
| Dimensions | `dim_customer`, `dim_date`, `dim_driver`, `dim_menu_item`, `dim_restaurant` |
| Facts | `fct_orders`, `fct_order_lines` |

Staging cleans, renames and casts source fields. Intermediate models reconcile headers, enrich lines and generate line keys. The dimension and fact marts are materialized as tables. `source()` and `ref()` dependencies allow dbt to establish lineage and execution order.

## 8. Data quality and validation

The recorded dbt test run completed with **62 passes, 0 warnings, 0 errors and 0 skipped tests**. The Milestone 3 report documents 19 dimension tests, 34 fact tests, three initial tests and six custom SQL tests. These checks establish that the configured assertions passed; they do not establish that all source data is accurate.

| Validation | Reporting consequence if it fails |
|---|---|
| Unique dimension and fact keys | Duplicate keys can multiply joined rows and inflate totals |
| Not-null required fields | Missing keys can remove valid facts from grouped reporting |
| Accepted order statuses | Unexpected statuses can distort delivered-order counts |
| Foreign-key relationships | Unmatched references can hide customer or cuisine activity |
| Line value and order reconciliation | Incorrect arithmetic or inconsistent headers distort financial metrics |
| Source preservation | Dropped records alter totals and prevent audit reconciliation |
| SCD current/validity checks | Multiple current rows or overlapping validity windows can duplicate historical attribution |

The supplied evidence archive contains `dbt_tests_62_passed.png`, staged run screenshots, reconciliation evidence, Q1–Q3 results, and partial DAG and SCD screenshots. Retain these and add complete lineage and snapshot evidence where required by the final rubric.

## 9. Analytical SQL and Power BI report

### SQL analysis

| Query | Method | Question |
|---|---|---|
| `q1_customer_frequency.sql` | Customer-level CTE, left join and `DENSE_RANK()` | Which cities have the highest delivered order frequency per registered customer? |
| `q2_cumulative_value.sql` | Monthly aggregation and cumulative `SUM() OVER` | How much does excluding unusual quantities affect gross ordered value? |
| `q3_cuisine_performance.sql` | Month/cuisine grid and partitioned `LAG()` | How does reported gross value change month to month by recorded order restaurant cuisine? |

These SQL files use dbt Jinja `ref()` expressions. They need dbt compilation or adaptation to qualified DuckDB table names before execution in a plain SQL client. Their result tables are documented in the Milestone 3 report.

### Dashboard setup

The two-page report `MetroEats_Final_Dashboard.pbix` connects to the seven marts in `metroeats.duckdb` through the 64-bit DuckDB ODBC driver. Use the local database's actual path, not the in-memory database. The connection used a read-only database connection string of the following form:

```text
Driver={DuckDB Driver};Database=<absolute local path to metroeats.duckdb>;access_mode=READ_ONLY;
```

In Power BI Desktop, select Get Data > ODBC and configure the path as necessary. Use the existing report for viewing the imported model; a refresh on another computer requires a compatible database and driver. Close database-writing processes before refreshing if a file lock occurs.

The report-wide date filter is `dim_date[year_number] = 2024`.

| Page | Visuals |
|---|---|
| Business Performance | Monthly reported and outlier-excluded gross value comparison; reported gross value, outlier-excluded gross value, outlier contribution percentage and delivered orders KPI cards |
| Customer & Cuisine Analysis | Average delivered orders per customer by city; annual outlier-excluded gross value by catalog cuisine; interactive customer city dropdown |

The city slicer was tested by selecting Austin: the customer chart showed Austin only (10.20), and the cuisine chart updated, with BBQ ahead of pizza. The slicer was returned to All for the saved report.

### KPI definitions

| KPI | Calculation |
|---|---|
| Delivered Orders | Distinct `order_id` in `fct_orders`, restricted to delivered status |
| Reported Gross Value | Sum of `gross_ordered_value` in `fct_order_lines`, restricted to delivered status |
| Outlier-Excluded Gross Value | Reported gross value restricted to rows with quantity other than 99 in the Power BI measure |
| Outlier Contribution % | (Reported gross value − outlier-excluded gross value) / reported gross value |
| Registered Customers | Distinct current customer IDs |
| Average Orders per Customer | Delivered orders attached to current customer versions divided by registered customers, under the selected filters |

The current-version restriction preserves consistency with the existing Q1 SQL but excludes orders attached to expired customer versions. A production definition must deliberately address all historical customer versions and the eligible customer population for each reporting period. The date filter limits delivered orders but does not itself restrict the customer denominator to customers registered by a historical reporting cutoff.

### Results and interpretation (2024)

| Metric | Milestone 3 SQL reference value |
|---|---:|
| Reported gross ordered value | 150,019.10 |
| Outlier-excluded gross ordered value | 78,722.27 |
| Difference | 71,296.83 |
| Outlier contribution | 47.53% |
| Delivered orders attached to the Q1 current customer population (sum of city totals) | 2,113 |

The Power BI cards display approximately 150.02K, 79K, 47.53% and 2K, respectively. The precise order KPI should be reconciled against the order-level SQL because Q1 uses current customer versions. The Power BI outlier measure uses quantity <> 99; the SQL measure uses the unusual-quantity flag. Check that the two rules select the same rows before relying on equivalence in future extracts.

Seattle has the highest average delivered orders per registered customer (11.38); Phoenix has the lowest (9.65). Austin has the highest order volume within the Q1 city summary (408) but ranks seventh for frequency (10.20). These are engagement measures, not proof of satisfaction or retention.

October has the largest monthly outlier share (67.78%) in the Q2 SQL results. The large difference between reported and adjusted totals shows why unusual quantities require investigation rather than silent deletion. Adjusted gross value is a sensitivity analysis, not independently verified revenue.

In the current dashboard, pizza ranks first by annual outlier-excluded **catalog** cuisine with all cities selected. In contrast, Q3 SQL analyzes monthly changes in **recorded order restaurant** cuisine using reported gross value (including unusual quantities). The SQL found large absolute swings for salads. These are distinct analyses and should not be presented as a direct reproduction of each other. If the final assignment requires the dashboard to reproduce Q3 specifically, the cuisine visual needs to be revised to use recorded restaurant cuisine, month and the Q3 metric.

## 10. Limitations and improvement opportunities

- The extract contains 62 lines with quantity 99. Their exclusion is a sensitivity rule, not proof of invalid transactions. Retain the original values and flag them for investigation.
- The source includes 4,883 order-line disagreements between recorded and catalog restaurants. Keep both attribution roles and obtain business clarification before using cuisine results for operational decisions.
- Customer city discrepancies, pre-signup activity, pre-hire activity, duplicate records and missing discounts are tracked rather than treated as verified facts. The original source data remains auditable.
- Source row IDs and line keys are stable only within the fixed extract. A production source should supply durable line identifiers.
- The customer snapshot cannot reconstruct unobserved pre-snapshot history. Current customer frequency should not be interpreted as lifetime retention or point-in-time cohort performance.
- The date dimension includes a partial 2025 period, so this dashboard focuses on the complete 2024 calendar year. The source does not provide delivery-duration events, cancellation reasons or a specified currency.
- No causal conclusions about promotions, satisfaction or staffing requirements can be established from these descriptive analyses alone.

## 11. Evolution across milestones

Milestone 1 profiled the denormalized extract, identified anomalies and normalized the operational representation. Milestone 2 compared analytical queries and exposed grain-related duplication, including repeated tips and high reported values associated with unusual quantities. Milestone 3 created separate order and line facts, conformed dimensions, a Type 2 customer snapshot and dbt quality controls. Milestone 4 brings those marts into Power BI for interactive reporting. Normalization improves operational consistency, while the dimensional design reduces repeated analytical joins and makes shared business context explicit.

## 12. Evidence and privacy

Keep the Power BI `.pbix` file as the interactive deliverable. A PDF export and dashboard screenshots can supplement it when requested. The ERD, design documentation, constrained DDL, analytical SQL, test and reconciliation evidence, and repository should accompany the report as required by the assignment instructions.

Do not commit or publicly share raw customer records, personal identifiers, database files containing customer data, or credentials. The starter README states that `data/` is ignored by Git; verify `.gitignore` and repository history before pushing additional artifacts. Review screenshots and the imported Power BI file for sensitive fields before sharing. Share course data only through the authorized submission channel.

## References

- Kimball, R., & Ross, M. (2013). *The data warehouse toolkit: The definitive guide to dimensional modeling* (3rd ed.). Wiley.
- *MetroEats food-delivery marketplace* [Data set]. (n.d.). Unpublished course material.
- MetroEats Milestone 1 profiling and normalization, Milestone 2 analytical SQL, Milestone 3 design report and SQL/evidence, and Milestone 4 Power BI report (project artifacts).
