-- Audit trigger function
CREATE OR REPLACE FUNCTION audit_account_changes()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO audit_logs
        (table_name, operation, record_id, new_data)
        VALUES
        ('accounts', 'INSERT', NEW.account_id, to_jsonb(NEW));

        RETURN NEW;

    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO audit_logs
        (table_name, operation, record_id, old_data, new_data)
        VALUES
        ('accounts', 'UPDATE', NEW.account_id,
         to_jsonb(OLD), to_jsonb(NEW));

        RETURN NEW;

    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO audit_logs
        (table_name, operation, record_id, old_data)
        VALUES
        ('accounts', 'DELETE', OLD.account_id, to_jsonb(OLD));

        RETURN OLD;
    END IF;

    RETURN NULL;
END;
$$;


-- Create audit trigger
CREATE TRIGGER account_audit_trigger
AFTER INSERT OR UPDATE OR DELETE
ON accounts
FOR EACH ROW
EXECUTE FUNCTION audit_account_changes();
