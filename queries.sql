-- queries_5nf.sql
-- Tip: Most users can query the pre-joined view v_offerings (no JOINs needed).

-- 1) Province-wise distribution
SELECT province, COUNT(*) AS offering_count
FROM v_offerings
GROUP BY province
ORDER BY offering_count DESC;

-- 2) Top affiliated universities
SELECT affiliated_university, COUNT(*) AS offering_count
FROM v_offerings
GROUP BY affiliated_university
ORDER BY offering_count DESC
LIMIT 10;

-- 3) Ownership distribution
SELECT ownership, COUNT(*) AS offering_count
FROM v_offerings
GROUP BY ownership
ORDER BY offering_count DESC;

-- 4) Program category comparison
SELECT program_category, COUNT(*) AS offering_count
FROM v_offerings
GROUP BY program_category
ORDER BY offering_count DESC;

-- 5) Top districts
SELECT district, COUNT(*) AS offering_count
FROM v_offerings
GROUP BY district
ORDER BY offering_count DESC
LIMIT 10;

-- 6) Average fee by affiliation
SELECT affiliated_university, ROUND(AVG(total_fee_npr), 0) AS avg_fee_npr
FROM v_offerings
WHERE total_fee_npr IS NOT NULL
GROUP BY affiliated_university
ORDER BY avg_fee_npr DESC;

-- 7) Fee ranges (easy to interpret)
SELECT
  CASE
    WHEN total_fee_npr <= 400000 THEN '≤ 4 lakh'
    WHEN total_fee_npr <= 600000 THEN '4–6 lakh'
    WHEN total_fee_npr <= 800000 THEN '6–8 lakh'
    WHEN total_fee_npr <= 1000000 THEN '8–10 lakh'
    WHEN total_fee_npr <= 1200000 THEN '10–12 lakh'
    WHEN total_fee_npr <= 1400000 THEN '12–14 lakh'
    ELSE '≥ 14 lakh'
  END AS fee_range,
  COUNT(*) AS offering_count
FROM v_offerings
WHERE total_fee_npr IS NOT NULL
GROUP BY fee_range
ORDER BY offering_count DESC;
