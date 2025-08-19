select * 
from PortfolioProject..CovidDeaths$
order by 3,4

ALTER TABLE PortfolioProject..CovidDeaths$
ALTER COLUMN population FLOAT;

select Location, date, total_cases, new_cases, total_deaths, population 
from PortfolioProject..CovidDeaths$
order by 1,2



-- Total Cases vs Total Deaths
-- Shows the likelihood of dying if you contract covid in your country
select Location, date, total_cases, total_deaths, round((total_deaths / total_cases),4)*100 as 'Death %'
from PortfolioProject..CovidDeaths$
where location like '%states%'
order by 1,2


-- Total cases vs Population
-- Shows what % of population got covid (in US)
select Location, date, total_cases, total_deaths, round((total_cases / population),4)*100 as 'Population %'
from PortfolioProject..CovidDeaths$
where location = 'United States' 
order by 1,2


-- Countries w/ highest infection rate compared to population
select Location, population, max(total_cases) as HighestInfectionCount, max((total_cases / population))*100 as PercentageOfPopAffected
from PortfolioProject..CovidDeaths$
Group by population, location
order by PercentageOfPopAffected desc

-- Countries w/ highest death rate compared to population
select Location, population, max(total_deaths) as HighestDeathCount, round(max((total_deaths / population)),4)*100 as PercentageOfPopulationWhoDied
from PortfolioProject..CovidDeaths$
Group by population, location
order by PercentageOfPopulationWhoDied desc


		---- Global -----

-- Highest daily death percentage compared to population
select date, sum(new_cases), sum(cast(new_deaths as int)), sum(cast(new_deaths as int))/sum(new_cases)*100 as DeathPercentage
from PortfolioProject..CovidDeaths$
where continent is NOT NULL
Group by date
order by DeathPercentage DESC

-- Total Pop vs Vaccinations (Rolling total by Location)
select d.continent, d.location, d.date, d.population, v.new_vaccinations, sum(convert(int, v.new_vaccinations)) OVER (Partition by d.location order by d.location, d.date) RollingTotalVac,

from PortfolioProject..CovidDeaths$ d join PortfolioProject..CovidVaccinations$ v
	ON d.location = v.location
	AND d.date = v.date
where d.continent is NOT NULL
order by 2,3

-- Using CTE

with PopVsVac (continent, location, date, population, new_vaccinations, RollingTotalVac)
as
(
select d.continent, d.location, d.date, d.population, v.new_vaccinations, sum(convert(int, v.new_vaccinations)) OVER (Partition by d.location order by d.location, d.date) RollingTotalVac
--,(RollingTotalVac/d.population)*100
from PortfolioProject..CovidDeaths$ d join PortfolioProject..CovidVaccinations$ v
	ON d.location = v.location
	AND d.date = v.date
where d.continent is NOT NULL
--order by 2,3 
)
select *, round((RollingTotalVac/population),3)*100
from PopVsVac



-- Temp Table
create table #PercentPopVaccinated
(
continent nvarchar(255), 
location nvarchar(255),
date datetime,
population numeric,
new_vaccinations numeric,
RollingTotalVac numeric
)

insert into #PercentPopVaccinated
select d.continent, d.location, d.date, d.population, v.new_vaccinations, sum(convert(int, v.new_vaccinations)) OVER (Partition by d.location order by d.location, d.date) RollingTotalVac
--,(RollingTotalVac/d.population)*100
from PortfolioProject..CovidDeaths$ d join PortfolioProject..CovidVaccinations$ v
	ON d.location = v.location
	AND d.date = v.date
where d.continent is NOT NULL

select *, (RollingTotalVac/population)*100
from #PercentPopVaccinated


-- Creating view

create view PercentPopVaccinated as 
select d.continent, d.location, d.date, d.population, v.new_vaccinations, sum(convert(int, v.new_vaccinations)) OVER (Partition by d.location order by d.location, d.date) RollingTotalVac
--,(RollingTotalVac/d.population)*100
from PortfolioProject..CovidDeaths$ d join PortfolioProject..CovidVaccinations$ v
	ON d.location = v.location
	AND d.date = v.date
where d.continent is NOT NULL


select *, (RollingTotalVac/population)*100
from PercentPopVaccinated