SET NOCOUNT ON;

DECLARE @PARM_YR INT  = 2026;
DECLARE @Start   DATE = DATEFROMPARTS(@PARM_YR - 2, 1, 1);
DECLARE @EndEx   DATE = DATEFROMPARTS(@PARM_YR + 1, 1, 1);

-- 1) Current standard contracts + their prior chain (priors keep any type).
IF OBJECT_ID('tempdb..#Chain') IS NOT NULL DROP TABLE #Chain;
SELECT
    k.contract_no, k.customer_no, k.salesperson,
    con.Name AS Customer,
    k.prior_contract_no  AS prior1,
    p1.prior_contract_no AS prior2
INTO #Chain
FROM Examinetics$Contract k
LEFT JOIN Examinetics$Contract p1  ON p1.contract_no = k.prior_contract_no
LEFT JOIN Examinetics$Contact  con ON con.No_        = k.customer_no
WHERE k.contract_status = 'active'
  AND k.contract_type NOT IN ('tc-m', 'client contract');
CREATE CLUSTERED INDEX IX_Chain ON #Chain(contract_no);

-- 2) Chain membership map (current -> itself + priors).
IF OBJECT_ID('tempdb..#Members') IS NOT NULL DROP TABLE #Members;
SELECT current_no, member_no
INTO #Members
FROM (
    SELECT contract_no, contract_no FROM #Chain
    UNION SELECT contract_no, prior1 FROM #Chain WHERE prior1 IS NOT NULL
    UNION SELECT contract_no, prior2 FROM #Chain WHERE prior2 IS NOT NULL

) m(current_no, member_no);
CREATE CLUSTERED INDEX IX_Members ON #Members(member_no, current_no);

-- 2b) Products on the CURRENT active pricing — the only line items we keep.
IF OBJECT_ID('tempdb..#CurrentProducts') IS NOT NULL DROP TABLE #CurrentProducts;
SELECT DISTINCT c.contract_no, pr.product_no
INTO #CurrentProducts
FROM #Chain c
JOIN Examinetics$Pricing pr ON pr.contract_no = c.contract_no;
CREATE CLUSTERED INDEX IX_CurProd ON #CurrentProducts(contract_no, product_no);

-- 3) THE heavy step — run ONCE, by service year, excluded products filtered out early.
IF OBJECT_ID('tempdb..#Activity') IS NOT NULL DROP TABLE #Activity;
SELECT
    cm.current_no AS contract_no,
    wol.No_       AS product_no,
    YEAR(woh.[Service Start Date]) AS Yr,
    SUM(CASE WHEN wol.[No_ Invoiced] > 0 THEN q.BestQty END)             AS InvQty,
    SUM(CASE WHEN wol.[No_ Invoiced] > 0 THEN q.BestQty * wol.Price END) AS InvRev,
    SUM(CASE WHEN wol.[No_ Invoiced] = 0 THEN q.BestQty END)             AS NonInvQty,
    SUM(CASE WHEN wol.[No_ Invoiced] = 0 THEN q.BestQty * wol.Price END) AS NonInvRev,
    COUNT(CASE WHEN wol.[No_ Invoiced] > 0 AND q.Minimum_No > 0 AND q.BestQty >= 1 AND q.BestQty <  q.Minimum_No THEN 1 END)        AS LowInvWOCount,
    SUM  (CASE WHEN wol.[No_ Invoiced] > 0 AND q.Minimum_No > 0 AND q.BestQty >= q.Minimum_No                    THEN q.BestQty END) AS HighInvQty,
    COUNT(CASE WHEN wol.[No_ Invoiced] = 0 AND q.Minimum_No > 0 AND q.BestQty >= 1 AND q.BestQty <  q.Minimum_No THEN 1 END)        AS LowNonInvWOCount,
    SUM  (CASE WHEN wol.[No_ Invoiced] = 0 AND q.Minimum_No > 0 AND q.BestQty >= q.Minimum_No                    THEN q.BestQty END) AS HighNonInvQty
