-- Motor Town RP - Standalone Version
-- Database Schema for oxmysql

-- Create database if not exists (optional, usually created separately)
-- CREATE DATABASE IF NOT EXISTS `motortown_rp` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
-- USE `motortown_rp`;

-- ============================================
-- PLAYERS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS `players` (
    `identifier` VARCHAR(60) NOT NULL,
    `money` INT(11) DEFAULT 5000,
    `bank` INT(11) DEFAULT 0,
    `position` VARCHAR(255) DEFAULT '{"x":-1034.5,"y":-2735.6,"z":12.8}',
    PRIMARY KEY (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- PLAYER JOBS - Stores job data and XP per player
-- ============================================
CREATE TABLE IF NOT EXISTS `player_jobs` (
    `id` INT(11) NOT NULL AUTO_INCREMENT,
    `identifier` VARCHAR(60) NOT NULL,
    `job_name` VARCHAR(50) NOT NULL,
    `xp` INT(11) DEFAULT 0,
    `level` INT(11) DEFAULT 1,
    `is_on_duty` TINYINT(1) DEFAULT 0,
    `callsign` VARCHAR(20) DEFAULT NULL,
    `radio_channel` INT(11) DEFAULT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `identifier_job` (`identifier`, `job_name`),
    INDEX `idx_identifier` (`identifier`),
    INDEX `idx_job_name` (`job_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- PLAYER VEHICLES - Owned vehicles
-- ============================================
CREATE TABLE IF NOT EXISTS `player_vehicles` (
    `id` INT(11) NOT NULL AUTO_INCREMENT,
    `identifier` VARCHAR(60) NOT NULL,
    `vehicle_model` VARCHAR(50) NOT NULL,
    `vehicle_plate` VARCHAR(20) NOT NULL,
    `vehicle_state` LONGTEXT DEFAULT NULL,
    `fuel` INT(11) DEFAULT 100,
    `engine_health` INT(11) DEFAULT 1000,
    `body_health` INT(11) DEFAULT 1000,
    `insurance` TINYINT(1) DEFAULT 0,
    `insurance_expiry` INT(11) DEFAULT NULL,
    `garage_location` VARCHAR(50) DEFAULT 'default',
    `is_stored` TINYINT(1) DEFAULT 1,
    `purchased_at` INT(11) DEFAULT UNIX_TIMESTAMP(),
    PRIMARY KEY (`id`),
    UNIQUE KEY `vehicle_plate` (`vehicle_plate`),
    INDEX `idx_identifier` (`identifier`),
    INDEX `idx_garage` (`garage_location`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- PLAYER PROPERTIES - Owned houses/properties
-- ============================================
CREATE TABLE IF NOT EXISTS `player_properties` (
    `id` INT(11) NOT NULL AUTO_INCREMENT,
    `identifier` VARCHAR(60) NOT NULL,
    `property_id` INT(11) NOT NULL,
    `property_type` ENUM('house', 'garage', 'business') DEFAULT 'house',
    `purchase_price` INT(11) DEFAULT 0,
    `rental_expiry` INT(11) DEFAULT NULL,
    `is_rented` TINYINT(1) DEFAULT 0,
    `owned_since` INT(11) DEFAULT UNIX_TIMESTAMP(),
    `interior_data` LONGTEXT DEFAULT NULL,
    PRIMARY KEY (`id`),
    INDEX `idx_identifier` (`identifier`),
    INDEX `idx_property_id` (`property_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- COMPANIES - Player-owned businesses
-- ============================================
CREATE TABLE IF NOT EXISTS `companies` (
    `id` INT(11) NOT NULL AUTO_INCREMENT,
    `owner_identifier` VARCHAR(60) NOT NULL,
    `company_name` VARCHAR(100) NOT NULL,
    `company_type` ENUM('transport', 'bus', 'mechanic', 'taxi', 'trash') NOT NULL,
    `balance` INT(11) DEFAULT 0,
    `level` INT(11) DEFAULT 1,
    `ai_drivers_count` INT(11) DEFAULT 0,
    `max_ai_drivers` INT(11) DEFAULT 5,
    `created_at` INT(11) DEFAULT UNIX_TIMESTAMP(),
    `last_income_at` INT(11) DEFAULT UNIX_TIMESTAMP(),
    `is_active` TINYINT(1) DEFAULT 1,
    PRIMARY KEY (`id`),
    INDEX `idx_owner` (`owner_identifier`),
    INDEX `idx_type` (`company_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- AI DRIVERS - NPC drivers working for companies
-- ============================================
CREATE TABLE IF NOT EXISTS `ai_drivers` (
    `id` INT(11) NOT NULL AUTO_INCREMENT,
    `company_id` INT(11) NOT NULL,
    `driver_name` VARCHAR(50) NOT NULL,
    `driver_level` INT(11) DEFAULT 1,
    `efficiency` DECIMAL(3,2) DEFAULT 0.5,
    `salary` INT(11) DEFAULT 500,
    `last_paid_at` INT(11) DEFAULT UNIX_TIMESTAMP(),
    `is_active` TINYINT(1) DEFAULT 1,
    PRIMARY KEY (`id`),
    INDEX `idx_company` (`company_id`),
    FOREIGN KEY (`company_id`) REFERENCES `companies`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- ACTIVE CONTRACTS - Long-term missions
-- ============================================
CREATE TABLE IF NOT EXISTS `active_contracts` (
    `id` INT(11) NOT NULL AUTO_INCREMENT,
    `contract_name` VARCHAR(100) NOT NULL,
    `contract_type` ENUM('easy', 'medium', 'hard') DEFAULT 'medium',
    `assigned_to` VARCHAR(60) DEFAULT NULL,
    `group_id` VARCHAR(60) DEFAULT NULL,
    `objectives` LONGTEXT NOT NULL,
    `progress` INT(11) DEFAULT 0,
    `total_objectives` INT(11) NOT NULL,
    `reward` INT(11) NOT NULL,
    `xp_reward` INT(11) NOT NULL,
    `started_at` INT(11) DEFAULT UNIX_TIMESTAMP(),
    `deadline_at` INT(11) NOT NULL,
    `completed_at` INT(11) DEFAULT NULL,
    `status` ENUM('active', 'completed', 'failed', 'expired') DEFAULT 'active',
    PRIMARY KEY (`id`),
    INDEX `idx_assigned` (`assigned_to`),
    INDEX `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- INCIDENTS/OCCURRENCES - Active calls for services
-- ============================================
CREATE TABLE IF NOT EXISTS `incidents` (
    `id` INT(11) NOT NULL AUTO_INCREMENT,
    `incident_type` ENUM('accident', 'fire', 'crime', 'breakdown', 'medical', 'trash', 'other') NOT NULL,
    `priority` ENUM('low', 'medium', 'high', 'critical') DEFAULT 'medium',
    `location` VARCHAR(255) NOT NULL,
    `coordinates` VARCHAR(100) DEFAULT NULL,
    `description` TEXT DEFAULT NULL,
    `reported_by` VARCHAR(60) DEFAULT NULL,
    `assigned_to` VARCHAR(60) DEFAULT NULL,
    `service_type` ENUM('police', 'fire', 'ems', 'mechanic', 'dot', 'any') DEFAULT 'any',
    `status` ENUM('pending', 'accepted', 'in_progress', 'completed', 'cancelled') DEFAULT 'pending',
    `created_at` INT(11) DEFAULT UNIX_TIMESTAMP(),
    `accepted_at` INT(11) DEFAULT NULL,
    `completed_at` INT(11) DEFAULT NULL,
    `reward` INT(11) DEFAULT 0,
    `xp_reward` INT(11) DEFAULT 0,
    PRIMARY KEY (`id`),
    INDEX `idx_status` (`status`),
    INDEX `idx_service` (`service_type`),
    INDEX `idx_priority` (`priority`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- PLAYER FINES - Traffic/parking fines issued by police
-- ============================================
CREATE TABLE IF NOT EXISTS `player_fines` (
    `id` INT(11) NOT NULL AUTO_INCREMENT,
    `issuer_identifier` VARCHAR(60) NOT NULL,
    `target_identifier` VARCHAR(60) NOT NULL,
    `fine_reason` VARCHAR(255) NOT NULL,
    `fine_amount` INT(11) NOT NULL,
    `vehicle_plate` VARCHAR(20) DEFAULT NULL,
    `location` VARCHAR(255) DEFAULT NULL,
    `is_paid` TINYINT(1) DEFAULT 0,
    `paid_at` INT(11) DEFAULT NULL,
    `issued_at` INT(11) DEFAULT UNIX_TIMESTAMP(),
    PRIMARY KEY (`id`),
    INDEX `idx_target` (`target_identifier`),
    INDEX `idx_issuer` (`issuer_identifier`),
    INDEX `idx_paid` (`is_paid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- PLAYER REPORTS - Police/incident reports
-- ============================================
CREATE TABLE IF NOT EXISTS `player_reports` (
    `id` INT(11) NOT NULL AUTO_INCREMENT,
    `author_identifier` VARCHAR(60) NOT NULL,
    `report_type` ENUM('arrest', 'incident', 'warning', 'notes') NOT NULL,
    `subject_identifier` VARCHAR(60) DEFAULT NULL,
    `subject_name` VARCHAR(100) DEFAULT NULL,
    `details` LONGTEXT NOT NULL,
    `evidence` LONGTEXT DEFAULT NULL,
    `related_incident_id` INT(11) DEFAULT NULL,
    `created_at` INT(11) DEFAULT UNIX_TIMESTAMP(),
    PRIMARY KEY (`id`),
    INDEX `idx_author` (`author_identifier`),
    INDEX `idx_subject` (`subject_identifier`),
    INDEX `idx_type` (`report_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- BLACKLISTED PLAYERS - Criminal database
-- ============================================
CREATE TABLE IF NOT EXISTS `player_blacklist` (
    `id` INT(11) NOT NULL AUTO_INCREMENT,
    `identifier` VARCHAR(60) NOT NULL,
    `reason` VARCHAR(255) NOT NULL,
    `added_by` VARCHAR(60) NOT NULL,
    `expires_at` INT(11) DEFAULT NULL,
    `is_active` TINYINT(1) DEFAULT 1,
    `created_at` INT(11) DEFAULT UNIX_TIMESTAMP(),
    PRIMARY KEY (`id`),
    UNIQUE KEY `identifier` (`identifier`),
    INDEX `idx_active` (`is_active`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- SERVER STATISTICS - General server stats
-- ============================================
CREATE TABLE IF NOT EXISTS `server_stats` (
    `stat_key` VARCHAR(50) NOT NULL,
    `stat_value` LONGTEXT DEFAULT NULL,
    `updated_at` INT(11) DEFAULT UNIX_TIMESTAMP(),
    PRIMARY KEY (`stat_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Insert default server stats
INSERT INTO `server_stats` (`stat_key`, `stat_value`, `updated_at`) VALUES
    ('total_money_distributed', '0', UNIX_TIMESTAMP()),
    ('total_xp_earned', '0', UNIX_TIMESTAMP()),
    ('total_contracts_completed', '0', UNIX_TIMESTAMP()),
    ('total_incidents_resolved', '0', UNIX_TIMESTAMP()),
    ('server_start_time', UNIX_TIMESTAMP(), UNIX_TIMESTAMP())
ON DUPLICATE KEY UPDATE `updated_at` = UNIX_TIMESTAMP();

-- ============================================
-- TRIGGERS (Optional - for automatic updates)
-- ============================================

-- Trigger to update player level when XP changes
DELIMITER //
CREATE TRIGGER IF NOT EXISTS `update_player_level`
BEFORE UPDATE ON `player_jobs`
FOR EACH ROW
BEGIN
    DECLARE xp_needed INT;
    DECLARE new_level INT;
    
    -- Calculate level based on XP (100 XP per level, exponential scaling)
    SET new_level = FLOOR(SQRT(NEW.xp / 10)) + 1;
    
    -- Cap at level 100
    IF new_level > 100 THEN
        SET new_level = 100;
    END IF;
    
    SET NEW.level = new_level;
END//
DELIMITER ;

-- ============================================
-- INDEXES FOR PERFORMANCE
-- ============================================
CREATE INDEX IF NOT EXISTS `idx_players_money` ON `players`(`money`);
CREATE INDEX IF NOT EXISTS `idx_players_bank` ON `players`(`bank`);
CREATE INDEX IF NOT EXISTS `idx_vehicles_stored` ON `player_vehicles`(`is_stored`);
CREATE INDEX IF NOT EXISTS `idx_companies_balance` ON `companies`(`balance`);
CREATE INDEX IF NOT EXISTS `idx_incidents_created` ON `incidents`(`created_at`);
CREATE INDEX IF NOT EXISTS `idx_contracts_deadline` ON `active_contracts`(`deadline_at`);

-- ============================================
-- SAMPLE DATA (Optional - for testing)
-- ============================================
-- Uncomment to insert sample data for testing

-- INSERT INTO `player_jobs` (`identifier`, `job_name`, `xp`, `level`, `is_on_duty`, `callsign`, `radio_channel`) VALUES
--     ('steam:110000123456789', 'police', 5000, 23, 1, '10-07', 100),
--     ('steam:110000123456789', 'trucker', 2500, 16, 0, NULL, NULL),
--     ('steam:110000987654321', 'fire', 3200, 18, 1, 'B-12', 300),
--     ('steam:110000987654321', 'ems', 1800, 14, 0, 'E-34', 200);

-- INSERT INTO `companies` (`owner_identifier`, `company_name`, `company_type`, `balance`, `level`, `ai_drivers_count`) VALUES
--     ('steam:110000123456789', 'Speedy Transport', 'transport', 50000, 5, 3),
--     ('steam:110000987654321', 'City Bus Lines', 'bus', 75000, 7, 5);
