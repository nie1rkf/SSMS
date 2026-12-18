
DECLARE @PARM_CLIENTID	VARCHAR(12)
SET @PARM_CLIENTID = '102154'

DECLARE @PARM_IsScheduled	INT
SET @PARM_IsScheduled = 0	-- No
SET @PARM_IsScheduled = 1	-- Yes
SET @PARM_IsScheduled = 2	-- Koch PKG	110432
SET @PARM_IsScheduled = 3	-- Koch C&C 216987
SET @PARM_IsScheduled = 4	-- Koch NACP 211709
SET @PARM_IsScheduled = 5	-- Koch BLDG (Lumber) 102179
SET @PARM_IsScheduled = 6	-- Koch BLDG (Plywood) 102179
SET @PARM_IsScheduled = 7	-- Koch BLDG (Gypsum) 102179
SET @PARM_IsScheduled = 8	-- Koch BLDG (OSB) 102179
SET @PARM_IsScheduled = 9	-- Koch BLDG (Chemical) 102179
SET @PARM_IsScheduled = 10	-- Koch BLDG (Particle board (Engineered Wood) 102179
SET @PARM_IsScheduled = 11	-- Koch WFS	223007
SET @PARM_IsScheduled = 12	-- Koch FHR	110525\212665
SET @PARM_IsScheduled = 13	-- BASF Locations
SET @PARM_IsScheduled = 15	-- COKE CCNA Location
SET @PARM_IsScheduled = 16	-- COKE CCR Locations
SET @PARM_IsScheduled = 17	-- FPL-D Locations
SET @PARM_IsScheduled = 18	-- FPL-G Locations
SET @PARM_IsScheduled = 19	-- Nextexa Locations
SET @PARM_IsScheduled = 20	-- Exxon Mobile (OTX Energy)
SET @PARM_IsScheduled = 21	-- Conti Group Wayne Farms Division
SET @PARM_IsScheduled = 22	-- Koch GAPAC Business Units

IF @PARM_IsScheduled = 0  -- No
BEGIN
	SELECT	O9.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM dbo.EXM_ORGINFO O9
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = O9.ORG_ID
	WHERE O9.PARENT_ORG_ID = @PARM_CLIENTID
		AND O9.INACTIVE = 0
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 1	-- Yes
BEGIN
	SELECT	O9.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM dbo.EXM_ORGINFO O9
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = O9.ORG_ID
	WHERE O9.PARENT_ORG_ID = @PARM_CLIENTID
		AND O9.INACTIVE = 0
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 2	-- Koch PKG 110432
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('110432') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 3	-- Koch C&C 216987
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('216987') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 4	-- Koch NACP 211709
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('211709') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 5	-- Koch BLDG (Lumber) 102179
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('102179') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	WHERE CHARINDEX('GP LUMBER', A.ORG_NAME) > 0
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 6	-- Koch BLDG (Plywood) 102179
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('102179') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	WHERE CHARINDEX('GP PLYWOOD', A.ORG_NAME) > 0
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 7	-- Koch BLDG (Gypsum) 102179
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('102179') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	WHERE CHARINDEX('GP GYPSUM', A.ORG_NAME) > 0
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 8	-- Koch BLDG (OSB) 102179
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('102179') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	WHERE CHARINDEX('GP OSB', A.ORG_NAME) > 0
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 9	-- Koch BLDG (Chemical) 102179
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('102179') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	WHERE CHARINDEX('GP CHEM', A.ORG_NAME) > 0
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 10	-- Koch BLDG (Particle board (Engineered Wood) 102179
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('102179') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	WHERE CHARINDEX('GP EWP', A.ORG_NAME) > 0
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 11	-- Koch WFS 223007
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('223007') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 12	-- Koch FHR	110525\212665
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL, B.SORT
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('212665') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	UNION ALL
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL, B.SORT
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('219804') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	UNION ALL
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL, B.SORT
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('219805') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	UNION ALL
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL, B.SORT
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('219806') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 15	-- COKE CCNA 110006\110007
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('110007') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 13  -- BASF Locations
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM dbo.EXM_ORGINFO A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	WHERE A.PARENT_ORG_ID = @PARM_CLIENTID
		AND A.INACTIVE = 0
		AND A.ORG_NAME NOT LIKE ('%NHCP%')
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 16	-- COKE CCR	110006\218570
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('218570') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 17	-- FPL-D DIVISION
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM dbo.EXM_ORGINFO A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	WHERE A.PARENT_ORG_ID = @PARM_CLIENTID
		AND A.INACTIVE = 0
		AND A.ORG_NAME LIKE 'FPL-D%'
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 18	-- FPL-G DIVISION
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM dbo.EXM_ORGINFO A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	WHERE A.PARENT_ORG_ID = @PARM_CLIENTID
		AND A.INACTIVE = 0
		AND A.ORG_NAME LIKE 'FPL-G%'
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 19	-- FPL-NEXTERA DIVISION
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM dbo.EXM_ORGINFO A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	WHERE A.PARENT_ORG_ID = @PARM_CLIENTID
		AND A.INACTIVE = 0
		AND A.ORG_NAME LIKE 'NEXTERA%'
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 20	-- Exxon Mobile (OTX Energy)
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('262320') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 21	-- Conti Group Wayne Farms Division
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('103512') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 22	-- Koch GAPAC Business Units
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL, B.SORT
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('110432') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	UNION ALL
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL, B.SORT
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('102179') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	UNION ALL
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL, B.SORT
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('100930') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	UNION ALL
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL, B.SORT
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('223007') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 23	-- Westrock CORRUGATED PACKAGING DIVISION
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('230085') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 24	-- Westrock FOLDING CARTON DIVISION
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('230080') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 25	-- Westrock MERCHANDISING DISPLAY DIVISION
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('230084') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 26	-- Westrock MULTI PACKAGING SOLUTIONS
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('261391') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 27	-- Westrock RECYCLING DIVISION
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('230092') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 28	-- Westrock RTS PACKAGING DIVISION
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('230083') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 29	-- Westrock CONSUMER PACKAGING MILLS  AND CORRUGATED MILLS DIVISION
BEGIN
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL, B.SORT
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('230081') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	UNION ALL
	SELECT	A.ORG_ID, B.LinedName + ' (' + B.ORG_ID + ')'  AS ORG_LABEL, B.SORT
	FROM MIS_Reports.dbo.uf_NAV_CustomerHierarchyList('230090') A
		INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchy3 B ON B.ORG_ID = A.ORG_ID
	ORDER BY B.SORT
END
ELSE
IF @PARM_IsScheduled = 30	-- MidAmerican Energy exluding the Northern Natural Gas division
BEGIN
	SELECT ORG_ID, LinedName + ' (' + ORG_ID + ')'  AS ORG_LABEL
	FROM DataPipe_PROD.dbo.EXM_CustomerHierarchy3
	WHERE COMPANY = @PARM_CLIENTID
		AND HIERARCHY NOT LIKE '110752\103471%'
		AND ORG_NUM = '9'
	ORDER BY SORT
END