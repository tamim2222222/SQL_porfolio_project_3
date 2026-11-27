

CREATE DATABASE IF NOT EXISTS portfolio_project1;
USE portfolio_project1;


-- ---------------------------------------------------------------
-- 0. Quick look at the raw data
-- ---------------------------------------------------------------
SELECT *
FROM coviddeaths_mysql_ready
ORDER BY 3, 4
LIMIT 100;


-- ---------------------------------------------------------------
-- Q1. Select the data we are going to use
-- ---------------------------------------------------------------
SELECT
    location,
    date,
    total_cases,
    new_cases,
    total_deaths,
    population
FROM coviddeaths_mysql_ready
WHERE continent IS NOT NULL AND continent <> ''
ORDER BY location, date;


-- ---------------------------------------------------------------
-- Q2. Total Cases vs Total Deaths (Bangladesh)
--     Shows the likelihood of dying if you contract COVID
-- ---------------------------------------------------------------
SELECT
    location,
    date,
    total_cases,
    total_deaths,
    (total_deaths / total_cases) * 100 AS death_percentage
FROM coviddeaths_mysql_ready
WHERE location = 'Bangladesh'
  AND total_cases IS NOT NULL
ORDER BY date;


-- ---------------------------------------------------------------
-- Q3. Total Cases vs Population (Bangladesh)
--     Shows what percentage of the population got COVID
-- ---------------------------------------------------------------
SELECT
    location,
    date,
    population,
    total_cases,
    (total_cases / population) * 100 AS infection_percentage
FROM coviddeaths_mysql_ready
WHERE location = 'Bangladesh'
  AND total_cases IS NOT NULL
ORDER BY date;


-- ---------------------------------------------------------------
-- Q4. Countries with the highest infection rate vs population
-- ---------------------------------------------------------------
SELECT
    location,
    population,
    MAX(total_cases)                        AS highest_infection_count,
    MAX(total_cases / population) * 100     AS percent_population_infected
FROM coviddeaths_mysql_ready
WHERE continent IS NOT NULL AND continent <> ''
GROUP BY location, population
ORDER BY percent_population_infected DESC;


-- ---------------------------------------------------------------
-- Q5. Countries with the highest death count
-- ---------------------------------------------------------------
SELECT
    location,
    MAX(CAST(total_deaths AS UNSIGNED)) AS total_death_count
FROM coviddeaths_mysql_ready
WHERE continent IS NOT NULL AND continent <> ''
GROUP BY location
ORDER BY total_death_count DESC;


-- ---------------------------------------------------------------
-- Q6. Break things down by continent
--     Highest death count per continent
--     (sum of each country's maximum, so countries are not
--      double counted)
-- ---------------------------------------------------------------
SELECT
    continent,
    SUM(country_max_deaths) AS total_death_count
FROM (
    SELECT
        continent,
        location,
        MAX(CAST(total_deaths AS UNSIGNED)) AS country_max_deaths
    FROM coviddeaths_mysql_ready
    WHERE continent IS NOT NULL AND continent <> ''
    GROUP BY continent, location
) AS country_totals
GROUP BY continent
ORDER BY total_death_count DESC;


-- ---------------------------------------------------------------
-- Q7. Global numbers by date
-- ---------------------------------------------------------------
SELECT
    date,
    SUM(new_cases)                                    AS total_new_cases,
    SUM(new_deaths)                                   AS total_new_deaths,
    (SUM(new_deaths) / NULLIF(SUM(new_cases), 0)) * 100 AS death_percentage
FROM coviddeaths_mysql_ready
WHERE continent IS NOT NULL AND continent <> ''
GROUP BY date
ORDER BY date;


-- ---------------------------------------------------------------
-- Q8. Total global numbers (single summary row)
-- ---------------------------------------------------------------
SELECT
    SUM(new_cases)                                    AS total_cases,
    SUM(new_deaths)                                   AS total_deaths,
    (SUM(new_deaths) / NULLIF(SUM(new_cases), 0)) * 100 AS death_percentage
FROM coviddeaths_mysql_ready
WHERE continent IS NOT NULL AND continent <> '';


-- ---------------------------------------------------------------
-- Q9. Total Population vs Vaccinations
--     Rolling count of vaccinations per country (window function)
-- ---------------------------------------------------------------
SELECT
    d.continent,
    d.location,
    d.date,
    d.population,
    v.new_vaccinations,
    SUM(CAST(v.new_vaccinations AS UNSIGNED)) OVER (
        PARTITION BY d.location
        ORDER BY d.date
    ) AS rolling_people_vaccinated
FROM coviddeaths_mysql_ready d
JOIN covidvaccinations_mysql_ready v
    ON  d.location = v.location
    AND d.date     = v.date
WHERE d.continent IS NOT NULL AND d.continent <> ''
ORDER BY d.location, d.date;


-- ---------------------------------------------------------------
-- Q10. CTE: percentage of population vaccinated over time
--      (rolling_people_vaccinated is a running total of doses,
--       so it can exceed 100% where people received multiple doses)
-- ---------------------------------------------------------------
WITH pop_vs_vac AS (
    SELECT
        d.continent,
        d.location,
        d.date,
        d.population,
        v.new_vaccinations,
        SUM(CAST(v.new_vaccinations AS UNSIGNED)) OVER (
            PARTITION BY d.location
            ORDER BY d.date
        ) AS rolling_people_vaccinated
    FROM coviddeaths_mysql_ready d
    JOIN covidvaccinations_mysql_ready v
        ON  d.location = v.location
        AND d.date     = v.date
    WHERE d.continent IS NOT NULL AND d.continent <> ''
)
SELECT
    *,
    (rolling_people_vaccinated / population) * 100 AS vaccination_percentage
FROM pop_vs_vac
ORDER BY location, date;


-- ---------------------------------------------------------------
-- Q11. Temp table: same calculation, stored for reuse
-- ---------------------------------------------------------------
DROP TEMPORARY TABLE IF EXISTS percent_population_vaccinated;

CREATE TEMPORARY TABLE percent_population_vaccinated AS
SELECT
    d.continent,
    d.location,
    d.date,
    d.population,
    v.new_vaccinations,
    SUM(CAST(v.new_vaccinations AS UNSIGNED)) OVER (
        PARTITION BY d.location
        ORDER BY d.date
    ) AS rolling_people_vaccinated
FROM coviddeaths_mysql_ready d
JOIN covidvaccinations_mysql_ready v
    ON  d.location = v.location
    AND d.date     = v.date
WHERE d.continent IS NOT NULL AND d.continent <> '';

SELECT
    *,
    (rolling_people_vaccinated / population) * 100 AS vaccination_percentage
FROM percent_population_vaccinated
ORDER BY location, date;


-- ---------------------------------------------------------------
-- Q12. View: store data for later visualizations (Tableau / Power BI)
-- ---------------------------------------------------------------
CREATE OR REPLACE VIEW percent_population_vaccinated_view AS
SELECT
    d.continent,
    d.location,
    d.date,
    d.population,
    v.new_vaccinations,
    SUM(CAST(v.new_vaccinations AS UNSIGNED)) OVER (
        PARTITION BY d.location
        ORDER BY d.date
    ) AS rolling_people_vaccinated
FROM coviddeaths_mysql_ready d
JOIN covidvaccinations_mysql_ready v
    ON  d.location = v.location
    AND d.date     = v.date
WHERE d.continent IS NOT NULL AND d.continent <> '';
