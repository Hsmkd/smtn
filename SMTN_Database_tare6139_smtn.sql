-- ============================================================
-- SMTN — Database Schema pour cPanel
-- URL : http://smtn.weslatech.net
-- Database : tare6139_smtn
-- Généré le : 2026-06-14
-- ============================================================

USE tare6139_smtn;

-- ============================================================
-- 1. TABLE USERS
-- ============================================================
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

-- ============================================================
-- 2. TABLE PARCELS (COLIS)
-- ============================================================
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

-- ============================================================
-- 3. TABLE DELIVERIES (LIVRAISONS)
-- ============================================================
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

-- ============================================================
-- 4. TABLE SETTINGS
-- ============================================================
CREATE TABLE IF NOT EXISTS settings (
  id INT AUTO_INCREMENT PRIMARY KEY,
  `key` VARCHAR(255) NOT NULL UNIQUE,
  value JSON NOT NULL,
  createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
  updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 5. TABLE TARIFFS (TARIFS)
-- ============================================================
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

-- ============================================================
-- 6. TABLE VEHICLES (FLOTTE)
-- ============================================================
CREATE TABLE IF NOT EXISTS vehicles (
  id INT AUTO_INCREMENT PRIMARY KEY,
  driverId INT,
  plateNumber VARCHAR(255),
  type VARCHAR(50),
  isActive TINYINT(1) DEFAULT 1,
  createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
  updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 7. TABLE DELIVERY STOPS
-- ============================================================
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

-- ============================================================
-- 8. TABLE WALLET TRANSACTIONS
-- ============================================================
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

-- ============================================================
-- 9. TABLE TICKETS (SUPPORT)
-- ============================================================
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

-- ============================================================
-- 10. TABLE NOTIFICATIONS
-- ============================================================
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

-- ============================================================
-- 11. TABLE PICKUP LOCATIONS
-- ============================================================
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

-- ============================================================
-- 12. TABLE RETURNS
-- ============================================================
CREATE TABLE IF NOT EXISTS `returns` (
  id INT AUTO_INCREMENT PRIMARY KEY,
  parcelId INT,
  reason TEXT,
  status VARCHAR(50) DEFAULT 'pending',
  createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
  updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 13. TABLE COMMUNES
-- ============================================================
CREATE TABLE IF NOT EXISTS communes (
  id INT AUTO_INCREMENT PRIMARY KEY,
  commune VARCHAR(255) NOT NULL,
  wilaya VARCHAR(255),
  isActive TINYINT(1) DEFAULT 1,
  createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
  updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 14. TABLE AUDIT LOGS
-- ============================================================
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

-- ============================================================
-- 15. TABLE QUOTES (DEVIS)
-- ============================================================
CREATE TABLE IF NOT EXISTS quotes (
  id INT AUTO_INCREMENT PRIMARY KEY,
  quoteNumber VARCHAR(30) NOT NULL UNIQUE,
  clientId INT,
  parcelId INT,
  trackingNumber VARCHAR(255),
  basePrice DECIMAL(12,2) DEFAULT 0,
  weightCost DECIMAL(12,2) DEFAULT 0,
  distanceCost DECIMAL(12,2) DEFAULT 0,
  insuranceAmount DECIMAL(12,2) DEFAULT 0,
  optionsCost DECIMAL(12,2) DEFAULT 0,
  optionsMultiplier DECIMAL(5,2) DEFAULT 1.00,
  subtotalHT DECIMAL(12,2) NOT NULL,
  vatAmount DECIMAL(12,2) NOT NULL,
  stampDuty DECIMAL(12,2) DEFAULT 20.00,
  totalTTC DECIMAL(12,2) NOT NULL,
  currency VARCHAR(3) DEFAULT 'DZD',
  selectedOptions JSON,
  status ENUM('draft','sent','accepted','expired','converted','cancelled') DEFAULT 'draft',
  validUntil DATETIME NOT NULL,
  convertedToInvoiceId INT,
  createdById INT,
  createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
  updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_client (clientId),
  INDEX idx_status (status),
  INDEX idx_tracking (trackingNumber)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 16. TABLE INVOICES (FACTURES)
-- ============================================================
CREATE TABLE IF NOT EXISTS invoices (
  id INT AUTO_INCREMENT PRIMARY KEY,
  invoiceNumber VARCHAR(30) NOT NULL UNIQUE,
  quoteId INT,
  clientId INT NOT NULL,
  parcelId INT,
  trackingNumber VARCHAR(255),
  subtotalHT DECIMAL(12,2) NOT NULL,
  vatAmount DECIMAL(12,2) NOT NULL,
  stampDuty DECIMAL(12,2) DEFAULT 20.00,
  totalTTC DECIMAL(12,2) NOT NULL,
  paidAmount DECIMAL(12,2) DEFAULT 0,
  balance DECIMAL(12,2) NOT NULL,
  currency VARCHAR(3) DEFAULT 'DZD',
  paymentStatus ENUM('unpaid','partial','paid','overdue','cancelled') DEFAULT 'unpaid',
  dueDate DATE NOT NULL,
  paidAt DATETIME,
  lastReminderSentAt DATETIME,
  reminderCount INT DEFAULT 0,
  createdById INT,
  createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
  updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_client (clientId),
  INDEX idx_payment_status (paymentStatus),
  INDEX idx_due_date (dueDate),
  INDEX idx_tracking (trackingNumber)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 17. TABLE PAYMENTS (PAIEMENTS)
-- ============================================================
CREATE TABLE IF NOT EXISTS payments (
  id INT AUTO_INCREMENT PRIMARY KEY,
  invoiceId INT NOT NULL,
  amount DECIMAL(12,2) NOT NULL,
  method ENUM('cash','edahabia','transfer','online','cod','wallet') NOT NULL,
  collectedByDriverId INT,
  collectionLocation VARCHAR(255),
  collectionLat DECIMAL(10,8),
  collectionLng DECIMAL(11,8),
  transactionReference VARCHAR(100),
  transactionId VARCHAR(100),
  status ENUM('pending','confirmed','rejected','refunded') DEFAULT 'pending',
  confirmedAt DATETIME,
  confirmedById INT,
  notes TEXT,
  createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
  updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_invoice (invoiceId),
  INDEX idx_method (method),
  INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 18. TABLE DRIVER COMMISSIONS
-- ============================================================
CREATE TABLE IF NOT EXISTS driver_commissions (
  id INT AUTO_INCREMENT PRIMARY KEY,
  driverId INT NOT NULL,
  periodStart DATE NOT NULL,
  periodEnd DATE NOT NULL,
  packagesDelivered INT DEFAULT 0,
  packagesPickedUp INT DEFAULT 0,
  totalKm DECIMAL(10,2) DEFAULT 0,
  deliveryRate DECIMAL(5,2) DEFAULT 0,
  avgRating DECIMAL(3,2) DEFAULT 0,
  baseDeliveryAmount DECIMAL(12,2) DEFAULT 0,
  baseKmAmount DECIMAL(12,2) DEFAULT 0,
  bonusOnTime DECIMAL(12,2) DEFAULT 0,
  bonusRate DECIMAL(12,2) DEFAULT 0,
  bonusRating DECIMAL(12,2) DEFAULT 0,
  bonusExtraPickup DECIMAL(12,2) DEFAULT 0,
  penaltiesLate DECIMAL(12,2) DEFAULT 0,
  penaltiesDamage DECIMAL(12,2) DEFAULT 0,
  penaltiesComplaint DECIMAL(12,2) DEFAULT 0,
  totalCommission DECIMAL(12,2) NOT NULL,
  currency VARCHAR(3) DEFAULT 'DZD',
  status ENUM('calculated','validated','disputed','paid') DEFAULT 'calculated',
  paidAt DATETIME,
  paidById INT,
  notes TEXT,
  createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
  updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_driver (driverId),
  INDEX idx_period (periodStart, periodEnd),
  INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 19. TABLE CLIENT CREDITS
-- ============================================================
CREATE TABLE IF NOT EXISTS client_credits (
  id INT AUTO_INCREMENT PRIMARY KEY,
  clientId INT NOT NULL UNIQUE,
  creditLimit DECIMAL(12,2) NOT NULL DEFAULT 0,
  currentBalance DECIMAL(12,2) DEFAULT 0,
  availableCredit DECIMAL(12,2) DEFAULT 0,
  paymentTerms INT DEFAULT 30,
  gracePeriod INT DEFAULT 15,
  walletBalance DECIMAL(12,2) DEFAULT 0,
  status ENUM('active','warning','suspended','blocked') DEFAULT 'active',
  history JSON,
  createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
  updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_client (clientId),
  INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 20. TABLE VEHICLE LOCATIONS (TRACKING GPS)
-- ============================================================
CREATE TABLE IF NOT EXISTS vehicle_locations (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  vehicleId INT NOT NULL,
  driverId INT,
  lat DECIMAL(10,8) NOT NULL,
  lng DECIMAL(11,8) NOT NULL,
  accuracy DECIMAL(8,2) DEFAULT 0,
  speed INT DEFAULT 0,
  heading INT DEFAULT 0,
  altitude DECIMAL(8,2) DEFAULT 0,
  status ENUM('en_route','en_ramassage','pause','retour_depot','stationnaire') DEFAULT 'stationnaire',
  batteryLevel INT DEFAULT 100,
  geofenceZone VARCHAR(100),
  geofenceEvent ENUM('enter','exit') DEFAULT NULL,
  recordedAt DATETIME DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_vehicle_time (vehicleId, recordedAt),
  INDEX idx_location (lat, lng),
  INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 21. TABLE TRACKING HISTORY
-- ============================================================
CREATE TABLE IF NOT EXISTS tracking_history (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  trackingNumber VARCHAR(255) NOT NULL,
  parcelId INT,
  status VARCHAR(50) NOT NULL,
  statusLabel VARCHAR(255),
  location VARCHAR(255),
  locationLat DECIMAL(10,8),
  locationLng DECIMAL(11,8),
  vehicleId INT,
  driverId INT,
  stopdeskId INT,
  scannedById INT,
  photoUrl VARCHAR(500),
  signature TEXT,
  notes TEXT,
  clientNotified TINYINT(1) DEFAULT 0,
  notifiedAt DATETIME,
  createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_tracking (trackingNumber),
  INDEX idx_parcel (parcelId),
  INDEX idx_status (status),
  INDEX idx_created (createdAt)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 22. TABLE STOPDESKS
-- ============================================================
CREATE TABLE IF NOT EXISTS stopdesks (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  code VARCHAR(50) UNIQUE,
  address TEXT,
  city VARCHAR(255),
  wilaya VARCHAR(255),
  commune VARCHAR(255),
  postalCode VARCHAR(20),
  lat DECIMAL(10,8),
  lng DECIMAL(11,8),
  phone VARCHAR(50),
  email VARCHAR(255),
  managerName VARCHAR(255),
  openingHours JSON,
  capacity INT DEFAULT 100,
  currentLoad INT DEFAULT 0,
  type ENUM('hub','stop_desk','locker','agency') DEFAULT 'stop_desk',
  isActive TINYINT(1) DEFAULT 1,
  createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
  updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_wilaya (wilaya),
  INDEX idx_city (city),
  INDEX idx_active (isActive)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 23. TABLE DISPATCH LISTS
-- ============================================================
CREATE TABLE IF NOT EXISTS dispatch_lists (
  id INT AUTO_INCREMENT PRIMARY KEY,
  vehicleId INT NOT NULL,
  driverId INT,
  parcels JSON,
  parcelCount INT DEFAULT 0,
  optimizedRoute JSON,
  totalDistanceKm DECIMAL(10,2) DEFAULT 0,
  estimatedDurationMin INT DEFAULT 0,
  status ENUM('draft','editable','validated','in_progress','completed','cancelled') DEFAULT 'draft',
  validatedById INT,
  validatedAt DATETIME,
  modifications JSON,
  modificationCount INT DEFAULT 0,
  notes TEXT,
  createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
  updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_vehicle (vehicleId),
  INDEX idx_status (status),
  INDEX idx_driver (driverId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 24. TABLE PRICING RULES
-- ============================================================
CREATE TABLE IF NOT EXISTS pricing_rules (
  id INT AUTO_INCREMENT PRIMARY KEY,
  productType VARCHAR(50) NOT NULL,
  basePrice DECIMAL(12,2) NOT NULL,
  fragilityCoef DECIMAL(3,2) DEFAULT 1.00,
  urgencyCoef DECIMAL(3,2) DEFAULT 1.00,
  insuranceRate DECIMAL(5,2) DEFAULT 0.02,
  weightRate DECIMAL(12,2) DEFAULT 30.00,
  distanceRate DECIMAL(12,2) DEFAULT 8.00,
  expressMultiplier DECIMAL(3,2) DEFAULT 1.50,
  sameDayMultiplier DECIMAL(3,2) DEFAULT 2.00,
  handDeliveryFee DECIMAL(12,2) DEFAULT 150.00,
  premiumStopdeskFee DECIMAL(12,2) DEFAULT 100.00,
  signatureFee DECIMAL(12,2) DEFAULT 50.00,
  vatRate DECIMAL(5,2) DEFAULT 0.19,
  stampDuty DECIMAL(12,2) DEFAULT 20.00,
  isActive TINYINT(1) DEFAULT 1,
  createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
  updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uk_type (productType),
  INDEX idx_active (isActive)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- SEED DATA
-- ============================================================

-- Admin user (password: admin123)
INSERT INTO users (name, email, password, role, isActive) VALUES
('Admin', 'admin@smtn.dz', '$2a$10$8K1p/a0dL1LXMIgoEDFrwOfMQkf8WgMsFQEbKLHJmIIg7YwJLyMDu', 'admin', 1)
ON DUPLICATE KEY UPDATE name=name;

-- Pricing rules (tarifs par défaut en DA)
INSERT INTO pricing_rules (productType, basePrice, fragilityCoef, urgencyCoef, insuranceRate) VALUES
('standard', 250.00, 1.00, 1.00, 0.02),
('fragile', 250.00, 1.50, 1.00, 0.05),
('perishable', 350.00, 1.00, 1.20, 0.05),
('hazardous', 500.00, 1.00, 1.00, 0.10),
('bulky', 400.00, 1.00, 1.00, 0.03)
ON DUPLICATE KEY UPDATE 
  basePrice = VALUES(basePrice),
  fragilityCoef = VALUES(fragilityCoef),
  urgencyCoef = VALUES(urgencyCoef),
  insuranceRate = VALUES(insuranceRate);

-- Stopdesks exemples
INSERT INTO stopdesks (name, code, city, wilaya, type, isActive) VALUES
('Stopdesk Alger Centre', 'SD-ALG-001', 'Alger', 'Alger', 'stop_desk', 1),
('Stopdesk Oran Centre', 'SD-ORN-001', 'Oran', 'Oran', 'stop_desk', 1),
('Hub Central Alger', 'HUB-ALG-001', 'Alger', 'Alger', 'hub', 1)
ON DUPLICATE KEY UPDATE name = name;

-- ============================================================
-- VUES SQL (RAPPORTS)
-- ============================================================

CREATE OR REPLACE VIEW v_daily_revenue AS
SELECT 
  DATE(createdAt) as date,
  COUNT(*) as invoice_count,
  SUM(totalTTC) as total_revenue,
  SUM(paidAmount) as collected_amount,
  SUM(balance) as pending_amount
FROM invoices
WHERE paymentStatus != 'cancelled'
GROUP BY DATE(createdAt);

CREATE OR REPLACE VIEW v_overdue_invoices AS
SELECT 
  i.*,
  DATEDIFF(CURDATE(), i.dueDate) as days_overdue,
  u.name as client_name,
  u.email as client_email
FROM invoices i
LEFT JOIN users u ON i.clientId = u.id
WHERE i.paymentStatus IN ('unpaid', 'partial') 
  AND i.dueDate < CURDATE();

CREATE OR REPLACE VIEW v_pending_commissions AS
SELECT 
  dc.*,
  u.name as driver_name,
  u.phone as driver_phone
FROM driver_commissions dc
LEFT JOIN users u ON dc.driverId = u.id
WHERE dc.status = 'calculated';
