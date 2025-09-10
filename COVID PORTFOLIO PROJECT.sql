
SELECT *
FROM PortfolioProject.dbo.['COVID 19 DEATHS]
Where continent is not NULL
ORDER BY 3,4 

--SELECT *
--FROM PortfolioProject..['COVID 19 VACCINATIONS]
--ORDER BY 3,4

-- Select Data that we are going to be using

Select Location, date, total_cases, new_cases, total_deaths, population
From PortfolioProject..['COVID 19 DEATHS]
Order By 1,2


-- Looking at Total Cases Vs Total Deaths
-- Shows Likelihood of dying if you contract covid in your country

Select Location, date, total_cases, total_deaths, (total_deaths / NULLIF (total_cases,0))*100 AS DeathPercentage
From PortfolioProject..['COVID 19 DEATHS]
Where Location like '%Myanmar%'
Order By 1,2


-- Looking at Total cases vs Population
-- Shows what percentage of population got Covid

Select Location, date, total_cases, Population, (total_deaths / NULLIF (Population,0))*100 AS DeathPercentage
From PortfolioProject..['COVID 19 DEATHS]
-- Where Location like '%Myanmar%'
Order By 1,2


-- Looking at Countries with Highest Infection Rate Compared to Population

Select Location, Population, MAX(total_cases) as HighestInfectionCount, MAX((total_cases / NULLIF (Population,0)))*100 AS PercentPopulationInfected
From PortfolioProject..['COVID 19 DEATHS]
-- Where Location like '%Myanmar%'
Group By Location, Population
Order By PercentPopulationInfected desc

-- Showing Countries with Highest Death Count per Population

Select Location, MAX(total_deaths) as TotalDeathCount
From PortfolioProject..['COVID 19 DEATHS]
-- Where Location like '%Myanmar%'
Where continent is not NULL
Group By Location
Order By TotalDeathCount desc

-- LET'S BREAK THINGS DOWN BY CONTINENT

Select continent, MAX(total_deaths) as TotalDeathCount
From PortfolioProject..['COVID 19 DEATHS]
-- Where Location like '%Myanmar%'
Where continent is not NULL
Group By continent
Order By TotalDeathCount desc

-- Showing continent with the highest death count per population 

Select continent, MAX(total_deaths) as TotalDeathCount
From PortfolioProject..['COVID 19 DEATHS]
-- Where Location like '%Myanmar%'
Where continent is not NULL
Group By continent
Order By TotalDeathCount desc


-- GLOBAL NUMBERS

Select SUM(new_cases) as TotalNewCases, SUM(new_deaths) as TotalNewDeaths, SUM(NULLIF (new_deaths,0))/SUM(NULLIF(new_cases,0))*100 as DeathPrecentage
From PortfolioProject..['COVID 19 DEATHS]
-- Where Location like '%Myanmar%'
Where continent is not NULL
--Group By date
Order By 1,2

-- Looking at Total Population vs Vaccinations

With PopvsVac (continent, location, date, population, new_tests, TotalNewTests)
as
(
Select dea.continent, dea.location, dea.date, dea.population, vac.new_tests, SUM(CONVERT(INT,vac.new_tests,0)) OVER (Partition by dea.location Order By dea.location, dea.date) AS TotalNewTests
From PortfolioProject..['COVID 19 DEATHS] dea
JOIN PortfolioProject..['COVID 19 VACCINATIONS] vac
	ON dea.Location = vac.Location
	and dea.date = vac.date
WHERE dea.continent is not NULL
--ORDER by 2,3
)
select *, (TotalNewTests/population)*100
From PopvsVac


-- USE CTE
-- TEMP TABLE

DROP TABLE IF EXISTS #PercentPopulationVaccinated
CREATE TABLE #PercentPopulationVaccinated
(
continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric,
New_tests numeric,
TotalNewTests numeric
)


INSERT INTO #PercentPopulationVaccinated
Select dea.continent, dea.location, dea.date, dea.population, vac.new_tests, SUM(CONVERT(INT,vac.new_tests,0)) OVER (Partition by dea.location Order By dea.location, dea.date) AS TotalNewTests
From PortfolioProject..['COVID 19 DEATHS] dea
JOIN PortfolioProject..['COVID 19 VACCINATIONS] vac
	ON dea.Location = vac.Location
	and dea.date = vac.date
--WHERE dea.continent is not NULL
--ORDER by 2,3

Select *,  (TotalNewTests/population)*100
From #PercentPopulationVaccinated

-- Creating View to store data for Later visualizaions 

Create View PercentPopulationVaccinated as
Select dea.continent, dea.location, dea.date, dea.population, vac.new_tests, SUM(CONVERT(INT,vac.new_tests,0)) OVER (Partition by dea.location Order By dea.location, dea.date) AS TotalNewTests
From PortfolioProject..['COVID 19 DEATHS] dea
JOIN PortfolioProject..['COVID 19 VACCINATIONS] vac
	ON dea.Location = vac.Location
	and dea.date = vac.date
WHERE dea.continent is not NULL
--ORDER by 2,3

Select *
From PercentPopulationVaccinated