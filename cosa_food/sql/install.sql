-- cosa_food kurulum SQL'i (Cosa Scripts)
-- Not: config/server.lua içinde AutoCreateTables = true ise bu tablolar başlangıçta otomatik oluşturulur.

CREATE TABLE IF NOT EXISTS `food_businesses` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `name` VARCHAR(50) NOT NULL,
    `label` VARCHAR(100) NOT NULL,
    `job` VARCHAR(50) NOT NULL,
    `preset` VARCHAR(50) NOT NULL DEFAULT 'custom',
    `menu` LONGTEXT NULL,
    `blip` LONGTEXT NULL,
    `settings` LONGTEXT NULL,
    `balance` BIGINT NOT NULL DEFAULT 0,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uniq_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `food_stations` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `business_id` INT UNSIGNED NOT NULL,
    `type` VARCHAR(50) NOT NULL,
    `coords` LONGTEXT NOT NULL,
    `heading` FLOAT NOT NULL DEFAULT 0,
    `size` LONGTEXT NOT NULL,
    `data` LONGTEXT NULL,
    PRIMARY KEY (`id`),
    KEY `idx_business` (`business_id`),
    CONSTRAINT `fk_food_stations_business` FOREIGN KEY (`business_id`) REFERENCES `food_businesses` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `food_prices` (
    `business_id` INT UNSIGNED NOT NULL,
    `item` VARCHAR(100) NOT NULL,
    `price` INT NOT NULL,
    PRIMARY KEY (`business_id`, `item`),
    CONSTRAINT `fk_food_prices_business` FOREIGN KEY (`business_id`) REFERENCES `food_businesses` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `food_upgrades` (
    `business_id` INT UNSIGNED NOT NULL,
    `upgrade` VARCHAR(50) NOT NULL,
    `level` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`business_id`, `upgrade`),
    CONSTRAINT `fk_food_upgrades_business` FOREIGN KEY (`business_id`) REFERENCES `food_businesses` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `food_transactions` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `business_id` INT UNSIGNED NOT NULL,
    `type` VARCHAR(30) NOT NULL,
    `amount` BIGINT NOT NULL,
    `actor` VARCHAR(100) NULL,
    `note` VARCHAR(255) NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_business_time` (`business_id`, `created_at`),
    CONSTRAINT `fk_food_transactions_business` FOREIGN KEY (`business_id`) REFERENCES `food_businesses` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
