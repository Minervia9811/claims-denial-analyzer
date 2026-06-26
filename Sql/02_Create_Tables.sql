-- ================================================
-- Claims Denial Analyzer
-- Script 02: Create Tables
-- Author: Nicholas Bromley
-- ================================================

USE ClaimsDenialDB;
GO

-- 1. Payers (insurance companies)
CREATE TABLE Payers (
    PayerID       INT IDENTITY(1,1) PRIMARY KEY,
    PayerName     VARCHAR(100) NOT NULL,
    PayerType     VARCHAR(50) NOT NULL  -- Medicare, Medicaid, Commercial
);

-- 2. Providers (doctors / facilities)
CREATE TABLE Providers (
    ProviderID    INT IDENTITY(1,1) PRIMARY KEY,
    ProviderName  VARCHAR(100) NOT NULL,
    ProviderType  VARCHAR(50) NOT NULL,  -- Physician, Hospital, Clinic
    State         CHAR(2) NOT NULL
);

-- 3. Diagnosis Codes (ICD-10)
CREATE TABLE DiagnosisCodes (
    DiagnosisID   INT IDENTITY(1,1) PRIMARY KEY,
    ICD10Code     VARCHAR(10) NOT NULL,
    Description   VARCHAR(200) NOT NULL,
    Category      VARCHAR(100) NOT NULL
);

-- 4. Denial Reasons
CREATE TABLE DenialReasons (
    DenialReasonID   INT IDENTITY(1,1) PRIMARY KEY,
    ReasonCode       VARCHAR(10) NOT NULL,
    ReasonDesc       VARCHAR(200) NOT NULL
);

-- 5. Claims (main table)
CREATE TABLE Claims (
    ClaimID          INT IDENTITY(1,1) PRIMARY KEY,
    ClaimDate        DATE NOT NULL,
    ProviderID       INT NOT NULL REFERENCES Providers(ProviderID),
    PayerID          INT NOT NULL REFERENCES Payers(PayerID),
    DiagnosisID      INT NOT NULL REFERENCES DiagnosisCodes(DiagnosisID),
    ClaimAmount      DECIMAL(10,2) NOT NULL,
    ClaimStatus      VARCHAR(20) NOT NULL,  -- Approved, Denied, Pending
    DenialReasonID   INT REFERENCES DenialReasons(DenialReasonID),
    DaysToProcess    INT NOT NULL
);
GO

PRINT 'All 5 tables created successfully.';