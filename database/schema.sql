-- ============================================================================
-- CyberShield Women - MySQL Database Schema
-- Matches the JPA entities in backend/src/main/java/com/trojans/cybershield/model
-- ============================================================================

CREATE DATABASE IF NOT EXISTS cybershield_women
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE cybershield_women;

CREATE TABLE IF NOT EXISTS users (
    firebase_uid VARCHAR(255) NOT NULL,
    full_name VARCHAR(255),
    phone_number VARCHAR(255),
    email VARCHAR(255),
    emergency_contact1 VARCHAR(255),
    emergency_contact2 VARCHAR(255),
    emergency_contact3 VARCHAR(255),
    PRIMARY KEY (firebase_uid)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS incidents (
    id BIGINT NOT NULL AUTO_INCREMENT,
    reported_by_uid VARCHAR(255),
    category VARCHAR(255),
    description VARCHAR(2000),
    latitude DOUBLE,
    longitude DOUBLE,
    status VARCHAR(255),
    created_at DATETIME(6),
    PRIMARY KEY (id),
    INDEX idx_incidents_reported_by_uid (reported_by_uid)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS evidence_meta (
    id BIGINT NOT NULL AUTO_INCREMENT,
    owner_uid VARCHAR(255),
    file_name VARCHAR(255),
    file_type VARCHAR(255),
    encrypted BIT(1) DEFAULT b'1',
    iv_base64 VARCHAR(255),
    extracted_text VARCHAR(255),
    encrypted_data LONGBLOB,
    uploaded_at DATETIME(6),
    PRIMARY KEY (id),
    INDEX idx_evidence_owner_uid (owner_uid)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS sos_alerts (
    id BIGINT NOT NULL AUTO_INCREMENT,
    triggered_by_uid VARCHAR(255),
    latitude DOUBLE,
    longitude DOUBLE,
    status VARCHAR(255),
    triggered_at DATETIME(6),
    PRIMARY KEY (id),
    INDEX idx_sos_triggered_by_uid (triggered_by_uid)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
