#  COVID-19 Data Exploration with SQL

A SQL portfolio project that explores global COVID-19 deaths and vaccination data using **MySQL**. The goal is to turn raw data into clear insights about infection rates, death rates, and vaccination progress, with a focus on **Bangladesh** and a global comparison.

---

 Project Structure

```
├── covid_data_exploration.sql   # All queries (well commented)
├── README.md
└── images/                      # Screenshots of query results
```

##  Dataset

- **Source:** [Our World in Data, COVID-19 dataset](https://ourworldindata.org/covid-deaths)
- **Tables used:**
  - `coviddeaths_mysql_ready`: cases, deaths, population by country and date
  - `covidvaccinations_mysql_ready`: vaccination data by country and date

##  Questions Answered

| # | Question | Technique |
|---|----------|-----------|
| 1 | Which data columns are needed for analysis? | `SELECT`, `ORDER BY` |
| 2 | What is the death percentage among confirmed cases in Bangladesh? | Calculated column |
| 3 | What percentage of Bangladesh's population got infected? | Calculated column |
| 4 | Which countries have the highest infection rate vs population? | `GROUP BY`, `MAX` |
| 5 | Which countries have the highest death count? | `GROUP BY`, `CAST` |
| 6 | How do death counts break down by continent? | Subquery |
| 7 | What are the global daily new cases, deaths and death %? | `SUM`, `NULLIF` |
| 8 | What are the overall global totals? | Aggregate functions |
| 9 | How many people were vaccinated over time in each country? | `JOIN`, Window function |
| 10 | What % of the population was vaccinated over time? | **CTE** |
| 11 | Same calculation stored for reuse | **Temp Table** |
| 12 | Data prepared for dashboards | **View** |

##  SQL Skills Demonstrated

- Joins across two tables (deaths and vaccinations)
- Aggregate functions: `SUM`, `MAX`
- `GROUP BY` / `ORDER BY` / `WHERE`
- Window functions: `SUM() OVER (PARTITION BY ... ORDER BY ...)`
- Common Table Expressions (CTEs)
- Temporary tables
- Views
- Data type casting (`CAST`) and safe division (`NULLIF`)
- Data cleaning: removing continent/world aggregate rows to avoid double counting

## Sample Results

> Add your screenshots to the `images/` folder and update the file names below.

**Bangladesh: Death Percentage (Q2)**
![Death percentage](images/q2_death_percentage.png)

**Highest Death Count by Country (Q5)**
![Highest death count](images/q5_highest_deaths.png)

**Rolling Vaccination Percentage (Q10)**
![Vaccination percentage](images/q10_vaccination_percentage.png)

##  Key Insights

> Replace the placeholders with your real findings from the output.

- Bangladesh's peak infection rate reached **X%** of the population.
- Bangladesh's death percentage among confirmed cases was about **X%**.
- The country with the highest total death count was **X**.
- Globally, the overall death percentage was about **X%**.

## Notes & Limitations

- `rolling_people_vaccinated` is a running total of **vaccine doses**, not unique people, so the percentage can exceed 100% in countries with booster campaigns.
- Reported cases depend on each country's testing capacity, so infection rates are likely underestimated.
- Rows with an empty/NULL `continent` are aggregates (World, Asia, etc.) and are excluded from country-level queries.

# How to Run

1. Install MySQL and MySQL Workbench.
2. Import the two CSV files as tables `coviddeaths_mysql_ready` and `covidvaccinations_mysql_ready` (Table Data Import Wizard).
3. Open `covid_data_exploration.sql` and run the queries one by one.

## Contact

**[Mottasim Billah Tamim]**
 [LinkedIn](https://linkedin.com/in/your-profile) | tamimmb96@gmail.com

 If you found this useful, feel free to star the repo!
