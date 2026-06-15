-- SMTN — Database Schema for MySQL
-- Run this on your cPanel phpMyAdmin to create the database
-- The app can also auto-create tables via Sequelize sync

CREATE DATABASE IF NOT EXISTS smtn CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE smtn;

-- Users table
CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  email VARCHAR(255) NOT NULL UNIQUE,
  password VARCHAR(255) NOT NULL,
  phone VARCHAR(50),
  role ENUM('admin','dispatcher','driver','customer') DEFAULT 'customer',
  avatar VARCHAR(500),
  isActive TINYINT(1) DEFAULT 1,
  fcmToken TEXT,
  createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
  updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Parcels table
CREATE TABLE IF NOT EXISTS parcels (
  id INT AUTO_INCREMENT PRIMARY KEY,
  trackingNumber VARCHAR(255) NOT NULL UNIQUE,
  customerName VARCHAR(255) NOT NULL,
  customerPhone VARCHAR(255) NOT NULL,
  customerEmail VARCHAR(255),
  customerFirstName VARCHAR(255),
  description TEXT,
  weight FLOAT,
  type ENUM('standard','express') DEFAULT 'standard',
  deliveryType ENUM('stop_desk','domicile') DEFAULT 'stop_desk',
  shippingMode ENUM('standard','express','ultra_express') DEFAULT 'standard',
  category ENUM('liquide','fragile','electronique','vetement','document','autres') DEFAULT 'autres',
  size ENUM('small','medium','large') DEFAULT 'medium',
  codAmount FLOAT DEFAULT 0,
  pickupAddress JSON,
  deliveryAddress JSON,
  customerId INT,
  assignedDriverId INT,
  assignedById INT,
  status ENUM('brouillon','en_ramassage','reception','en_transit','en_hub','en_cours_livraison','livre','client_abs','suspendu','retourne','annule','pending','picked_up','in_transit','out_for_delivery','delivered','failed','returned') DEFAULT 'brouillon',
  vehicleId INT,
  assignedStopId INT,
  scannedAtStopId INT,
  notes TEXT,
  photos JSON,
  signature TEXT,
  deliveredAt DATETIME,
  isExchange TINYINT(1) DEFAULT 0,
  exchangeForParcelId INT,
  exchangeDifference FLOAT DEFAULT 0,
  exchangeAmount FLOAT DEFAULT 0,
  senderName VARCHAR(255),
  senderPhone VARCHAR(255),
  senderWilaya VARCHAR(255),
  senderCommune VARCHAR(255),
  senderAddress VARCHAR(255),
  recipientName VARCHAR(255),
  recipientPhone VARCHAR(255),
  createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
  updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Deliveries table
CREATE TABLE IF NOT EXISTS deliveries (
  id INT AUTO_INCREMENT PRIMARY KEY,
  driverId INT,
  parcelId INT,
  status VARCHAR(50) DEFAULT 'assigned',
  startedAt DATETIME,
  completedAt DATETIME,
  notes TEXT,
  createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
  updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Settings table
CREATE TABLE IF NOT EXISTS settings (
  id INT AUTO_INCREMENT PRIMARY KEY,
  `key` VARCHAR(255) NOT NULL UNIQUE,
  value JSON NOT NULL,
  createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
  updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Tariffs table
CREATE TABLE IF NOT EXISTS tariffs (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  zone VARCHAR(255) NOT NULL,
  weightMin FLOAT DEFAULT 0,
  weightMax FLOAT DEFAULT 999,
  price FLOAT NOT NULL,
  type VARCHAR(50) DEFAULT 'standard',
  isActive TINYINT(1) DEFAULT 1,
  baseFee FLOAT DEFAULT 0,
  handlingFee FLOAT DEFAULT 0,
  fuelSurcharge FLOAT DEFAULT 0,
  taxRate FLOAT DEFAULT 0,
  freeShippingAbove FLOAT DEFAULT 0,
  estimatedDaysMin INT DEFAULT 1,
  estimatedDaysMax INT DEFAULT 5,
  description TEXT,
  createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
  updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Vehicles (fleet) table
CREATE TABLE IF NOT EXISTS vehicles (
  id INT AUTO_INCREMENT PRIMARY KEY,
  driverId INT,
  plateNumber VARCHAR(255),
  type VARCHAR(50),
  isActive TINYINT(1) DEFAULT 1,
  createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
  updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Delivery stops table
CREATE TABLE IF NOT EXISTS deliverystops (
  id INT AUTO_INCREMENT PRIMARY KEY,
  deliveryId INT,
  parcelId INT,
  stopOrder INT DEFAULT 0,
  status VARCHAR(50) DEFAULT 'pending',
  arrivedAt DATETIME,
  completedAt DATETIME,
  createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
  updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Wallet transactions table
CREATE TABLE IF NOT EXISTS wallettransactions (
  id INT AUTO_INCREMENT PRIMARY KEY,
  userId INT,
  type VARCHAR(50),
  amount FLOAT DEFAULT 0,
  description TEXT,
  referenceType VARCHAR(50),
  referenceId INT,
  createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
  updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Tickets table
CREATE TABLE IF NOT EXISTS tickets (
  id INT AUTO_INCREMENT PRIMARY KEY,
  userId INT,
  subject VARCHAR(255) NOT NULL,
  message TEXT,
  priority ENUM('low','medium','high') DEFAULT 'medium',
  status ENUM('open','in_progress','closed') DEFAULT 'open',
  adminResponse TEXT,
  respondedById INT,
  respondedAt DATETIME,
  createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
  updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Notifications table
CREATE TABLE IF NOT EXISTS notifications (
  id INT AUTO_INCREMENT PRIMARY KEY,
  userId INT,
  title VARCHAR(255),
  message TEXT,
  type VARCHAR(50),
  readAt DATETIME,
  createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
  updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Pickup locations table
CREATE TABLE IF NOT EXISTS pickuplocations (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  address TEXT,
  city VARCHAR(255),
  wilaya VARCHAR(255),
  phone VARCHAR(50),
  isActive TINYINT(1) DEFAULT 1,
  createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
  updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Returns table
CREATE TABLE IF NOT EXISTS `returns` (
  id INT AUTO_INCREMENT PRIMARY KEY,
  parcelId INT,
  reason TEXT,
  status VARCHAR(50) DEFAULT 'pending',
  createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
  updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Communes table
CREATE TABLE IF NOT EXISTS communes (
  id INT AUTO_INCREMENT PRIMARY KEY,
  commune VARCHAR(255) NOT NULL,
  wilaya VARCHAR(255),
  isActive TINYINT(1) DEFAULT 1,
  createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
  updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Audit logs table
CREATE TABLE IF NOT EXISTS auditlogs (
  id INT AUTO_INCREMENT PRIMARY KEY,
  userId INT,
  userName VARCHAR(255),
  action VARCHAR(255),
  entityType VARCHAR(50),
  entityId INT,
  details JSON,
  createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
  updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Seed admin user (password: admin123)
INSERT INTO users (name, email, password, role, isActive) VALUES
('Admin', 'admin@smtn.dz', '$2a$10$8K1p/a0dL1LXMIgoEDFrwOfMQkf8WgMsFQEbKLHJmIIg7YwJLyMDu', 'admin', 1)
ON DUPLICATE KEY UPDATE name=name;
