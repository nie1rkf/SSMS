SET NOCOUNT ON;

CREATE TABLE #TBL_WOs
(
      WO_No               VARCHAR(20)  NOT NULL
    , WO_No_NAV           VARCHAR(20)  COLLATE Latin1_General_100_CI_AS NOT NULL
    , ORG9_ID             VARCHAR(20)  NULL
    , ORG9_NAME           VARCHAR(100) NULL
    , Service_Start_Date  DATETIME     NULL
    , Service_End_Date    DATETIME     NULL
);

CREATE TABLE #TBL_NewTech
(
      WO_No          VARCHAR(20)
    , OHS_Name       VARCHAR(50)
    , NewTechMonths  INT
    , NewTech        VARCHAR(50)
);

CREATE TABLE #TBL_DTA
(
      RID            INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED
    , ORG2_ID        VARCHAR(12)
    , ORG2_NAME      VARCHAR(50)
    , ORG9_ID        VARCHAR(12)
    , ORG9_NAME      VARCHAR(50)
    , REG_AGENCY     VARCHAR(20)
    , WO_No          VARCHAR(20)
    , ROW_No         INT
    , EMPLOYEE_ID    VARCHAR(20)
    , LAST_NAME      VARCHAR(30)
    , FIRST_NAME     VARCHAR(30)
    , BIRTH_DATE     DATETIME
    , TEST_TYPE      VARCHAR(10)
    , TEST_DATETIME  DATETIME
    , Left_STS       INT
    , Right_STS      INT
    , Left_PR        INT
    , Right_PR       INT
    , NAME_KEY       AS (LAST_NAME + ', ' + FIRST_NAME) PERSISTED
);

CREATE TABLE #TBL_HYDRA
(
      RID            INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED
    , ORG2_ID        VARCHAR(12)
    , ORG2_NAME      VARCHAR(50)
    , ORG9_ID        VARCHAR(12)
    , ORG9_NAME      VARCHAR(50)
    , INACTIVE       INT
    , REG_AGENCY     VARCHAR(20)
    , WO_No          VARCHAR(20)
    , ROW_No         INT
    , EMPLOYEE_ID    VARCHAR(20)
    , LAST_NAME      VARCHAR(30)
    , FIRST_NAME     VARCHAR(30)
    , BIRTH_DATE     DATETIME
    , TEST_TYPE      VARCHAR(10)
    , TEST_DATETIME  DATETIME
    , Left_STS       INT
    , Right_STS      INT
    , Left_PR        INT
    , Right_PR       INT
    , NAME_KEY       AS (LAST_NAME + ', ' + FIRST_NAME) PERSISTED
);

/*==============================================================================
  1.  WORK ORDERS  -- pending initial assignment (audio review)
      Carries the Navision header columns so nothing downstream has to
      re-join EXM_NAVISION or apply a COLLATE.
==============================================================================*/
INSERT INTO #TBL_WOs
	SELECT DISTINCT
		  B.WO_No
		, B.WO_No					AS WO_No_NAV
		, WOH.[Customer No_]		AS ORG9_ID
		, UPPER(WOH.[Customer Name]) AS ORG9_NAME
		, WOH.[Service Start Date]	 AS Service_Start_Date
		, WOH.[Service End Date]	 AS Service_End_Date
	FROM dbo.EXMFLW_Entities E
		INNER JOIN dbo.BATCH B ON  B.BATCH_ID = E.BATCH_ID
							AND B.Source_Type = 'UNIT'
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH  ON WOH.No_ = B.WO_No COLLATE Latin1_General_100_CI_AS
	WHERE E.CurrentBaseStateID = 19;   -- Pending Initial Assignment (Audio Review)

/* Make this UNIQUE if you want a free duplicate-work-order check.
   It will only fail if WOH has more than one header per No_.          */
CREATE CLUSTERED INDEX  IX_WOs      ON #TBL_WOs(WO_No);
CREATE NONCLUSTERED INDEX IX_WOs_NAV ON #TBL_WOs(WO_No_NAV);

