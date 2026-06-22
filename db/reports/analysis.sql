CREATE OR REPLACE FUNCTION get_monthly_complaint_trend()
RETURNS TABLE(
    year_month VARCHAR,
    total_complaints INTEGER,
    resolved INTEGER,
    pending INTEGER
) AS $$
SELECT 
    TO_CHAR(c.submission_timestamp, 'YYYY-MM') as year_month,
    COUNT(*) as total_complaints,
    COUNT(CASE WHEN c.current_status = 'RESOLVED' THEN 1 END)::INTEGER as resolved,
    COUNT(CASE WHEN c.current_status != 'RESOLVED' THEN 1 END)::INTEGER as pending
FROM complaint c
GROUP BY TO_CHAR(c.submission_timestamp, 'YYYY-MM')
ORDER BY year_month DESC;
$$ LANGUAGE SQL;

CREATE OR REPLACE FUNCTION get_agency_complaint_trend(p_agency_id INTEGER)
RETURNS TABLE(
    year_month VARCHAR,
    complaints_count INTEGER
) AS $$
SELECT 
    TO_CHAR(c.submission_timestamp, 'YYYY-MM') as year_month,
    COUNT(*)::INTEGER as complaints_count
FROM complaint c
JOIN complaint_target ct ON c.tracking_id = ct.tracking_id
WHERE ct.agency_id = p_agency_id
GROUP BY TO_CHAR(c.submission_timestamp, 'YYYY-MM')
ORDER BY year_month DESC;
$$ LANGUAGE SQL;

CREATE OR REPLACE FUNCTION get_problematic_agencies(p_min_complaints INTEGER DEFAULT 2)
RETURNS TABLE(
    agency_name VARCHAR,
    agency_type VARCHAR,
    total_complaints INTEGER,
    resolution_rate NUMERIC
) AS $$
SELECT 
    ga.agency_name,
    ga.agency_type,
    COUNT(DISTINCT ct.tracking_id)::INTEGER as total_complaints,
    ROUND(100.0 * COUNT(DISTINCT CASE WHEN c.current_status = 'RESOLVED' THEN ct.tracking_id END) / 
        COUNT(DISTINCT ct.tracking_id), 2) as resolution_rate
FROM government_agency ga
LEFT JOIN complaint_target ct ON ga.agency_id = ct.agency_id
LEFT JOIN complaint c ON ct.tracking_id = c.tracking_id
GROUP BY ga.agency_id, ga.agency_name, ga.agency_type
HAVING COUNT(DISTINCT ct.tracking_id) >= p_min_complaints
ORDER BY COUNT(DISTINCT ct.tracking_id) DESC;
$$ LANGUAGE SQL;

CREATE OR REPLACE FUNCTION get_service_type_analysis()
RETURNS TABLE(
    service_type VARCHAR,
    total_complaints INTEGER,
    resolved INTEGER,
    pending INTEGER
) AS $$
SELECT 
    c.service_type,
    COUNT(*)::INTEGER as total_complaints,
    COUNT(CASE WHEN c.current_status = 'RESOLVED' THEN 1 END)::INTEGER as resolved,
    COUNT(CASE WHEN c.current_status != 'RESOLVED' THEN 1 END)::INTEGER as pending
FROM complaint c
GROUP BY c.service_type
ORDER BY total_complaints DESC;
$$ LANGUAGE SQL;

CREATE OR REPLACE FUNCTION compare_regional_performance()
RETURNS TABLE(
    region_classification VARCHAR,
    total_complaints INTEGER,
    resolved_complaints INTEGER,
    resolution_rate NUMERIC
) AS $$
SELECT 
    ga.region_classification,
    COUNT(DISTINCT ct.tracking_id)::INTEGER as total_complaints,
    COUNT(DISTINCT CASE WHEN c.current_status = 'RESOLVED' THEN ct.tracking_id END)::INTEGER as resolved_complaints,
    ROUND(100.0 * COUNT(DISTINCT CASE WHEN c.current_status = 'RESOLVED' THEN ct.tracking_id END) / 
        COUNT(DISTINCT ct.tracking_id), 2) as resolution_rate
FROM government_agency ga
LEFT JOIN complaint_target ct ON ga.agency_id = ct.agency_id
LEFT JOIN complaint c ON ct.tracking_id = c.tracking_id
GROUP BY ga.region_classification
ORDER BY resolution_rate DESC;
$$ LANGUAGE SQL;
