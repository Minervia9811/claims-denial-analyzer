-- ================================================
-- Claims Denial Analyzer
-- Script 04: Denial Analysis Queries
-- Author: Nicholas Bromley
-- ================================================

USE ClaimsDenialDB;
GO

-- ─────────────────────────────────────────────
-- Q1: Overall denial rate and revenue at risk
-- ─────────────────────────────────────────────
SELECT
    ClaimStatus,
    COUNT(*)                        AS TotalClaims,
    ROUND(SUM(ClaimAmount), 2)      AS TotalAmount,
    ROUND(AVG(ClaimAmount), 2)      AS AvgAmount,
    ROUND(COUNT(*) * 100.0 
        / SUM(COUNT(*)) OVER(), 2)  AS PctOfTotal
FROM Claims
GROUP BY ClaimStatus
ORDER BY TotalClaims DESC;
GO

-- ─────────────────────────────────────────────
-- Q2: Denial rate by payer (who denies most?)
-- ─────────────────────────────────────────────
SELECT
    p.PayerName,
    p.PayerType,
    COUNT(c.ClaimID)                        AS TotalClaims,
    SUM(CASE WHEN c.ClaimStatus = 'Denied' 
             THEN 1 ELSE 0 END)             AS TotalDenied,
    ROUND(SUM(CASE WHEN c.ClaimStatus = 'Denied' 
             THEN 1.0 ELSE 0 END) 
          / COUNT(c.ClaimID) * 100, 2)      AS DenialRatePct,
    ROUND(SUM(CASE WHEN c.ClaimStatus = 'Denied' 
             THEN c.ClaimAmount ELSE 0 END), 2) AS AmountDenied
FROM Claims c
JOIN Payers p ON c.PayerID = p.PayerID
GROUP BY p.PayerName, p.PayerType
ORDER BY DenialRatePct DESC;
GO

-- ─────────────────────────────────────────────
-- Q3: Denial rate by provider (who struggles most?)
-- ─────────────────────────────────────────────
SELECT
    pr.ProviderName,
    pr.ProviderType,
    COUNT(c.ClaimID)                         AS TotalClaims,
    SUM(CASE WHEN c.ClaimStatus = 'Denied' 
             THEN 1 ELSE 0 END)              AS TotalDenied,
    ROUND(SUM(CASE WHEN c.ClaimStatus = 'Denied' 
             THEN 1.0 ELSE 0 END) 
          / COUNT(c.ClaimID) * 100, 2)       AS DenialRatePct,
    ROUND(SUM(CASE WHEN c.ClaimStatus = 'Denied' 
             THEN c.ClaimAmount ELSE 0 END), 2) AS AmountDenied
FROM Claims c
JOIN Providers pr ON c.ProviderID = pr.ProviderID
GROUP BY pr.ProviderName, pr.ProviderType
ORDER BY DenialRatePct DESC;
GO

-- ─────────────────────────────────────────────
-- Q4: Top denial reasons (what's causing denials?)
-- ─────────────────────────────────────────────
SELECT
    dr.ReasonCode,
    dr.ReasonDesc,
    COUNT(c.ClaimID)                    AS TotalDenials,
    ROUND(SUM(c.ClaimAmount), 2)        AS TotalAmountDenied,
    ROUND(COUNT(c.ClaimID) * 100.0 
        / SUM(COUNT(c.ClaimID)) OVER(), 2) AS PctOfDenials
FROM Claims c
JOIN DenialReasons dr ON c.DenialReasonID = dr.DenialReasonID
WHERE c.ClaimStatus = 'Denied'
GROUP BY dr.ReasonCode, dr.ReasonDesc
ORDER BY TotalDenials DESC;
GO

-- ─────────────────────────────────────────────
-- Q5: Denial rate by diagnosis category
-- ─────────────────────────────────────────────
SELECT
    d.Category,
    COUNT(c.ClaimID)                         AS TotalClaims,
    SUM(CASE WHEN c.ClaimStatus = 'Denied' 
             THEN 1 ELSE 0 END)              AS TotalDenied,
    ROUND(SUM(CASE WHEN c.ClaimStatus = 'Denied' 
             THEN 1.0 ELSE 0 END) 
          / COUNT(c.ClaimID) * 100, 2)       AS DenialRatePct
FROM Claims c
JOIN DiagnosisCodes d ON c.DiagnosisID = d.DiagnosisID
GROUP BY d.Category
ORDER BY DenialRatePct DESC;
GO

-- ─────────────────────────────────────────────
-- Q6: Monthly denial trend (are denials increasing?)
-- ─────────────────────────────────────────────
SELECT
    FORMAT(c.ClaimDate, 'yyyy-MM')          AS ClaimMonth,
    COUNT(c.ClaimID)                        AS TotalClaims,
    SUM(CASE WHEN c.ClaimStatus = 'Denied' 
             THEN 1 ELSE 0 END)             AS TotalDenied,
    ROUND(SUM(CASE WHEN c.ClaimStatus = 'Denied' 
             THEN 1.0 ELSE 0 END) 
          / COUNT(c.ClaimID) * 100, 2)      AS DenialRatePct
FROM Claims c
GROUP BY FORMAT(c.ClaimDate, 'yyyy-MM')
ORDER BY ClaimMonth;
GO

-- ─────────────────────────────────────────────
-- Q7: Average processing time by payer
-- ─────────────────────────────────────────────
SELECT
    p.PayerName,
    ROUND(AVG(CAST(c.DaysToProcess AS FLOAT)), 1) AS AvgDaysToProcess,
    MIN(c.DaysToProcess)                           AS MinDays,
    MAX(c.DaysToProcess)                           AS MaxDays
FROM Claims c
JOIN Payers p ON c.PayerID = p.PayerID
GROUP BY p.PayerName
ORDER BY AvgDaysToProcess DESC;
GO

PRINT 'All analysis queries complete.';