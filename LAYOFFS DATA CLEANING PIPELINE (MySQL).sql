-- ============================================================
-- DATA CLEANING PROJECT
-- STEPS:
-- 1. Remove Duplicates
-- 2. Standarize Data
-- 3. Handle Null or Blank Values
-- 4. Remove Uneccessary Columns
-- ============================================================


-- ============================================================
-- 1. Creating Staging Tables
-- Create a copy of the raw data for cleaning
-- Keeps the original data untouched
-- ============================================================

CREATE TABLE layoffs_staging 
LIKE layoffs;

INSERT INTO layoffs_staging
SELECT *
FROM layoffs;

SELECT *
FROM layoffs_staging;



-- ============================================================
-- 2. Removing Duplicates
-- Uses ROW_NUMBER() to flag duplicate rows
-- Moves data into a new table with row numbers
-- Deletes rows where row_num > 1 (duplicates)
-- ============================================================

WITH duplicate_cte AS (
	SELECT *,
		ROW_NUMBER() OVER(
			PARTITION BY company, location, industry,
            total_laid_off, percentage_laid_off,
            `date`, stage, country, funds_raised_millions) AS row_num
	FROM layoffs_staging
)
SELECT *
FROM duplicate_cte
WHERE row_num > 1; -- Shows duplicates before removal

CREATE TABLE `layoffs_staging2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` INT 
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO layoffs_staging2
	SELECT *,
		ROW_NUMBER() OVER(
			PARTITION BY company, location, industry,
			total_laid_off, percentage_laid_off,
			`date`, stage, country, funds_raised_millions) AS row_num
	FROM layoffs_staging;

DELETE
FROM layoffs_staging2
WHERE row_num > 1;

-- Verification: Ensure no duplicates remain
SELECT *
FROM layoffs_staging2;



-- ============================================================
-- 3. Standarize Data
-- Cleans company names (trimming spaces)
-- Normalizes industry names (e.g., "Cryptocurrency --> "Crypto")
-- Fixes inconsistent country names (e.g., "United States." --> "United States")
-- Converts data columns from text to DATE format
-- ============================================================

-- Trim Extra Spaces
UPDATE layoffs_staging2
SET company = TRIM(company);

-- Verification
SELECT company
FROM layoffs_staging2
WHERE compant LIKE ' %' OR company LIKE '% ';


-- Standardize Industry Values
UPDATE layoffs_staging2
SET industry = 'Crypto'
WHERE industry LIKE 'Crypto%';

-- Verification
SELECT DISTINCT industry
FROM layoffs_staging2;


-- Cleaning Country Column
UPDATE layoffs_staging2
SET country = TRIM(TRAILING '.' FROM country)
WHERE country LIKE 'United States%';

-- Verification
SELECT DISTINCT country
FROM layoffs_staging2
ORDER BY 1;


-- Converting Text Dates Into Proper DATE Type
UPDATE layoffs_staging2
SET `date` = STR_TO_DATE(`date`, '%m/%d/%Y');

ALTER TABLE layoffs_staging2
MODIFY COLUMN `date` DATE;

-- Verification
SELECT `date`
FROM layoffs_staging2;



-- ============================================================
-- 4. Null Or Blank Values
-- Replaces blank strings with NULL
-- Fills in missong industry values using self-join
-- Deletes rows with no useful data
-- ============================================================

-- Standarize Blanks as NULL
UPDATE layoffs_staging2
SET industry = NULL
WHERE industry = '';

-- Verification
SELECT *
FROM layoffs_staging2
WHERE industry = '';


-- Fill Missing Industries By Matching Company + Location
UPDATE layoffs_staging2 AS t1
JOIN layoffs_staging2 AS t2
	ON t1.company = t2.company
SET t1.industry = t2.industry
WHERE t1.industry IS NULL
	AND t2.industry IS NOT NULL;
    
-- Verfication
SELECT *
FROM layoffs_staging2
WHERE industry IS NULL
	OR industry = '';
    
    
-- Remove Data With Difficult Acquisition
DELETE
FROM layoffs_staging2
WHERE total_laid_off IS NULL
	AND percentage_laid_off IS NULL;

-- Verification
SELECT *
FROM layoffs_staging2;


-- Remove Uneccessary Columns
ALTER TABLE layoffs_staging2
DROP COLUMN row_num;



-- ============================================================
-- Final check
-- Display the full table
-- ============================================================

SELECT *
FROM layoffs_staging2;















