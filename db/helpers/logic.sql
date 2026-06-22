CREATE OR REPLACE FUNCTION calculate_days_elapsed(
    p_incident_date DATE,
    p_current_date DATE
)
RETURNS INTEGER AS $$
BEGIN
    RETURN (p_current_date - p_incident_date);
END;
$$ LANGUAGE plpgsql IMMUTABLE;


CREATE OR REPLACE FUNCTION check_resolution_time_status(p_tracking_id VARCHAR(8))
RETURNS JSON AS $$
DECLARE
    v_complaint RECORD;
    v_days_elapsed INTEGER;
    v_resolution_days INTEGER := 7;
BEGIN
    SELECT * INTO v_complaint
    FROM complaint
    WHERE tracking_id = p_tracking_id;

    IF v_complaint IS NULL THEN
        RAISE EXCEPTION 'Complaint % not found', p_tracking_id;
    END IF;

    v_days_elapsed := EXTRACT(DAY FROM (CURRENT_TIMESTAMP - v_complaint.submission_timestamp))::INTEGER;

    RETURN JSON_BUILD_OBJECT(
        'tracking_id', p_tracking_id,
        'service_type', v_complaint.service_type,
        'days_elapsed', v_days_elapsed,
        'resolution_days', v_resolution_days,
        'is_overdue', v_days_elapsed > v_resolution_days,
        'current_status', v_complaint.current_status
    );
END;
$$ LANGUAGE plpgsql STABLE;


CREATE OR REPLACE FUNCTION get_complaint_details(p_tracking_id VARCHAR(8))
RETURNS JSON AS $$
DECLARE
    v_result JSON;
BEGIN
    SELECT JSON_BUILD_OBJECT(
        'tracking_id', c.tracking_id,
        'complainant_name', CONCAT(co.first_name, ' ', co.last_name),
        'service_type', c.service_type,
        'incident_date', c.incident_date,
        'current_status', c.current_status,
        'submission_timestamp', c.submission_timestamp,
        'description', c.description,
        'num_target_agencies', (SELECT COUNT(*) FROM complaint_target WHERE tracking_id = c.tracking_id),
        'num_investigators', (SELECT COUNT(*) FROM investigation_assignment WHERE tracking_id = c.tracking_id),
        'num_evidence', (SELECT COUNT(*) FROM evidence WHERE tracking_id = c.tracking_id),
        'has_resolution', CASE WHEN EXISTS(SELECT 1 FROM resolution WHERE tracking_id = c.tracking_id) THEN TRUE ELSE FALSE END
    ) INTO v_result
    FROM complaint c
    JOIN complainant co ON c.complainant_id = co.complainant_id
    WHERE c.tracking_id = p_tracking_id;

    RETURN v_result;
END;
$$ LANGUAGE plpgsql STABLE;