/*==============================================================================
  2.  NEW TECHS PER WORK ORDER
==============================================================================*/
INSERT INTO #TBL_NewTech
	SELECT DISTINCT  W.WO_No
			, R.Name	AS OHS_Name
			, DATEDIFF(MONTH, R.[Employment Date], W.Service_Start_Date) AS NewTechMonths
			, CASE WHEN DATEDIFF(MONTH, R.[Employment Date], W.Service_Start_Date) <= 3 THEN R.Name ELSE 'No' END AS NewTech
	FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
		INNER JOIN #TBL_WOs W ON W.WO_No_NAV = RSE.[Work Order No_]
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Resource] R ON R.No_ = RSE.No_
	WHERE RSE.Type    = 1
		AND RSE.Purpose = 'SHIFT'
		AND RSE.No_    <> ''
		AND CHARINDEX('Tech',  RSE.Description) = 0
		AND CHARINDEX('Nurse', RSE.Description) = 0
		AND CHARINDEX('XRAY',  RSE.Description) = 0;

CREATE CLUSTERED INDEX IX_NewTech ON #TBL_NewTech(WO_No);

/*-- pre-aggregate once, off a DISTINCT driver, instead of once per row -------*/
SELECT T.WO_No
     , STUFF((SELECT DISTINCT CHAR(10) + N.NewTech
              FROM #TBL_NewTech N
              WHERE N.WO_No = T.WO_No
              FOR XML PATH(''), TYPE).value('.', 'VARCHAR(MAX)'), 1, 1, '') AS NewTech
INTO #TBL_NewTechAgg
FROM
(
	SELECT DISTINCT WO_No
	FROM #TBL_NewTech
) T

CREATE CLUSTERED INDEX IX_NewTechAgg ON #TBL_NewTechAgg(WO_No);

/*==============================================================================
  3.  FDI STAGING  -- materialized so the four equality keys can drive the
      join and the LIKE is only a residual filter.
==============================================================================*/
SELECT DISTINCT I.WorkOrder AS WO_No
		, I.Tech
		, I.Unit
		, LEFT(P.Employee_ID, 9)            AS FDI_EMPLOYEE_ID
		, P.Current_XID                     AS XID
		, FDIH.Test_Date + FDIH.Test_Time   AS FDI_TestDateTime
INTO #TBL_FDI
FROM EXM_Staging.dbo.EXM_FDI_Import I
	INNER JOIN EXM_Staging.dbo.EXM_FDI_PERSONNEL P ON  P.ImportId     = I.ImportId
											AND P.ImportStatus <> 'Exception'
	LEFT JOIN EXM_Staging.dbo.EXM_FDI_Hearing FDIH ON  FDIH.ImportId     = P.ImportId
									  AND FDIH.Employee_ID  = P.Employee_ID
									  AND FDIH.ImportStatus <> 'Complete_Not_Imported'
WHERE I.OriginalImportDate > '2024-07-27 07:11:38.040';

CREATE CLUSTERED INDEX IX_FDI
    ON #TBL_FDI(WO_No, Tech, Unit, FDI_TestDateTime);


