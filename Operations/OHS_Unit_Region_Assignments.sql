DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= '2017-03-26 00:00:00.000'
SET @PARM_STOP	= '2017-04-29 00:00:00.000'

IF OBJECT_ID('tempdb..#TBL_REGION_ASSIGNMENTS') IS NOT NULL
    DROP TABLE #TBL_REGION_ASSIGNMENTS

CREATE TABLE #TBL_REGION_ASSIGNMENTS
(
	AA_Owner		VARCHAR(65)
	, Region_No		VARCHAR(20)
	, Region_Name	VARCHAR(30)
	, Region_Type	VARCHAR(20)
	, RES_No		VARCHAR(20)
	, RES_Name		VARCHAR(30)
	, Date_Start	DATETIME
	, Date_Stop		DATETIME
)

INSERT INTO #TBL_REGION_ASSIGNMENTS
	SELECT	COALESCE(RR.AA, 'Not Assigned')		AS AA_Owner
			, COALESCE(RR.Region_No, '999999')	AS Region_No
			, COALESCE(RR.Region_Name, 'N/A')	AS Region_Name
			, T.Region_Type						AS Region_Type
			, T.RES_No							AS RES_No
			, T.RES_Name						AS RES_Name
			, RR.Date_Start						AS Date_Start
			, RR.Date_Stop						AS Date_Stop
	FROM
	(
		SELECT	No_			AS RES_No
				, Name		AS RES_Name
				, 'PERSON'	AS Region_Type
		FROM EXAM_PROD.dbo.[Examinetics$Resource]
		WHERE Blocked = 0
			AND Name NOT LIKE ('Nurse%') 
			AND Name NOT LIKE ('Physician%')

		UNION ALL
		SELECT	No_			AS RES_No
				, No_		AS RES_Name
				, 'UNIT'	AS Region_Type
		FROM EXAM_PROD.dbo.[Examinetics$Fixed Asset]
		WHERE Blocked = 0
			AND Inactive = 0
			AND [Resource Type] = 2
			AND [Resource Group No_] IN ('4-MAN UNIT', '8-MAN UNIT')
	) T
		LEFT OUTER JOIN
			(
				SELECT	A.[owner]							AS AA
						, B.RES_No							AS RES_No
						, A.region_no						AS Region_No
						, A.name							AS Region_Name
						, B.Region_Type						AS Region_Type
						, A.date_start						AS Date_Start
						, NULLIF(A.date_stop, '1/1/1753')	AS Date_Stop
				FROM EXAM_PROD.dbo.[Examinetics$region_mgmt] A
					INNER JOIN
						(
							SELECT	RR.target				AS RES_No
									, RR.type				AS Region_Type
									, RM.region_no			AS Region_No
							FROM EXAM_PROD.dbo.Examinetics$region_mgmt RM
								INNER JOIN EXAM_PROD.dbo.Examinetics$region_rule RR ON RR.region_no = RM.region_no
							WHERE RM.date_start <= @PARM_START
								AND (NULLIF(RM.date_stop, '1/1/1753') IS NULL OR RM.date_stop > @PARM_STOP)
								AND	 RR.type IN ('PERSON', 'UNIT')
						) B ON B.Region_No = A.region_no
				WHERE A.[owner] NOT IN ('MTROIANO', 'JENSLEY')
			) RR ON RR.RES_No = T.RES_No
				AND RR.Region_Type = T.Region_Type

select * from #TBL_REGION_ASSIGNMENTS

