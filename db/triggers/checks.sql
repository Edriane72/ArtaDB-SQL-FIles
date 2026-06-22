CREATE OR REPLACE FUNCTION tf_validate_complaint_status()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.current_status NOT IN ('SUBMITTED', 'AGENCY_REVIEW', 'RESOLVED') THEN
        RAISE EXCEPTION 'Invalid complaint status: %', NEW.current_status;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tr_validate_complaint_status
BEFORE INSERT OR UPDATE ON complaint
FOR EACH ROW
EXECUTE FUNCTION tf_validate_complaint_status();


CREATE OR REPLACE FUNCTION tf_validate_involvement_type()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.involvement_type NOT IN ('Primary', 'Secondary') THEN
        RAISE EXCEPTION 'Invalid involvement type: %', NEW.involvement_type;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tr_validate_involvement_type
BEFORE INSERT OR UPDATE ON complaint_target
FOR EACH ROW
EXECUTE FUNCTION tf_validate_involvement_type();


CREATE OR REPLACE FUNCTION tf_validate_role_designation()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.role_designation NOT IN ('Lead', 'Support') THEN
        RAISE EXCEPTION 'Invalid role designation: %', NEW.role_designation;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tr_validate_role_designation
BEFORE INSERT OR UPDATE ON investigation_assignment
FOR EACH ROW
EXECUTE FUNCTION tf_validate_role_designation();


CREATE OR REPLACE FUNCTION tf_validate_agency_type()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.agency_type NOT IN ('LGU', 'NGA', 'GOCC') THEN
        RAISE EXCEPTION 'Invalid agency type: %', NEW.agency_type;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tr_validate_agency_type
BEFORE INSERT OR UPDATE ON government_agency
FOR EACH ROW
EXECUTE FUNCTION tf_validate_agency_type();