/*==============================================================================
  4.  DTA SIDE
==============================================================================*/
INSERT INTO #TBL_DTA
	SELECT	DISTINCT M.ClientID				AS ORG2_ID
			, O2.ORG_NAME					AS ORG2_NAME
			, D.FacilityID					AS ORG9_ID
			, O9.ORG_NAME					AS ORG9_NAME
			, O9.REGULATORY_AGENCY			AS REG_AGENCY
			, M.WorkOrder					AS WO_No
			, DENSE_RANK() OVER (PARTITION BY D.LastName + ', ' + D.FirstName, CASE WHEN YEAR(D.DateOfBirth) < 1900 THEN '19700101' ELSE D.DateOfBirth END ORDER BY H.TestDateTime DESC) AS ROW_No
			, CASE WHEN D.EmployeeID <> FDI.XID AND FDI.XID IS NOT NULL THEN FDI.XID ELSE LEFT(D.EmployeeID, 9) END AS EMPLOYEE_ID
			, LEFT(D.LastName, 30)		AS LAST_NAME
			, LEFT(D.FirstName, 30)		AS FIRST_NAME
			, CASE WHEN YEAR(D.DateOfBirth) < 1900 THEN '19700101' ELSE D.DateOfBirth END AS BIRTH_DATE
			, H.TestType					AS TEST_TYPE
			, H.TestDateTime				AS TEST_DATETIME
			, COALESCE(H.LeftEarSTS, 0)		AS Left_STS
			, COALESCE(H.RightEarSTS, 0)	AS Right_STS
			, COALESCE(H.LeftEarPR, 0)		AS Left_PR
			, COALESCE(H.RightEarPR, 0)		AS Right_PR
	FROM DataTransferAccumulator.dbo.Manifest M
		INNER JOIN #TBL_WOs W ON W.WO_No = M.WorkOrder
		INNER JOIN DataPipe_PROD.dbo.EXM_ORGINFO O2 ON O2.ORG_ID = M.ClientID
		INNER JOIN DataTransferAccumulator.dbo.Payload P ON  P.ID = M.PayloadID
													  AND P.ProcessedName = 'HearingConservationCompleted'
													  AND P.Status       <> 'Duplicate'
		INNER JOIN DataTransferAccumulator.dbo.HearingTestResults H ON H.PayloadID = M.PayloadID
		INNER JOIN DataTransferAccumulator.dbo.Demographics D ON D.PayloadID = H.PayloadID
		LEFT JOIN DataPipe_PROD.dbo.EXM_ORGINFO O9 ON O9.ORG_ID = D.FacilityID
		LEFT JOIN #TBL_FDI FDI ON FDI.WO_No = M.WorkOrder
							  AND FDI.Tech = M.eCaptureUser
							  AND FDI.Unit = M.TestSpace
							  AND FDI.FDI_TestDateTime = H.TestDateTime
							  AND D.EmployeeID LIKE FDI.FDI_EMPLOYEE_ID + '%';

CREATE NONCLUSTERED INDEX IX_DTA_EMP
    ON #TBL_DTA(EMPLOYEE_ID, BIRTH_DATE, TEST_DATETIME) INCLUDE (RID);
CREATE NONCLUSTERED INDEX IX_DTA_NAME
    ON #TBL_DTA(NAME_KEY, BIRTH_DATE, TEST_DATETIME)    INCLUDE (RID);

/*==============================================================================
  5.  HYDRA SIDE
==============================================================================*/
INSERT INTO #TBL_HYDRA
	SELECT	DISTINCT H.ORG2_ID				AS ORG2_ID
			, O2.ORG_NAME					AS ORG2_NAME
			, H.ORG9_ID						AS ORG9_ID
			, O9.ORG_NAME					AS ORG9_NAME
			, O9.INACTIVE					AS INACTIVE
			, O9.REGULATORY_AGENCY			AS REG_AGENCY
			, B.WO_No						AS WO_No
			, DENSE_RANK() OVER (PARTITION BY P.LAST_NAME + ', ' + P.FIRST_NAME, P.BIRTH_DATE ORDER BY H.TEST_DATE + H.TEST_TIME DESC) AS ROW_No
			, H.EMPLOYEE_ID					AS EMPLOYEE_ID
			, P.LAST_NAME					AS LAST_NAME
			, P.FIRST_NAME					AS FIRST_NAME
			, P.BIRTH_DATE					AS BIRTH_DATE
			, H.TEST_TYPE					AS TEST_TYPE
			, H.TEST_DATE + H.TEST_TIME		AS TEST_DATETIME
			, COALESCE(EH.Left_STS, 0)		AS Left_STS
			, COALESCE(EH.Right_STS, 0)		AS Right_STS
			, COALESCE(EH.Left_PR, 0)		AS Left_PR
			, COALESCE(EH.Right_PR, 0)		AS Right_PR
	FROM DataPipe_PROD.dbo.HEARING H
		INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
		INNER JOIN #TBL_WOs W ON W.WO_No = B.WO_No
		INNER JOIN DataPipe_PROD.dbo.EXM_ORGINFO O2 ON O2.ORG_ID = H.ORG2_ID
		INNER JOIN DataPipe_PROD.dbo.PERSONNEL P ON P.EMPLOYEE_ID = H.EMPLOYEE_ID
		LEFT JOIN DataPipe_PROD.dbo.EXM_Hearing EH ON  EH.EMPLOYEE_ID = H.EMPLOYEE_ID
											  AND EH.TEST_DATE   = H.TEST_DATE
											  AND EH.TEST_TIME   = H.TEST_TIME
		LEFT JOIN DataPipe_PROD.dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID;

