-- -- Query 1: Top companies by total layoffs
SELECT 
    company,
    SUM(total_laid_off) AS total_layoffs
FROM layoffs
WHERE total_laid_off IS NOT NULL
GROUP BY company
ORDER BY total_layoffs DESC
LIMIT 10;

-- Query 2: Industries hit hardest
SELECT 
    industry,
    SUM(total_laid_off) AS total_layoffs
FROM layoffs
WHERE total_laid_off IS NOT NULL
AND industry IS NOT NULL
GROUP BY industry
ORDER BY total_layoffs DESC;

-- Query 3: Countries with highest layoffs
SELECT 
    country,
    SUM(total_laid_off) AS total_layoffs
FROM layoffs
WHERE total_laid_off IS NOT NULL
AND industry IS NOT NULL
GROUP BY country
ORDER BY total_layoffs DESC;

-- Query 4: Monthly layoffs trend
SELECT 
    SUBSTR(date, -4) || '-' || 
    PRINTF('%02d', CAST(SUBSTR(date, 1, INSTR(date, '/') - 1) AS INTEGER)) AS month,
    SUM(total_laid_off) AS monthly_layoffs
FROM layoffs
WHERE total_laid_off IS NOT NULL
AND date IS NOT NULL
GROUP BY month
ORDER BY monthly_layoffs DESC;

-- Query 5: Layoffs by company stage
SELECT 
    stage,
    SUM(total_laid_off) AS total_layoffs
FROM layoffs
WHERE total_laid_off IS NOT NULL
AND stage IS NOT NULL
GROUP BY stage
ORDER BY total_layoffs DESC;

-- Query 6: Layoffs 100%(Full Shutdowns)
SELECT 
    company,
    industry,
    total_laid_off,
    percentage_laid_off,
    stage,
    funds_raised
FROM layoffs
WHERE CAST(percentage_laid_off AS REAL) = 1.0
ORDER BY total_laid_off DESC;

-- Query 7: Rolling 3-month layoff trend
WITH monthly AS (
    SELECT 
        SUBSTR(date, -4) || '-' || 
        PRINTF('%02d', CAST(SUBSTR(date, 1, INSTR(date, '/') - 1) AS INTEGER)) AS month,
        SUM(total_laid_off) AS monthly_total
    FROM layoffs
    WHERE total_laid_off IS NOT NULL
    AND date IS NOT NULL
    GROUP BY month
)
SELECT
    month,
    monthly_total,
    SUM(monthly_total) OVER (
        ORDER BY month
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) AS rolling_3mo
FROM monthly
ORDER BY month;

-- Query 8: Company rankings within each industry
SELECT
    company,
    industry,
    total_laid_off,
    RANK() OVER (
        PARTITION BY industry 
        ORDER BY total_laid_off DESC
    ) AS rank_in_industry
FROM layoffs
WHERE total_laid_off IS NOT NULL
AND industry IS NOT NULL
ORDER BY industry, rank_in_industry
LIMIT 40;