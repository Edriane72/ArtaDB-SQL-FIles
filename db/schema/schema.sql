CREATE TABLE IF NOT EXISTS complainant (
    complainant_id SERIAL PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email_address VARCHAR(255) UNIQUE NOT NULL,
    contact_number VARCHAR(20) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS government_agency (
    agency_id SERIAL PRIMARY KEY,
    agency_name VARCHAR(255) NOT NULL,
    agency_type VARCHAR(50) NOT NULL,
    region_classification VARCHAR(100) NOT NULL,
    contact_email VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS complaint (
    tracking_id VARCHAR(8) PRIMARY KEY,
    complainant_id INTEGER NOT NULL,
    service_type VARCHAR(150) NOT NULL,
    incident_date DATE NOT NULL,
    description TEXT NOT NULL,
    current_status VARCHAR(50) NOT NULL DEFAULT 'SUBMITTED',
    submission_timestamp TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (complainant_id) REFERENCES complainant(complainant_id)
);

CREATE TABLE IF NOT EXISTS investigator (
    investigator_id SERIAL PRIMARY KEY,
    badge_number VARCHAR(50) UNIQUE NOT NULL,
    full_name VARCHAR(255) NOT NULL,
    department_unit VARCHAR(100) NOT NULL,
    office_email VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS complaint_target (
    target_id SERIAL PRIMARY KEY,
    tracking_id VARCHAR(8) NOT NULL,
    agency_id INTEGER NOT NULL,
    involvement_type VARCHAR(50) NOT NULL DEFAULT 'Primary',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (tracking_id) REFERENCES complaint(tracking_id),
    FOREIGN KEY (agency_id) REFERENCES government_agency(agency_id)
);

CREATE TABLE IF NOT EXISTS investigation_assignment (
    assignment_id SERIAL PRIMARY KEY,
    investigator_id INTEGER NOT NULL,
    tracking_id VARCHAR(8) NOT NULL,
    date_assigned TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    role_designation VARCHAR(50) NOT NULL DEFAULT 'Support',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (investigator_id) REFERENCES investigator(investigator_id),
    FOREIGN KEY (tracking_id) REFERENCES complaint(tracking_id)
);

CREATE TABLE IF NOT EXISTS resolution (
    resolution_id SERIAL PRIMARY KEY,
    tracking_id VARCHAR(8) NOT NULL UNIQUE,
    finding_category VARCHAR(100) NOT NULL,
    resolution_narrative TEXT NOT NULL,
    corrective_actions TEXT,
    resolution_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    lead_investigator_id INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (tracking_id) REFERENCES complaint(tracking_id),
    FOREIGN KEY (lead_investigator_id) REFERENCES investigator(investigator_id)
);

CREATE TABLE IF NOT EXISTS evidence (
    evidence_id SERIAL PRIMARY KEY,
    tracking_id VARCHAR(8) NOT NULL,
    evidence_type VARCHAR(100) NOT NULL,
    file_reference VARCHAR(500) NOT NULL,
    description TEXT NOT NULL,
    submitted_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    submitted_by_investigator_id INTEGER,
    is_sensitive BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (tracking_id) REFERENCES complaint(tracking_id),
    FOREIGN KEY (submitted_by_investigator_id) REFERENCES investigator(investigator_id)
);

CREATE INDEX IF NOT EXISTS idx_complaint_complainant_id ON complaint(complainant_id);
CREATE INDEX IF NOT EXISTS idx_complaint_status ON complaint(current_status);
CREATE INDEX IF NOT EXISTS idx_complaint_timestamp ON complaint(submission_timestamp DESC);
CREATE INDEX IF NOT EXISTS idx_complaint_target_tracking_id ON complaint_target(tracking_id);
CREATE INDEX IF NOT EXISTS idx_complaint_target_agency_id ON complaint_target(agency_id);
CREATE INDEX IF NOT EXISTS idx_investigation_assignment_investigator_id ON investigation_assignment(investigator_id);
CREATE INDEX IF NOT EXISTS idx_investigation_assignment_tracking_id ON investigation_assignment(tracking_id);
CREATE INDEX IF NOT EXISTS idx_resolution_tracking_id ON resolution(tracking_id);
CREATE INDEX IF NOT EXISTS idx_resolution_investigator_id ON resolution(lead_investigator_id);
CREATE INDEX IF NOT EXISTS idx_evidence_tracking_id ON evidence(tracking_id);
CREATE INDEX IF NOT EXISTS idx_evidence_investigator_id ON evidence(submitted_by_investigator_id);
CREATE INDEX IF NOT EXISTS idx_government_agency_type ON government_agency(agency_type);
CREATE INDEX IF NOT EXISTS idx_government_agency_region ON government_agency(region_classification);

ALTER SEQUENCE complainant_complainant_id_seq RESTART WITH 1;
ALTER SEQUENCE government_agency_agency_id_seq RESTART WITH 1;
ALTER SEQUENCE investigator_investigator_id_seq RESTART WITH 1;
ALTER SEQUENCE complaint_target_target_id_seq RESTART WITH 1;
ALTER SEQUENCE investigation_assignment_assignment_id_seq RESTART WITH 1;
ALTER SEQUENCE resolution_resolution_id_seq RESTART WITH 1;
ALTER SEQUENCE evidence_evidence_id_seq RESTART WITH 1;

COMMIT;
