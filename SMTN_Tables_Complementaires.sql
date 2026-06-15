-- ============================================================
-- SMTN — TABLES COMPLÉMENTAIRES (Module Finance + Tracking Live)
-- À exécuter après le schema principal sur phpMyAdmin
-- ============================================================

USE smtn;

-- ============================================================
-- 1. MODULE FINANCE : DEVIS (QUOTES)
-- ============================================================
CREATE TABLE IF NOT EXISTS quotes (
  id INT AUTO_INCREMENT PRIMARY KEY,
  quoteNumber VARCHAR(30) NOT NULL UNIQUE,
  clientId INT,
  parcelId INT,
  trackingNumber VARCHAR(255),

  -- Détail tarifaire
  basePrice DECIMAL(12,2) DEFAULT 0,
  weightCost DECIMAL(12,2) DEFAULT 0,
  distanceCost DECIMAL(12,2) DEFAULT 0,
  insuranceAmount DECIMAL(12,2) DEFAULT 0,
  optionsCost DECIMAL(12,2) DEFAULT 0,
  optionsMultiplier DECIMAL(5,2) DEFAULT 1.00,

  -- Montants
  subtotalHT DECIMAL(12,2) NOT NULL,
  vatAmount DECIMAL(12,2) NOT NULL,
  stampDuty DECIMAL(12,2) DEFAULT 20.00,
  totalTTC DECIMAL(12,2) NOT NULL,
  currency VARCHAR(3) DEFAULT 'DZD',

  -- Options sélectionnées (JSON array)
  selectedOptions JSON,

  -- Statut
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
-- 2. MODULE FINANCE : FACTURES (INVOICES)
-- ============================================================
CREATE TABLE IF NOT EXISTS invoices (
  id INT AUTO_INCREMENT PRIMARY KEY,
  invoiceNumber VARCHAR(30) NOT NULL UNIQUE,
  quoteId INT,
  clientId INT NOT NULL,
  parcelId INT,
  trackingNumber VARCHAR(255),

  -- Montants
  subtotalHT DECIMAL(12,2) NOT NULL,
  vatAmount DECIMAL(12,2) NOT NULL,
  stampDuty DECIMAL(12,2) DEFAULT 20.00,
  totalTTC DECIMAL(12,2) NOT NULL,
  paidAmount DECIMAL(12,2) DEFAULT 0,
  balance DECIMAL(12,2) NOT NULL,
  currency VARCHAR(3) DEFAULT 'DZD',

  -- Statut paiement
  paymentStatus ENUM('unpaid','partial','paid','overdue','cancelled') DEFAULT 'unpaid',
  dueDate DATE NOT NULL,
  paidAt DATETIME,

  -- Relances
  lastReminderSentAt DATETIME,
  reminderCount INT DEFAULT 0,

  createdById INT,
  createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
  updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  INDEX idx_client (clientId),
  INDEX idx_payment_status (paymentStatus),
  INDEX idx_due_date (dueDate),
  INDEX idx_tracking (trackingNumber),
  FOREIGN KEY (quoteId) REFERENCES quotes(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 3. MODULE FINANCE : PAIEMENTS (PAYMENTS)
-- ============================================================
CREATE TABLE IF NOT EXISTS payments (
  id INT AUTO_INCREMENT PRIMARY KEY,
  invoiceId INT NOT NULL,
  amount DECIMAL(12,2) NOT NULL,

  -- Méthode de paiement
  method ENUM('cash','edahabia','transfer','online','cod','wallet') NOT NULL,

  -- Si paiement COD (chauffeur)
  collectedByDriverId INT,
  collectionLocation VARCHAR(255),
  collectionLat DECIMAL(10,8),
  collectionLng DECIMAL(11,8),

  -- Référence transaction
  transactionReference VARCHAR(100),
  transactionId VARCHAR(100),

  -- Statut
  status ENUM('pending','confirmed','rejected','refunded') DEFAULT 'pending',
  confirmedAt DATETIME,
  confirmedById INT,

  notes TEXT,

  createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
  updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  INDEX idx_invoice (invoiceId),
  INDEX idx_method (method),
  INDEX idx_status (status),
  FOREIGN KEY (invoiceId) REFERENCES invoices(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 4. MODULE FINANCE : COMMISSIONS CHAUFFEURS
-- ============================================================
CREATE TABLE IF NOT EXISTS driver_commissions (
  id INT AUTO_INCREMENT PRIMARY KEY,
  driverId INT NOT NULL,

  -- Période
  periodStart DATE NOT NULL,
  periodEnd DATE NOT NULL,

  -- Statistiques
  packagesDelivered INT DEFAULT 0,
  packagesPickedUp INT DEFAULT 0,
  totalKm DECIMAL(10,2) DEFAULT 0,
  deliveryRate DECIMAL(5,2) DEFAULT 0,
  avgRating DECIMAL(3,2) DEFAULT 0,

  -- Détail calcul
  baseDeliveryAmount DECIMAL(12,2) DEFAULT 0,
  baseKmAmount DECIMAL(12,2) DEFAULT 0,
  bonusOnTime DECIMAL(12,2) DEFAULT 0,
  bonusRate DECIMAL(12,2) DEFAULT 0,
  bonusRating DECIMAL(12,2) DEFAULT 0,
  bonusExtraPickup DECIMAL(12,2) DEFAULT 0,
  penaltiesLate DECIMAL(12,2) DEFAULT 0,
  penaltiesDamage DECIMAL(12,2) DEFAULT 0,
  penaltiesComplaint DECIMAL(12,2) DEFAULT 0,

  -- Total
  totalCommission DECIMAL(12,2) NOT NULL,
  currency VARCHAR(3) DEFAULT 'DZD',

  -- Statut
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
-- 5. MODULE FINANCE : CRÉDIT CLIENT
-- ============================================================
CREATE TABLE IF NOT EXISTS client_credits (
  id INT AUTO_INCREMENT PRIMARY KEY,
  clientId INT NOT NULL UNIQUE,

  -- Limites
  creditLimit DECIMAL(12,2) NOT NULL DEFAULT 0,
  currentBalance DECIMAL(12,2) DEFAULT 0,
  availableCredit DECIMAL(12,2) DEFAULT 0,

  -- Conditions
  paymentTerms INT DEFAULT 30,
  gracePeriod INT DEFAULT 15,

  -- Wallet prépayé
  walletBalance DECIMAL(12,2) DEFAULT 0,

  -- Statut
  status ENUM('active','warning','suspended','blocked') DEFAULT 'active',

  -- Historique (JSON)
  history JSON,

  createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
  updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  INDEX idx_client (clientId),
  INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 6. MODULE TRACKING : POSITIONS GPS VÉHICULES
-- ============================================================
CREATE TABLE IF NOT EXISTS vehicle_locations (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  vehicleId INT NOT NULL,
  driverId INT,

  -- Coordonnées
  lat DECIMAL(10,8) NOT NULL,
  lng DECIMAL(11,8) NOT NULL,
  accuracy DECIMAL(8,2) DEFAULT 0,

  -- Données véhicule
  speed INT DEFAULT 0,
  heading INT DEFAULT 0,
  altitude DECIMAL(8,2) DEFAULT 0,

  -- Contexte
  status ENUM('en_route','en_ramassage','pause','retour_depot','stationnaire') DEFAULT 'stationnaire',
  batteryLevel INT DEFAULT 100,

  -- Géofencing
  geofenceZone VARCHAR(100),
  geofenceEvent ENUM('enter','exit') DEFAULT NULL,

  recordedAt DATETIME DEFAULT CURRENT_TIMESTAMP,

  INDEX idx_vehicle_time (vehicleId, recordedAt),
  INDEX idx_location (lat, lng),
  INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 7. MODULE TRACKING : HISTORIQUE STATUTS COLIS
-- ============================================================
CREATE TABLE IF NOT EXISTS tracking_history (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  trackingNumber VARCHAR(255) NOT NULL,
  parcelId INT,

  -- Statut
  status VARCHAR(50) NOT NULL,
  statusLabel VARCHAR(255),

  -- Localisation
  location VARCHAR(255),
  locationLat DECIMAL(10,8),
  locationLng DECIMAL(11,8),

  -- Véhicule/Acteur
  vehicleId INT,
  driverId INT,
  stopdeskId INT,
  scannedById INT,

  -- Preuve
  photoUrl VARCHAR(500),
  signature TEXT,
  notes TEXT,

  -- Notification
  clientNotified TINYINT(1) DEFAULT 0,
  notifiedAt DATETIME,

  createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,

  INDEX idx_tracking (trackingNumber),
  INDEX idx_parcel (parcelId),
  INDEX idx_status (status),
  INDEX idx_created (createdAt)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 8. MODULE TRACKING : STOPDESKS (POINTS RELAIS)
-- ============================================================
CREATE TABLE IF NOT EXISTS stopdesks (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  code VARCHAR(50) UNIQUE,

  -- Adresse
  address TEXT,
  city VARCHAR(255),
  wilaya VARCHAR(255),
  commune VARCHAR(255),
  postalCode VARCHAR(20),

  -- Coordonnées
  lat DECIMAL(10,8),
  lng DECIMAL(11,8),

  -- Contact
  phone VARCHAR(50),
  email VARCHAR(255),
  managerName VARCHAR(255),

  -- Horaires (JSON)
  openingHours JSON,

  -- Capacité
  capacity INT DEFAULT 100,
  currentLoad INT DEFAULT 0,

  -- Type
  type ENUM('hub','stop_desk','locker','agency') DEFAULT 'stop_desk',

  isActive TINYINT(1) DEFAULT 1,

  createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
  updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  INDEX idx_wilaya (wilaya),
  INDEX idx_city (city),
  INDEX idx_active (isActive)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 9. MODULE DISPATCH : LISTES DE CHARGEMENT
-- ============================================================
CREATE TABLE IF NOT EXISTS dispatch_lists (
  id INT AUTO_INCREMENT PRIMARY KEY,
  vehicleId INT NOT NULL,
  driverId INT,

  -- Liste des colis (JSON array de parcel IDs)
  parcels JSON,
  parcelCount INT DEFAULT 0,

  -- Itinéraire optimisé (JSON array de stops)
  optimizedRoute JSON,
  totalDistanceKm DECIMAL(10,2) DEFAULT 0,
  estimatedDurationMin INT DEFAULT 0,

  -- Statut
  status ENUM('draft','editable','validated','in_progress','completed','cancelled') DEFAULT 'draft',
  validatedById INT,
  validatedAt DATETIME,

  -- Modifications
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
-- 10. MODULE DISPATCH : RÈGLES DE TARIFICATION AVANCÉES
-- ============================================================
CREATE TABLE IF NOT EXISTS pricing_rules (
  id INT AUTO_INCREMENT PRIMARY KEY,
  productType VARCHAR(50) NOT NULL,

  -- Tarifs
  basePrice DECIMAL(12,2) NOT NULL,
  fragilityCoef DECIMAL(3,2) DEFAULT 1.00,
  urgencyCoef DECIMAL(3,2) DEFAULT 1.00,
  insuranceRate DECIMAL(5,2) DEFAULT 0.02,

  -- Coûts variables
  weightRate DECIMAL(12,2) DEFAULT 30.00,
  distanceRate DECIMAL(12,2) DEFAULT 8.00,

  -- Options
  expressMultiplier DECIMAL(3,2) DEFAULT 1.50,
  sameDayMultiplier DECIMAL(3,2) DEFAULT 2.00,
  handDeliveryFee DECIMAL(12,2) DEFAULT 150.00,
  premiumStopdeskFee DECIMAL(12,2) DEFAULT 100.00,
  signatureFee DECIMAL(12,2) DEFAULT 50.00,

  -- Taxes
  vatRate DECIMAL(5,2) DEFAULT 0.19,
  stampDuty DECIMAL(12,2) DEFAULT 20.00,

  isActive TINYINT(1) DEFAULT 1,

  createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
  updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  UNIQUE KEY uk_type (productType),
  INDEX idx_active (isActive)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- SEED DATA : RÈGLES DE TARIFICATION PAR DÉFAUT
-- ============================================================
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

-- ============================================================
-- SEED DATA : EXEMPLE STOPDESK
-- ============================================================
INSERT INTO stopdesks (name, code, city, wilaya, type, isActive) VALUES
('Stopdesk Alger Centre', 'SD-ALG-001', 'Alger', 'Alger', 'stop_desk', 1),
('Stopdesk Oran Centre', 'SD-ORN-001', 'Oran', 'Oran', 'stop_desk', 1),
('Hub Central Alger', 'HUB-ALG-001', 'Alger', 'Alger', 'hub', 1)
ON DUPLICATE KEY UPDATE name = name;

-- ============================================================
-- VUES POUR RAPPORTS FINANCIERS
-- ============================================================

-- Vue CA journalier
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

-- Vue impayés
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

-- Vue commissions chauffeurs en attente
CREATE OR REPLACE VIEW v_pending_commissions AS
SELECT 
  dc.*,
  u.name as driver_name,
  u.phone as driver_phone
FROM driver_commissions dc
LEFT JOIN users u ON dc.driverId = u.id
WHERE dc.status = 'calculated';

-- ============================================================
-- TRIGGERS POUR MISES À JOUR AUTO
-- ============================================================

DELIMITER //

-- Trigger: Mise à jour crédit disponible client
CREATE TRIGGER trg_update_available_credit
BEFORE UPDATE ON client_credits
FOR EACH ROW
BEGIN
  SET NEW.availableCredit = NEW.creditLimit - NEW.currentBalance;
END //

-- Trigger: Création historique tracking auto
CREATE TRIGGER trg_tracking_history_insert
AFTER UPDATE ON parcels
FOR EACH ROW
BEGIN
  IF OLD.status != NEW.status THEN
    INSERT INTO tracking_history (
      trackingNumber, parcelId, status, statusLabel, 
      location, vehicleId, driverId, createdAt
    ) VALUES (
      NEW.trackingNumber, NEW.id, NEW.status, NEW.status,
      JSON_UNQUOTE(JSON_EXTRACT(NEW.deliveryAddress, '$.city')),
      NEW.vehicleId, NEW.assignedDriverId, NOW()
    );
  END IF;
END //

DELIMITER ;

-- ============================================================
-- FIN DU SCRIPT
-- ============================================================