CREATE NONCLUSTERED INDEX IX_HYD_EMP
    ON #TBL_HYDRA(EMPLOYEE_ID, BIRTH_DATE, TEST_DATETIME) INCLUDE (RID);
CREATE NONCLUSTERED INDEX IX_HYD_NAME
    ON #TBL_HYDRA(NAME_KEY, BIRTH_DATE, TEST_DATETIME)    INCLUDE (RID);

/*==============================================================================
  6.  THE MATCH  --  replaces  FULL OUTER JOIN ... ON (A AND B AND C) OR (D AND B AND C)

      An OR of two equality sets is the UNION of those sets, so this is
      logically identical to the original ON clause -- but each half is now
      a plain equality join the optimizer can hash.
==============================================================================*/
SELECT DtaRID, HydRID
INTO #MAP
FROM (
        SELECT D.RID, H.RID
        FROM #TBL_DTA D
        JOIN #TBL_HYDRA H
              ON  H.EMPLOYEE_ID   = D.EMPLOYEE_ID
              AND H.BIRTH_DATE    = D.BIRTH_DATE
              AND H.TEST_DATETIME = D.TEST_DATETIME

        UNION      -- UNION, not UNION ALL: dedupes pairs that match both ways

        SELECT D.RID, H.RID
        FROM #TBL_DTA D
        JOIN #TBL_HYDRA H
              ON  H.NAME_KEY      = D.NAME_KEY
              AND H.BIRTH_DATE    = D.BIRTH_DATE
              AND H.TEST_DATETIME = D.TEST_DATETIME
     ) p (DtaRID, HydRID);

CREATE UNIQUE CLUSTERED INDEX IX_MAP   ON #MAP(DtaRID, HydRID);
CREATE NONCLUSTERED INDEX     IX_MAP_H ON #MAP(HydRID);

