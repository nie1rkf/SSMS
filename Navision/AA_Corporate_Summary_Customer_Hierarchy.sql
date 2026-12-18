--==============================================================================================
-- XM_Subscription_Facility
--==============================================================================================

DECLARE @PARM_CLIENTID	VARCHAR(12)
SET @PARM_CLIENTID = '111248'

DECLARE @PARM_IsScheduled	INT
SET @PARM_IsScheduled = 0	-- No
SET @PARM_IsScheduled = 1	-- Yes
SET @PARM_IsScheduled = 2	-- Koch PKG	110432
SET @PARM_IsScheduled = 3	-- Koch C&C 216987
SET @PARM_IsScheduled = 4	-- Koch NACP 211709
SET @PARM_IsScheduled = 5	-- Koch BLDG 102179
SET @PARM_IsScheduled = 6	-- Koch WFS	223007
SET @PARM_IsScheduled = 7	-- Leigh Hansen South only
SET @PARM_IsScheduled = 8	-- Leigh Hansen North only
SET @PARM_IsScheduled = 9	-- Ardagh Glass Facilities (247198) only
SET @PARM_IsScheduled = 12	-- CEM-Cement Division (211847) only
SET @PARM_IsScheduled = 13	-- PIPE-Concrete Pipe Division (211848) only
SET @PARM_IsScheduled = 14	-- CEM-State of Florida Locations only
SET @PARM_IsScheduled = 15	-- Coca Cola CCNA Locations only
SET @PARM_IsScheduled = 16	-- Coca Cola CCR Locations only
SET @PARM_IsScheduled = 17	-- Quckrete Rinker Locations only
SET @PARM_IsScheduled = 18	-- Arconic Kawneer Division only


IF @PARM_IsScheduled = 0  -- No
BEGIN
	SELECT	ORG_ID
	FROM DataPipe_PROD.dbo.EXM_ORGINFO O9
	WHERE PARENT_ORG_ID = @PARM_CLIENTID
		AND INACTIVE = 0
END
ELSE
IF @PARM_IsScheduled = 1 AND @PARM_CLIENTID NOT IN ('110582', '111248') -- Yes except for Leigh Hansen North & South and Ardagh Glass
BEGIN
	SELECT	ORG_ID
	FROM DataPipe_PROD.dbo.EXM_ORGINFO O9
	WHERE PARENT_ORG_ID = @PARM_CLIENTID
		AND INACTIVE = 0
END
ELSE
IF @PARM_IsScheduled = 2	-- Koch PKG 110432
BEGIN
	SELECT * FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('110432')
END
ELSE
IF @PARM_IsScheduled = 3	-- Koch C&C 216987
BEGIN
	SELECT * FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('216987')
END
ELSE
IF @PARM_IsScheduled = 4	-- Koch NACP 211709
BEGIN
	SELECT * FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('211709')
END
ELSE
IF @PARM_IsScheduled = 5	-- Koch BLDG (102179)
BEGIN
	SELECT * FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('102179')
END
ELSE
IF @PARM_IsScheduled = 6	-- Koch WFS (223007)
BEGIN
	SELECT * FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('223007')
END
ELSE
IF @PARM_IsScheduled = 7 AND @PARM_CLIENTID = '110582' -- Yes for Leigh Hansen South only
BEGIN
	SELECT * FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('221401')
END
ELSE
IF @PARM_IsScheduled = 8 AND @PARM_CLIENTID = '110582' -- Yes for Leigh Hansen North only
BEGIN
	SELECT * FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('217199')
END
ELSE
IF @PARM_IsScheduled = 9 AND @PARM_CLIENTID = '111248' -- Yes for Ardagh Glass Facilities (247198) only
BEGIN
	SELECT * FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('247198')
END
ELSE
IF @PARM_IsScheduled = 12	-- CEM-Cement Division only (211847)
BEGIN
	SELECT * FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('211847')
END
ELSE
IF @PARM_IsScheduled = 13	-- PIPE-Concrete Pipe Division only (211848)
BEGIN
	SELECT * FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('211848')
END
ELSE
IF @PARM_IsScheduled = 14	-- CEM-State of Florida Locations only
BEGIN
	SELECT	No_ AS ORG_ID
	FROM dbo.Examinetics$Customer
	WHERE company_no = @PARM_CLIENTID
		AND Inactive = 0
		AND County = 'FL'
END
ELSE
IF @PARM_IsScheduled = 15	--Coca Cola CCNA Locations only (110007)
BEGIN
	SELECT * FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('110007')
END
ELSE
IF @PARM_IsScheduled = 16	--Coca Cola CCR Locations only (218570)
BEGIN
	SELECT * FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('218570')
END
ELSE
IF @PARM_IsScheduled = 17	-- Quckrete Rinker Locations only (258660)
BEGIN
	SELECT * FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('258660')
END
ELSE
IF @PARM_IsScheduled = 18	-- Arconic Kawneer Division only (258337)
BEGIN
	SELECT * FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('258337')
END

/*
--==============================================================================================
-- XM_IsScheduled
--==============================================================================================
SELECT	0 AS VAL, 'No' AS Label
UNION ALL
SELECT	1 AS VAL, 'Yes' AS Label
UNION ALL
SELECT	2 AS VAL, 'Koch PKG' AS Label
UNION ALL
SELECT	3 AS VAL, 'Koch C&C' AS Label
UNION ALL
SELECT	4 AS VAL, 'Koch NACP' AS Label
UNION ALL
SELECT	5 AS VAL, 'Koch BLDG' AS Label
UNION ALL
SELECT	6 AS VAL, 'Koch WFS' AS Label
UNION ALL
SELECT	7 AS VAL, 'Leigh Hansen South' AS Label
UNION ALL
SELECT	8 AS VAL, 'Leigh Hansen North' AS Label
UNION ALL
SELECT	9 AS VAL, 'Ardagh Glass Facilities (247198) only' AS Label
UNION ALL
SELECT	12 AS VAL, 'CEM-Cement Division (211847) only' AS Label
UNION ALL
SELECT	13 AS VAL, 'PIPE-Concrete Pipe Division (211848) only' AS Label
UNION ALL
SELECT	14 AS VAL, 'CEM-State of Florida Locations only' AS Label
UNION ALL
SELECT	15 AS VAL, 'Coca Cola CCNA Locations only' AS Label
UNION ALL
SELECT	16 AS VAL, 'Coca Cola CCR Locations only' AS Label
UNION ALL
SELECT	17 AS VAL, 'Quckrete Rinker Locations only' AS Label
UNION ALL
SELECT	18 AS VAL, 'Arconic Kawneer Division only' AS Label
*/