INSERT INTO #TBL_REGION_ASSIGNMENTS
	SELECT RM.[owner]							AS AA_Owner
			, RM.region_no						AS Region_No
			, RM.name							AS Region_Name
			, NULL								AS Region_Type
			, NULL								AS RES_No
			, 'No Assignments'					AS RES_Name
			, RM.date_start						AS Date_Start
			, NULLIF(RM.date_stop, '1/1/1753')	AS Date_Stop
	FROM EXAM_PROD.dbo.Examinetics$region_mgmt RM
	WHERE RM.date_start <= @PARM_START
		AND (NULLIF(RM.date_stop, '1/1/1753') IS NULL OR RM.date_stop > @PARM_STOP)
		AND RM.[owner] NOT IN ('MTROIANO', 'JENSLEY')
		AND RM.region_no NOT IN (SELECT Region_No COLLATE SQL_Latin1_General_CP1_CI_AS FROM #TBL_REGION_ASSIGNMENTS) 

SELECT	DISTINCT T2.AA_Owner
		, CASE WHEN T2.Region_Type = 'PERSON' THEN A.OHS ELSE B.OHS END AS OHS
		, CASE WHEN T2.Region_Type = 'PERSON' THEN A.UNIT ELSE B.UNIT END AS UNIT
FROM
(
	SELECT	T1.AA_Owner
			, CASE WHEN OHS_CT >= UNIT_CT THEN 'PERSON' ELSE 'UNIT' END AS Region_Type
	FROM
	(
		SELECT	AA_Owner
				, SUM(CASE WHEN Region_Type = 'PERSON' THEN 1 ELSE 0 END) AS OHS_CT
				, SUM(CASE WHEN Region_Type = 'UNIT' THEN 1 ELSE 0 END) AS UNIT_CT
		FROM
		(
			SELECT	DISTINCT AA_Owner
					, Region_Type
					, RES_Name
			FROM #TBL_REGION_ASSIGNMENTS
		) T
		GROUP BY AA_Owner
	) T1
) T2
	LEFT OUTER JOIN
		(
			SELECT	P.AA_Owner
					, P.OHS
					, U.UNIT
			FROM
			(
				SELECT	AA_Owner
						, ROW_NUMBER() OVER (PARTITION BY AA_Owner ORDER BY OHS) AS OHS_RowNo
						, OHS
				FROM
				(
					SELECT	DISTINCT AA_Owner
							, RES_Name AS OHS
					FROM #TBL_REGION_ASSIGNMENTS
					WHERE Region_Type = 'PERSON'
				) T
			) P
				LEFT OUTER JOIN
					(
						SELECT	AA_Owner
								, ROW_NUMBER() OVER (PARTITION BY AA_Owner ORDER BY UNIT) AS UNIT_RowNo
								, UNIT 
						FROM
						(
							SELECT	DISTINCT AA_Owner
									, RES_Name AS UNIT
							FROM #TBL_REGION_ASSIGNMENTS
							WHERE Region_Type = 'UNIT'
						) T
					) U ON U.AA_Owner = P.AA_Owner
						AND U.UNIT_RowNo = P.OHS_RowNo
		) A ON A.AA_Owner = T2.AA_Owner
	LEFT OUTER JOIN
		(
			SELECT	U.AA_Owner
					, P.OHS
					, U.UNIT
			FROM
			(
				SELECT	AA_Owner
						, ROW_NUMBER() OVER (PARTITION BY AA_Owner ORDER BY UNIT) AS UNIT_RowNo
						, UNIT 
				FROM
				(
					SELECT	DISTINCT AA_Owner
							, RES_Name AS UNIT
					FROM #TBL_REGION_ASSIGNMENTS
					WHERE Region_Type = 'UNIT'
				) T
			) U
				LEFT OUTER JOIN
					(
						SELECT	AA_Owner
								, ROW_NUMBER() OVER (PARTITION BY AA_Owner ORDER BY OHS) AS OHS_RowNo
								, OHS
						FROM
						(
							SELECT	DISTINCT AA_Owner
									, RES_Name AS OHS
							FROM #TBL_REGION_ASSIGNMENTS
							WHERE Region_Type = 'PERSON'
						) T
					) P ON P.AA_Owner = U.AA_Owner
						AND P.OHS_RowNo = U.UNIT_RowNo
		) B ON B.AA_Owner = T2.AA_Owner
ORDER BY T2.AA_Owner
		, CASE WHEN T2.Region_Type = 'PERSON' THEN A.OHS ELSE B.OHS END
		, CASE WHEN T2.Region_Type = 'PERSON' THEN A.UNIT ELSE B.UNIT END


