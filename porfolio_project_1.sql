create database portfolio_project1;


select *
from coviddeaths_mysql_ready
order by 3,4;


Q1--select data that we are going to uesing

select date,total_cases, location,new_cases,total_deaths,population
from coviddeaths_mysql_ready
order by 1,2

Q2--loking at totatl cases vs total death

select date,total_cases, location,new_cases,total_deaths,population,(total_deaths/total_cases)*100 as deathpercentage
from coviddeaths_mysql_ready
where location like '%desh%'
order by 1,3

Q3-- sshows how many percenteng of population got covid

select date,total_cases, location,new_cases,total_deaths,population,(total_cases/population)*100 as deathpercentage
from coviddeaths_mysql_ready
where location like '%desh%'
order by 1,3

Q4--Looking at countries with higest infection rate compeare to population

SELECT
    location,
    population,
    MAX(total_cases) AS highest_total_cases,
    MAX(new_cases) AS highest_new_cases,
    MAX(total_deaths) AS highest_total_deaths,
    (MAX(total_cases) / population) * 100 AS case_percentage,
    (MAX(total_deaths) / MAX(total_cases)) * 100 AS death_percentage
FROM coviddeaths_mysql_ready
WHERE location LIKE '%desh%'
GROUP BY location, population
ORDER BY location, population desc


Q5--showing country with highest death count per population

SELECT
    location,
    MAX(total_deaths) AS highest_total_death
FROM coviddeaths_mysql_ready
GROUP BY location
ORDER BY highest_total_death DESC;

Q5-- let's break down things by continent

   select
   continent,
    MAX(total_deaths) AS highest_total_death
FROM coviddeaths_mysql_ready
GROUP BY continent
ORDER BY highest_total_death DESC;

Q6-- glubal number
 
SELECT
    date,
    SUM(new_deaths) AS highest_new_death,
    SUM(CAST(new_deaths AS SIGNED)) AS total_death,
    (SUM(CAST(new_deaths AS SIGNED)) / SUM(new_cases)) * 100 AS death_percentage
FROM coviddeaths_mysql_ready
WHERE continent IS NOT NULL
 GROUP BY date
ORDER BY 1, 2 DESC;

Q7-- total global number

SELECT
    
    SUM(new_deaths) AS highest_new_death,
    SUM(CAST(new_deaths AS SIGNED)) AS total_death,
    (SUM(CAST(new_deaths AS SIGNED)) / SUM(new_cases)) * 100 AS death_percentage
FROM coviddeaths_mysql_ready
WHERE continent IS NOT NULL
 -- GROUP BY date
ORDER BY 1, 2 DESC;
 
Q8-- looking at total population vs vaccination 
 
 SELECT
    d.continent,
    d.location,
    d.date,
    d.population,
    v.new_vaccinations,

    SUM(CAST(v.new_vaccinations AS UNSIGNED))
    OVER (
        PARTITION BY d.location
        ORDER BY d.date
    ) AS rollingpeople

FROM coviddeaths_mysql_ready d

JOIN covidvaccinations_mysql_ready v
    ON d.location = v.location
    AND d.date = v.date

WHERE d.continent IS NOT NULL

ORDER BY 1, 2 DESC;



Q9-- use cTe

WITH popvsvac AS
(
    SELECT
        d.continent,
        d.location,
        d.date,
        d.population,
        v.new_vaccinations,

        SUM(CAST(v.new_vaccinations AS UNSIGNED))
        OVER (
            PARTITION BY d.location
            ORDER BY d.date
        ) AS rollingpeople

    FROM coviddeaths_mysql_ready d

    JOIN covidvaccinations_mysql_ready v
        ON d.location = v.location
        AND d.date = v.date

    WHERE d.continent IS NOT NULL
)

SELECT *,
       (rollingpeople / population) * 100 AS vaccination_percentage
FROM popvsvac;

Q10-- Temp table

WITH popvsvac AS
(
    SELECT
        d.continent,
        d.location,
        d.date,
        d.population,
        v.new_vaccinations,

        SUM(CAST(v.new_vaccinations AS UNSIGNED))
        OVER (
            PARTITION BY d.location
            ORDER BY d.date
        ) AS rollingpeople

    FROM coviddeaths_mysql_ready d

    JOIN covidvaccinations_mysql_ready v
        ON d.location = v.location
        AND d.date = v.date

    WHERE d.continent IS NOT NULL
)

SELECT *,
       (rollingpeople / population) * 100 AS vaccination_percentage
FROM popvsvac;