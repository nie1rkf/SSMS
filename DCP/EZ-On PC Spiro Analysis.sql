


SELECT	A.Source_Detail, A.WO_No, a.BATCH_ID, A.ORG2_NAME, A.ORG9_NAME, A.EMPLOYEE_ID, a.LAST_NAME, a.FIRST_NAME, A.TEST_DATE, A.TEST_TIME, A.MOD_USR_NAME
FROM 
(
	select B.Source_Detail, b.WO_No, s.*, p.LAST_NAME, p.FIRST_NAME, O2.ORG_NAME AS ORG2_NAME, O9.ORG_NAME AS ORG9_NAME
	from dbo.SPIROMETRY s
		inner join dbo.PERSONNEL p on p.EMPLOYEE_ID = s.EMPLOYEE_ID
		inner join dbo.EXM_ORGINFO O2 ON O2.ORG_ID = p.ORG2_ID
		inner join dbo.EXM_ORGINFO O9 ON O9.ORG_ID = p.ORG9_ID
		inner join dbo.BATCH b on b.batch_id = s.BATCH_ID
	where DATEPART(SECOND, TEST_TIME) = 0
	and s.TEST_DATE >= '3/18/2019'
	and B.Source_Detail in ('Mobile Capture: 3', 'Mobile Capture: 4', 'Mobile Capture: 5', 'Mobile Capture: 8')
	and s.BATCH_ID in (	select s.* --distinct s.BATCH_ID
						from dbo.SPIROMETRY s
							inner join dbo.BATCH b on b.batch_id = s.BATCH_ID
						where s.TEST_DATE >= '3/18/2019'
						and DATEPART(SECOND, TEST_TIME) > 0
						and B.Source_Detail in ('Mobile Capture: 3', 'Mobile Capture: 4', 'Mobile Capture: 5', 'Mobile Capture: 8'))
) A
	LEFT OUTER JOIN
		(
			SELECT  I.ImportId
					, 'Spiro' AS TEST_CATEGORY
					, COALESCE(FP.XID, FP.Second_ID) AS Employee_ID
					, FP.LAST_NAME + ', ' + FP.FIRST_NAME AS LNF_NAME
					, S.TEST_DATE
					, S.TEST_TIME
					, FS.TestTime
					, I.WorkOrder
					, I.BatchId
					, I.Tech
			FROM dbo.EXM_FDI_Spiro FS
					INNER JOIN dbo.EXM_FDI_Personnel FP ON FP.ImportId = FS.ImportId
													AND FP.Employee_ID = FS.Employee_ID
					INNER JOIN dbo.EXM_FDI_Import I ON I.ImportId = FS.ImportId
					INNER JOIN dbo.SPIROMETRY S ON S.EMPLOYEE_ID = FP.XID
													AND S.TEST_DATE = FS.TestDate
													AND S.TEST_TIME = FS.TestTime
					INNER JOIN
						(
							SELECT	ImportId
							FROM 
							(
								SELECT	ImportId
										, Filepath
										, ROW_NUMBER() OVER (PARTITION BY REVERSE(LEFT(REVERSE(Filepath), CHARINDEX('\', REVERSE(Filepath)) - 1)) ORDER BY Originalimportdate DESC) AS ROWNO
								FROM dbo.EXM_FDI_Import
								WHERE COALESCE(Filepath, '') <> ''
									AND Filepath NOT LIKE '[a-z]:\'
									AND ImportType = 'Mobilecapture '
									AND CHARINDEX('\', REVERSE(Filepath)) > 0
							) T1
							WHERE ROWNO = 1
						) lastLOAD on lastLOAD.ImportId = FS.ImportId
			WHERE FS.TestDate >= '3/18/2019'
				and I.Unit in (3, 4, 5, 8)
		) B ON B.Employee_ID = A.EMPLOYEE_ID
			AND B.TEST_DATE = A.TEST_DATE
			AND B.TEST_TIME = A.TEST_TIME

	WHERE B.ImportId IS NULL
	AND A.MOD_USR_NAME NOT IN ('MOBILE_QCS', 'SYSTEM', 'deyed')
ORDER BY A.ORG2_NAME, A.ORG9_NAME, A.LAST_NAME, A.FIRST_NAME