INTO #Activity
FROM #Members cm
JOIN [Examinetics$Work Order Header] woh ON woh.contract_no = cm.member_no
JOIN [Examinetics$Work Order Line]   wol ON woh.No_ = wol.[Work Order No_]
LEFT JOIN Examinetics$Pricing        p   ON p.contract_no = woh.contract_no AND p.product_no = wol.No_
CROSS APPLY (
    SELECT
        COALESCE(
            CASE WHEN (woh.Invoiced = 0 AND woh.Closed = 0) OR (wol.Price <= 0) THEN NULL
                 ELSE CASE WHEN wol.[Billing Option] = 'BILLABLE'
                           THEN CASE WHEN wol.[No_ Invoiced] > 0 THEN wol.[No_ Invoiced]
                                     ELSE wol.[No_ Completed] END
                      END
            END,
            CASE WHEN wol.[No_ Invoiced]  > 0 THEN wol.[No_ Invoiced]
                 WHEN wol.[No_ Completed] > 0 THEN wol.[No_ Completed]
                 WHEN wol.invoice_ready   > 0 THEN wol.invoice_ready
                 WHEN wol.[No_ Serviced]  > 0 THEN wol.[No_ Serviced]
                 WHEN wol.[No_ Scheduled] > 0 THEN wol.[No_ Scheduled]
                 ELSE wol.[No_ Sold] END
        ) AS BestQty,
        CASE WHEN p.minimum > 0 AND p.price > 0 THEN ROUND(p.minimum / p.price, 0) ELSE 0 END AS Minimum_No
) q
WHERE woh.[Service Start Date] >= @Start AND woh.[Service Start Date] < @EndEx
  AND woh.lost = 0
  AND wol.[Billing Option] = 'BILLABLE'
  AND NOT (woh.Status = 'open' AND woh.warning_flag = 1)
  AND EXISTS (SELECT 1 FROM #CurrentProducts cp
              WHERE cp.contract_no = cm.current_no AND cp.product_no = wol.No_)
GROUP BY cm.current_no, wol.No_, YEAR(woh.[Service Start Date])
OPTION (RECOMPILE);
CREATE CLUSTERED INDEX IX_Activity ON #Activity(contract_no, product_no, Yr);

-- 4) Final assembly — anchored on the CURRENT contract's pricing only.
SELECT
    c.contract_no, c.customer_no, c.Customer, c.salesperson, p26.product_no,

    -- 2026 pricing
    p26.price                  AS Price_2026,
    p26.minimum                AS Minimum_2026,
    m.MinimumNo                AS MinimumNo_2026,

    -- 2026 volume / revenue
    ISNULL(a26.InvQty,0)       AS InvQty_2026,
    ISNULL(a26.InvRev,0)       AS InvRev_2026,
    ISNULL(a26.NonInvQty,0)    AS NonInvQty_2026,
    ISNULL(a26.NonInvRev,0)    AS NonInvRev_2026,
    t.TotalQty                 AS TotalQty_2026,
    t.TotalRev                 AS TotalRev_2026,
    e.EffectiveUnits           AS EffectiveUnits_2026,

    -- 2025
    p25.price AS Price_2025, p25.minimum AS Minimum_2025,
    CASE WHEN p25.minimum > 0 AND p25.price > 0 THEN ROUND(p25.minimum/p25.price,0) ELSE 0 END AS MinimumNo_2025,
    ISNULL(a25.InvQty,0) AS InvQty_2025, ISNULL(a25.InvRev,0) AS InvRev_2025,

    -- 2024
    p24.price AS Price_2024, p24.minimum AS Minimum_2024,
    CASE WHEN p24.minimum > 0 AND p24.price > 0 THEN ROUND(p24.minimum/p24.price,0) ELSE 0 END AS MinimumNo_2024,
    ISNULL(a24.InvQty,0) AS InvQty_2024, ISNULL(a24.InvRev,0) AS InvRev_2024
FROM #Chain c
JOIN Examinetics$Pricing p26 ON p26.contract_no = c.contract_no
LEFT JOIN Examinetics$Pricing p25 ON p25.contract_no = c.prior1 AND p25.product_no = p26.product_no
LEFT JOIN Examinetics$Pricing p24 ON p24.contract_no = c.prior2 AND p24.product_no = p26.product_no
LEFT JOIN #Activity a26 ON a26.contract_no = c.contract_no AND a26.product_no = p26.product_no AND a26.Yr = @PARM_YR
LEFT JOIN #Activity a25 ON a25.contract_no = c.contract_no AND a25.product_no = p26.product_no AND a25.Yr = @PARM_YR - 1
LEFT JOIN #Activity a24 ON a24.contract_no = c.contract_no AND a24.product_no = p26.product_no AND a24.Yr = @PARM_YR - 2
CROSS APPLY (SELECT CASE WHEN p26.minimum > 0 AND p26.price > 0
                         THEN ROUND(p26.minimum/p26.price,0) ELSE 0 END AS MinimumNo) m
CROSS APPLY (SELECT
        ISNULL(a26.InvQty,0)        + ISNULL(a26.NonInvQty,0)        AS TotalQty,
        ISNULL(a26.InvRev,0)        + ISNULL(a26.NonInvRev,0)        AS TotalRev,
        ISNULL(a26.LowInvWOCount,0) + ISNULL(a26.LowNonInvWOCount,0) AS LowWOCount,
        ISNULL(a26.HighInvQty,0)    + ISNULL(a26.HighNonInvQty,0)    AS HighQty
    ) t
CROSS APPLY (SELECT CASE WHEN m.MinimumNo > 0
                         THEN t.HighQty + t.LowWOCount * m.MinimumNo
                         ELSE t.TotalQty END AS EffectiveUnits) e
ORDER BY c.salesperson, c.contract_no, p26.product_no
OPTION (RECOMPILE);