/*-- matched pairs + unmatched rows on each side = the full outer result set --*/
SELECT DtaRID, HydRID
INTO #PAIRS
FROM #MAP
UNION ALL
SELECT D.RID, NULL
FROM #TBL_DTA D
WHERE NOT EXISTS (SELECT 1 FROM #MAP M WHERE M.DtaRID = D.RID)
UNION ALL
SELECT NULL, H.RID
FROM #TBL_HYDRA H
WHERE NOT EXISTS (SELECT 1 FROM #MAP M WHERE M.HydRID = H.RID);

CREATE CLUSTERED INDEX IX_PAIRS ON #PAIRS(DtaRID, HydRID);

/*==============================================================================
  7.  FINAL RESULT
      NewTech is joined AFTER the aggregate so the GROUP BY key stays short.
==============================================================================*/
SELECT  G.WO_No
      , G.ORG2_ID
      , G.ORG2_NAME
      , G.ORG9_ID
      , G.ORG9_NAME
      , G.REGULATORY_AGENCY
      , G.Service_Start_Date
      , G.Service_End_Date
      , G.TEST_TYPE_CT
      , G.B_TEST_TYPE_CT
      , CASE WHEN G.DISTINCT_EMP_CT = G.B_TEST_TYPE_CT THEN 'Yes' ELSE 'No' END AS ALL_BASELINES
      , G.B_TEST_TYPE_DIFF_CT
      , CASE WHEN G.STS_CT > 0 THEN 'Yes' ELSE 'No' END AS STS
      , CASE WHEN G.REC_CT > 0 THEN 'Yes' ELSE 'No' END AS REC
      , CASE WHEN G.X_CT   > 0 THEN 'Yes' ELSE 'No' END AS X_TEST_TYPE_CT
      , CASE WHEN COALESCE(G.REGULATORY_AGENCY, 'N/A') = 'MSHA' THEN 'Yes' ELSE 'No' END AS REG_AGENCY
      , NT.NewTech
FROM
(
    SELECT  W.WO_No
          , COALESCE(D.ORG2_ID,   H.ORG2_ID)            AS ORG2_ID
          , COALESCE(D.ORG2_NAME, H.ORG2_NAME)          AS ORG2_NAME
          , W.ORG9_ID
          , W.ORG9_NAME
          , COALESCE(D.REG_AGENCY, H.REG_AGENCY, 'OSHA') AS REGULATORY_AGENCY
          , W.Service_Start_Date
          , W.Service_End_Date
          , COUNT(COALESCE(D.TEST_TYPE, H.TEST_TYPE))                                   AS TEST_TYPE_CT
          , SUM(CASE WHEN COALESCE(D.TEST_TYPE, H.TEST_TYPE) = 'B' THEN 1 ELSE 0 END)   AS B_TEST_TYPE_CT
          , COUNT(DISTINCT COALESCE(H.EMPLOYEE_ID, D.EMPLOYEE_ID))                      AS DISTINCT_EMP_CT
          , SUM(CASE WHEN H.TEST_TYPE = 'B'
                      AND D.TEST_TYPE <> 'B'
                      AND D.TEST_TYPE IS NOT NULL THEN 1 ELSE 0 END)                    AS B_TEST_TYPE_DIFF_CT
          , SUM(CASE WHEN COALESCE(D.Left_STS,  99) <> COALESCE(H.Left_STS,  99)
                       OR COALESCE(D.Right_STS, 99) <> COALESCE(H.Right_STS, 99)
                     THEN 1 ELSE 0 END)                                                 AS STS_CT
          , SUM(CASE WHEN COALESCE(D.Left_PR,  99) <> COALESCE(H.Left_PR,  99)
                       OR COALESCE(D.Right_PR, 99) <> COALESCE(H.Right_PR, 99)
                     THEN 1 ELSE 0 END)                                                 AS REC_CT
          , SUM(CASE WHEN D.TEST_TYPE = 'X' AND D.ROW_No = 1 THEN 1 ELSE 0 END)         AS X_CT
    FROM #PAIRS P
    LEFT JOIN #TBL_DTA   D ON D.RID = P.DtaRID
    LEFT JOIN #TBL_HYDRA H ON H.RID = P.HydRID
    JOIN      #TBL_WOs   W ON W.WO_No = COALESCE(D.WO_No, H.WO_No)
    GROUP BY  W.WO_No
            , COALESCE(D.ORG2_ID,   H.ORG2_ID)
            , COALESCE(D.ORG2_NAME, H.ORG2_NAME)
            , W.ORG9_ID
            , W.ORG9_NAME
            , COALESCE(D.REG_AGENCY, H.REG_AGENCY, 'OSHA')
            , W.Service_Start_Date
            , W.Service_End_Date
) G
/*  !! This was an INNER JOIN in the original, so any work order with no rows
       in #TBL_NewTech is dropped from the report entirely. Kept as INNER to
       preserve current output -- change to LEFT JOIN if that is not intended. */
JOIN #TBL_NewTechAgg NT ON NT.WO_No = G.WO_No
ORDER BY G.Service_End_Date
OPTION (RECOMPILE);


/*==============================================================================
  SQL Server 2012 / 2014 fallback for the DROP at the top:

    IF OBJECT_ID('tempdb..#TBL_WOs')        IS NOT NULL DROP TABLE #TBL_WOs;
    IF OBJECT_ID('tempdb..#TBL_NewTech')    IS NOT NULL DROP TABLE #TBL_NewTech;
    IF OBJECT_ID('tempdb..#TBL_NewTechAgg') IS NOT NULL DROP TABLE #TBL_NewTechAgg;
    IF OBJECT_ID('tempdb..#TBL_FDI')        IS NOT NULL DROP TABLE #TBL_FDI;
    IF OBJECT_ID('tempdb..#TBL_DTA')        IS NOT NULL DROP TABLE #TBL_DTA;
    IF OBJECT_ID('tempdb..#TBL_HYDRA')      IS NOT NULL DROP TABLE #TBL_HYDRA;
    IF OBJECT_ID('tempdb..#MAP')            IS NOT NULL DROP TABLE #MAP;
    IF OBJECT_ID('tempdb..#PAIRS')          IS NOT NULL DROP TABLE #PAIRS;

  On 2017+ the NewTech aggregate can also be simplified to:

    SELECT WO_No, STRING_AGG(NewTech, CHAR(10))
                    WITHIN GROUP (ORDER BY NewTech) AS NewTech
    INTO #TBL_NewTechAgg
    FROM (SELECT DISTINCT WO_No, NewTech FROM #TBL_NewTech) d
    GROUP BY WO_No;
==============================================================================*/
