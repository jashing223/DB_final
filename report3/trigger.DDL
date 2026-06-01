DELIMITER $$

-- =========================================================================
-- Trigger 1: 定價保護
-- =========================================================================
CREATE TRIGGER trg_td_before_insert
BEFORE INSERT ON Treatment_Details
FOR EACH ROW
BEGIN
    DECLARE v_is_locked BOOLEAN;
    DECLARE v_current_price DECIMAL(10,2);
    
    SELECT Current_Price INTO v_current_price FROM Catalog_Items WHERE Item_ID = NEW.Item_ID;
    SET NEW.Historical_Price = v_current_price;
END$$

-- =========================================================================
-- Trigger 2-4: 帳單總額聯動結算
-- =========================================================================
CREATE TRIGGER trg_td_after_insert
AFTER INSERT ON Treatment_Details
FOR EACH ROW
BEGIN
    UPDATE Invoices 
    SET Total_Billed = (
        SELECT COALESCE(SUM(Historical_Price * Numeric_Value), 0)
        FROM Treatment_Details
        WHERE Record_ID = NEW.Record_ID
    )
    WHERE Record_ID = NEW.Record_ID;
END$$

CREATE TRIGGER trg_td_after_update
AFTER UPDATE ON Treatment_Details
FOR EACH ROW
BEGIN
    UPDATE Invoices 
    SET Total_Billed = (
        SELECT COALESCE(SUM(Historical_Price * Numeric_Value), 0)
        FROM Treatment_Details
        WHERE Record_ID = NEW.Record_ID
    )
    WHERE Record_ID = NEW.Record_ID;
END$$

CREATE TRIGGER trg_td_after_delete
AFTER DELETE ON Treatment_Details
FOR EACH ROW
BEGIN
    UPDATE Invoices 
    SET Total_Billed = (
        SELECT COALESCE(SUM(Historical_Price * Numeric_Value), 0)
        FROM Treatment_Details
        WHERE Record_ID = OLD.Record_ID
    )
    WHERE Record_ID = OLD.Record_ID;
END$$

DELIMITER ;