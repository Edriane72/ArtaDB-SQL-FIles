CREATE OR REPLACE VIEW v_agency_performance AS
SELECT 
    ga.agency_id,
    ga.agency_name,
    ga.agency_type,
    ga.region_classification,
    COUNT(DISTINCT ct.tracking_id) as total_complaints,
    COUNT(DISTINCT CASE WHEN c.current_status = 'RESOLVED' THEN ct.tracking_id END) as resolved_complaints,
    COUNT(DISTINCT CASE WHEN c.current_status = 'SUBMITTED' THEN ct.tracking_id END) as pending_complaints,
    COUNT(DISTINCT CASE WHEN c.current_status = 'AGENCY_REVIEW' THEN ct.tracking_id END) as in_review_complaints,
    ROUND(100.0 * COUNT(DISTINCT CASE WHEN c.current_status = 'RESOLVED' THEN ct.tracking_id END) / 
        NULLIF(COUNT(DISTINCT ct.tracking_id), 0), 2) as resolution_rate_percent,
    ROUND(AVG(EXTRACT(DAY FROM NOW() - c.submission_timestamp))::numeric, 1) as avg_days_to_resolve
FROM government_agency ga
LEFT JOIN complaint_target ct ON ga.agency_id = ct.agency_id
LEFT JOIN complaint c ON ct.tracking_id = c.tracking_id
GROUP BY ga.agency_id, ga.agency_name, ga.agency_type, ga.region_classification
ORDER BY total_complaints DESC;

CREATE OR REPLACE VIEW v_investigator_workload AS
SELECT 
    i.investigator_id,
    i.badge_number,
    i.full_name,
    i.department_unit,
    COUNT(DISTINCT ia.tracking_id) as assigned_complaints,
    COUNT(DISTINCT CASE WHEN c.current_status = 'RESOLVED' THEN c.tracking_id END) as resolved_cases,
    COUNT(DISTINCT CASE WHEN c.current_status != 'RESOLVED' THEN c.tracking_id END) as active_cases,
    COUNT(DISTINCT r.tracking_id) as led_resolutions
FROM investigator i
LEFT JOIN investigation_assignment ia ON i.investigator_id = ia.investigator_id
LEFT JOIN complaint c ON ia.tracking_id = c.tracking_id
LEFT JOIN resolution r ON i.investigator_id = r.lead_investigator_id
WHERE i.is_active = TRUE
GROUP BY i.investigator_id, i.badge_number, i.full_name, i.department_unit
ORDER BY assigned_complaints DESC;

CREATE OR REPLACE VIEW v_complaint_status_distribution AS
SELECT 
    c.current_status,
    COUNT(*) as count,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM complaint)::numeric, 2) as percentage,
    MIN(c.submission_timestamp) as oldest_complaint,
    MAX(c.submission_timestamp) as newest_complaint
FROM complaint c
GROUP BY c.current_status
ORDER BY count DESC;

CREATE OR REPLACE VIEW v_complaints_by_service_type AS
SELECT 
    c.service_type,
    COUNT(*) as total_complaints,
    COUNT(CASE WHEN c.current_status = 'RESOLVED' THEN 1 END) as resolved,
    COUNT(CASE WHEN c.current_status = 'AGENCY_REVIEW' THEN 1 END) as in_review,
    COUNT(CASE WHEN c.current_status = 'SUBMITTED' THEN 1 END) as pending,
    ROUND(AVG(EXTRACT(DAY FROM NOW() - c.submission_timestamp))::numeric, 1) as avg_days_pending
FROM complaint c
GROUP BY c.service_type
ORDER BY total_complaints DESC;

CREATE OR REPLACE VIEW v_regional_analysis AS
SELECT 
    ga.region_classification,
    COUNT(DISTINCT ct.tracking_id) as total_complaints,
    COUNT(DISTINCT CASE WHEN c.current_status = 'RESOLVED' THEN ct.tracking_id END) as resolved,
    COUNT(DISTINCT CASE WHEN c.current_status = 'SUBMITTED' THEN ct.tracking_id END) as pending,
    COUNT(DISTINCT ga.agency_id) as agencies_involved,
    ROUND(100.0 * COUNT(DISTINCT CASE WHEN c.current_status = 'RESOLVED' THEN ct.tracking_id END) / 
        NULLIF(COUNT(DISTINCT ct.tracking_id), 0), 2) as resolution_rate
FROM government_agency ga
LEFT JOIN complaint_target ct ON ga.agency_id = ct.agency_id
LEFT JOIN complaint c ON ct.tracking_id = c.tracking_id
GROUP BY ga.region_classification
ORDER BY total_complaints DESC;

CREATE OR REPLACE VIEW v_overdue_complaints AS
SELECT 
    c.tracking_id,
    co.first_name || ' ' || co.last_name as complainant_name,
    c.service_type,
    c.current_status,
    c.submission_timestamp,
    EXTRACT(DAY FROM NOW() - c.submission_timestamp)::INTEGER as days_pending,
    EXTRACT(DAY FROM NOW() - c.submission_timestamp)::INTEGER - 7 as days_overdue,
    STRING_AGG(DISTINCT ga.agency_name, ', ') as target_agencies
FROM complaint c
JOIN complainant co ON c.complainant_id = co.complainant_id
LEFT JOIN complaint_target ct ON c.tracking_id = ct.tracking_id
LEFT JOIN government_agency ga ON ct.agency_id = ga.agency_id
WHERE c.current_status != 'RESOLVED' 
    AND EXTRACT(DAY FROM NOW() - c.submission_timestamp) > 7
GROUP BY c.tracking_id, co.first_name, co.last_name, c.service_type, c.current_status, c.submission_timestamp
ORDER BY days_overdue DESC;
