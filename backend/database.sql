-- PawCare AI Database Schema
-- Run: mysql -u root -p < database.sql

CREATE DATABASE IF NOT EXISTS pawcare_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE pawcare_db;

-- Users table
CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(150) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  phone VARCHAR(20),
  city VARCHAR(100),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Pets table (dog/cat only)
CREATE TABLE IF NOT EXISTS pets (
  id INT AUTO_INCREMENT PRIMARY KEY,
  owner_id INT NOT NULL,
  name VARCHAR(100) NOT NULL,
  species ENUM('dog','cat') NOT NULL,
  breed VARCHAR(100),
  age_years DECIMAL(4,1),
  weight_kg DECIMAL(5,2),
  gender ENUM('male','female','unknown') DEFAULT 'unknown',
  color VARCHAR(100),
  profile_photo VARCHAR(255),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (owner_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Health assessments
CREATE TABLE IF NOT EXISTS assessments (
  id INT AUTO_INCREMENT PRIMARY KEY,
  pet_id INT NOT NULL,
  user_id INT NOT NULL,
  symptoms JSON,
  risk_score INT DEFAULT 0,
  risk_level ENUM('low','moderate','high','critical') DEFAULT 'low',
  ai_diagnosis TEXT,
  first_aid_tips JSON,
  scan_image_path VARCHAR(255),
  scan_result TEXT,
  notes TEXT,
  assessed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (pet_id) REFERENCES pets(id) ON DELETE CASCADE,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Vaccination records
CREATE TABLE IF NOT EXISTS vaccinations (
  id INT AUTO_INCREMENT PRIMARY KEY,
  pet_id INT NOT NULL,
  vaccine_name VARCHAR(150) NOT NULL,
  given_date DATE NOT NULL,
  next_due_date DATE,
  vet_name VARCHAR(100),
  clinic_name VARCHAR(150),
  notes TEXT,
  FOREIGN KEY (pet_id) REFERENCES pets(id) ON DELETE CASCADE
);

-- AI chat history
CREATE TABLE IF NOT EXISTS chat_history (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  pet_id INT,
  role ENUM('user','assistant') NOT NULL,
  message TEXT NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Vet clinics
CREATE TABLE IF NOT EXISTS clinics (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(150) NOT NULL,
  address TEXT,
  city VARCHAR(100),
  phone VARCHAR(20),
  lat DECIMAL(10,8),
  lng DECIMAL(11,8),
  rating DECIMAL(2,1),
  is_24hr BOOLEAN DEFAULT FALSE,
  specialization VARCHAR(100)
);

-- Seed some clinics (Bhilai / Chhattisgarh area)
INSERT INTO clinics (name, address, city, phone, lat, lng, rating, is_24hr, specialization) VALUES
('City Vet Care', 'Supela, Bhilai', 'Bhilai', '0788-2281234', 21.2090, 81.3741, 4.5, TRUE, 'Dog & Cat'),
('Animal Health Centre', 'Sector 1, Bhilai', 'Bhilai', '0788-2282345', 21.2150, 81.3800, 4.2, FALSE, 'General'),
('PawsFirst Clinic', 'Durg Road, Durg', 'Durg', '0788-2290001', 21.1900, 81.2800, 4.7, TRUE, 'Dog & Cat'),
('Raipur Pet Hospital', 'VIP Road, Raipur', 'Raipur', '0771-4050505', 21.2514, 81.6296, 4.8, TRUE, 'All Pets'),
('Happy Paws Vet', 'Sunder Nagar, Raipur', 'Raipur', '0771-4060606', 21.2430, 81.6350, 4.3, FALSE, 'Dog & Cat');
