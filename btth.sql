USE `rikkeiclinicdb`;

DELIMITER //
CREATE PROCEDURE ProcessEquipmentPurchase (
	IN `p_patient_id` INT,
    IN `p_inventory_id` INT,
    IN `p_quantity` INT
)
BEGIN
    DECLARE `p_Amount_Quantity` INT;
    DECLARE `p_price_Inventory` DECIMAL(18, 2);
    DECLARE `p_Money_toTranfer` DECIMAL(18, 2);
    DECLARE `p_Amount_Wallet` 	DECIMAL(18, 2);
    DECLARE `p_Status_Wallet`	VARCHAR(100);
    -- PHẢI KHAI BÁO HANDLER SAU KHI KHAI BÁO BIẾN TRƯỚC
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
		ROLLBACK;
        RESIGNAL;
	END;
    
START TRANSACTION;
	IF NOT EXISTS (SELECT 1 FROM `patients` WHERE `patient_id` = `p_patient_id`) THEN
		SIGNAL SQLSTATE '45000'
		SET MESSAGE_TEXT = 'Chưa có bệnh nhân ;-;';
	ELSEIF NOT EXISTS (SELECT 1 FROM `products` WHERE `product_id` = `p_inventory_id`) THEN
		SIGNAL SQLSTATE '45000'
		SET MESSAGE_TEXT = 'Chưa có SẢN PHẨM ;-;';
	END IF;
    
    SELECT `stock`, `price` 
    INTO `p_Amount_Quantity`, `p_price_Inventory`
    FROM `products`
    WHERE `product_id` = `p_inventory_id`;
    
    IF `p_quantity` > `p_Amount_Quantity` THEN
		SIGNAL SQLSTATE '45000'
		SET MESSAGE_TEXT = 'Số lượng sản phẩm quá nhiều !';
	END IF;
    
    SET `p_Money_toTranfer` = `p_price_Inventory` * `p_quantity`;
    
    SELECT `balance`, `status` 
    INTO `p_Amount_Wallet`, `p_Status_Wallet`
    FROM `wallets`
    WHERE `patient_id` = `p_patient_id`;
    
    IF `p_Status_Wallet` = 'Inactive' THEN
		SIGNAL SQLSTATE '45000'
		SET MESSAGE_TEXT = 'ví tiền đang khóa ;-;';
	END IF;
    
    IF `p_Money_toTranfer` > `p_Amount_Wallet` THEN 
		SIGNAL SQLSTATE '45000'
		SET MESSAGE_TEXT = 'Tiền không đủ để mua ;-;';
    END IF;
    
    
    UPDATE `products`
    SET `stock` = `stock` - `p_quantity`
    WHERE `product_id` = `p_inventory_id`;
    
    UPDATE `wallets`
    SET `balance` = `balance` - (`p_price_Inventory` * `p_quantity`)
    WHERE `patient_id` = `p_patient_id`;
    
    COMMIT;
END //
DELIMITER ;

DROP PROCEDURE IF EXISTS ProcessEquipmentPurchase;
-- TRƯỜNG HỢP KHÔNG CÓ BỆNH NHÂN
-- Error Code: 1337. Variable or condition declaration after cursor or handler declaration

CALL ProcessEquipmentPurchase(4, 2, 1);

-- TRƯỜNG HỢP CHƯA CÓ SẢN PHẨM
CALL ProcessEquipmentPurchase(1, 5, 1);

-- TRƯỜNG HỢP KHÔNG MUA ĐƯỢC 
CALL ProcessEquipmentPurchase(1, 2, 2);
-- TRƯỜNG HỢP ví khóa 
CALL ProcessEquipmentPurchase(3, 2, 2);
-- TRƯỜNG HỢP MUA ĐƯỢC 
CALL ProcessEquipmentPurchase(1, 2, 1);


    