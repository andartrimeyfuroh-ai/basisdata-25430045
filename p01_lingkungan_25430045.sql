-- p01_lingkungan_25430045.sql
-- Password sengaja diganti penanda. JANGAN commit password asli.

CREATE DATABASE IF NOT EXISTS kopma_045
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

CREATE USER IF NOT EXISTS 'mhs_045'@'localhost' IDENTIFIED BY 'GANTI_PASSWORD';
GRANT ALL PRIVILEGES ON kopma_045.* TO 'mhs_045'@'localhost';
FLUSH PRIVILEGES;