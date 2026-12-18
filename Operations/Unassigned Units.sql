DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= '11/22/2015'
SET @PARM_STOP	= '12/26/2015'

	SELECT	T.RES_No
			, COALESCE(A1.AA, A2.AA, 'Not Assigned') AS AA_Owner
			, A1.region_no
			, A1.name AS Region_Name
			, A1.date_start
			, nullif(A1.date_stop, '1/1/1753') as date_stop
	FROM
	(
		SELECT	FA.RES_No
		FROM
		(
			SELECT	No_ AS RES_No
			FROM EXAM_PROD.dbo.[Examinetics$Fixed Asset]
			WHERE Blocked = 0
				AND Inactive = 0
				AND [Resource Type] = 2
				AND [Resource Group No_] IN ('4-MAN UNIT', '8-MAN UNIT')
		) FA
	) T
		LEFT OUTER JOIN
			(
				SELECT [owner] AS AA
						, B.RES_No
						, A.region_no
						, A.name
						, A.date_start
						, A.date_stop
				FROM EXAM_PROD.dbo.[Examinetics$region_mgmt] A
					INNER JOIN
						(
							SELECT	RR.target	AS RES_No
									, MIN(RM.region_no) AS Region_No
									, MAX(RM.productivity) AS MAX_Productivity
							FROM EXAM_PROD.dbo.Examinetics$region_mgmt RM
								INNER JOIN EXAM_PROD.dbo.Examinetics$region_rule RR ON RR.region_no = RM.region_no
							WHERE RM.date_start <= @PARM_START
								AND (NULLIF(RM.date_stop, '1/1/1753') IS NULL OR RM.date_stop > @PARM_STOP)
								AND RR.type = 'UNIT'
							GROUP BY RR.target
						) B ON B.Region_No = A.region_no
			) A1 ON A1.RES_No = T.RES_No
		LEFT OUTER JOIN
			(
				SELECT	DISTINCT resource_no AS RES_No
						, [owner] AS AA
						, from_date
						, to_date
				FROM EXAM_PROD.dbo.[Examinetics$Resource Exception]
				WHERE res_type = 'UNIT'
					AND from_date <= @PARM_START
					AND (NULLIF(to_date, '1/1/1753') IS NULL OR to_date > @PARM_STOP)
			) A2 ON A2.RES_No = T.RES_No