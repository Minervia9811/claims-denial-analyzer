-- ================================================
-- Claims Denial Analyzer
-- Script 03: Seed Data (500 Claims)
-- Author: Nicholas Bromley
-- ================================================

USE ClaimsDenialDB;
GO

-- PAYERS
INSERT INTO Payers (PayerName, PayerType) VALUES
('Medicare',              'Government'),
('Medicaid',              'Government'),
('Blue Cross Blue Shield','Commercial'),
('Aetna',                'Commercial'),
('United Healthcare',     'Commercial'),
('Cigna',                'Commercial'),
('Humana',               'Commercial'),
('Molina Healthcare',     'Managed Care');

-- PROVIDERS
INSERT INTO Providers (ProviderName, ProviderType, State) VALUES
('Erie General Hospital',       'Hospital',  'PA'),
('UPMC Health System',          'Hospital',  'PA'),
('Cleveland Clinic',            'Hospital',  'OH'),
('Great Lakes Medical Group',   'Physician', 'PA'),
('Harborcreek Family Practice', 'Clinic',    'PA'),
('Penn State Health',           'Hospital',  'PA'),
('Allegheny Health Network',    'Hospital',  'PA'),
('Community Health Center',     'Clinic',    'PA'),
('Northwest Medical Center',    'Hospital',  'PA'),
('Millcreek Community Hospital','Hospital',  'PA');

-- DIAGNOSIS CODES (ICD-10)
INSERT INTO DiagnosisCodes (ICD10Code, Description, Category) VALUES
('E11.9',  'Type 2 Diabetes without complications',  'Endocrine'),
('I10',    'Essential Hypertension',                  'Cardiovascular'),
('J18.9',  'Pneumonia, unspecified',                 'Respiratory'),
('M54.5',  'Low back pain',                          'Musculoskeletal'),
('F32.9',  'Major depressive disorder',              'Mental Health'),
('Z00.00', 'General adult medical exam',             'Preventive'),
('I25.10', 'Atherosclerotic heart disease',          'Cardiovascular'),
('N18.3',  'Chronic kidney disease stage 3',         'Renal'),
('J44.1',  'COPD with acute exacerbation',           'Respiratory'),
('F41.1',  'Generalized anxiety disorder',           'Mental Health'),
('E78.5',  'Hyperlipidemia',                         'Endocrine'),
('Z12.31', 'Mammography screening',                  'Preventive'),
('K21.0',  'GERD with esophagitis',                  'Gastrointestinal'),
('M17.11', 'Primary osteoarthritis right knee',      'Musculoskeletal'),
('F20.9',  'Schizophrenia',                          'Mental Health');

-- DENIAL REASONS (standard payer codes)
INSERT INTO DenialReasons (ReasonCode, ReasonDesc) VALUES
('CO-4',  'Service inconsistent with provider type'),
('CO-11', 'Diagnosis inconsistent with procedure'),
('CO-16', 'Claim lacks information for adjudication'),
('CO-22', 'Care may be covered by another payer'),
('CO-29', 'Time limit for filing has expired'),
('CO-50', 'Non-covered service'),
('CO-97', 'Payment included in allowance for another service'),
('PR-1',  'Deductible amount not met');
GO

-- ================================================
-- GENERATE 500 SYNTHETIC CLAIMS
-- ================================================
DECLARE @i INT = 1;

WHILE @i <= 500
BEGIN
    DECLARE @ProviderID    INT           = (ABS(CHECKSUM(NEWID())) % 10) + 1;
    DECLARE @PayerID       INT           = (ABS(CHECKSUM(NEWID())) % 8)  + 1;
    DECLARE @DiagnosisID   INT           = (ABS(CHECKSUM(NEWID())) % 15) + 1;
    DECLARE @RandomDays    INT           = ABS(CHECKSUM(NEWID())) % 730;
    DECLARE @ClaimDate     DATE          = DATEADD(DAY, -@RandomDays, GETDATE());
    DECLARE @StatusRoll    INT           = ABS(CHECKSUM(NEWID())) % 100;
    DECLARE @ClaimStatus   VARCHAR(20);
    DECLARE @DenialReasonID INT          = NULL;
    DECLARE @ProviderType  VARCHAR(50);
    DECLARE @ClaimAmount   DECIMAL(10,2);
    DECLARE @DaysToProcess INT           = (ABS(CHECKSUM(NEWID())) % 45) + 1;

    -- Amount varies by provider type (realistic ranges)
    SELECT @ProviderType = ProviderType 
    FROM Providers 
    WHERE ProviderID = @ProviderID;

    SET @ClaimAmount = CASE @ProviderType
        WHEN 'Hospital'  THEN ROUND((ABS(CHECKSUM(NEWID())) % 9000) + 1500, 2)
        WHEN 'Physician' THEN ROUND((ABS(CHECKSUM(NEWID())) % 400)  + 100,  2)
        WHEN 'Clinic'    THEN ROUND((ABS(CHECKSUM(NEWID())) % 600)  + 150,  2)
        ELSE                  ROUND((ABS(CHECKSUM(NEWID())) % 500)  + 100,  2)
    END;

    -- Status: ~65% Approved, ~28% Denied, ~7% Pending
    IF @StatusRoll < 65
        SET @ClaimStatus = 'Approved';
    ELSE IF @StatusRoll < 93
    BEGIN
        SET @ClaimStatus    = 'Denied';
        SET @DenialReasonID = (ABS(CHECKSUM(NEWID())) % 8) + 1;
    END
    ELSE
        SET @ClaimStatus = 'Pending';

    INSERT INTO Claims 
        (ClaimDate, ProviderID, PayerID, DiagnosisID, 
         ClaimAmount, ClaimStatus, DenialReasonID, DaysToProcess)
    VALUES 
        (@ClaimDate, @ProviderID, @PayerID, @DiagnosisID,
         @ClaimAmount, @ClaimStatus, @DenialReasonID, @DaysToProcess);

    SET @i = @i + 1;
END;
GO

PRINT '500 synthetic claims inserted successfully.';