IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Customer_No		VARCHAR(20)
	, Customer_name	VARCHAR(50)
	, WO_No			VARCHAR(20)
	, BATCH_ID		VARCHAR(20)
	, No_Completed	INT
)

INSERT INTO #TBL_TEMP
	SELECT	WOH.[Customer No_]		AS Customer_No
			, WOH.[Customer Name]	AS Customer_name
			, WOH.No_				AS WO_No
			, RIGHT(WOL.Description, 7) AS BATCH_ID
			, CONVERT(INT, WOL.[No_ Completed])	AS No_Completed
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
															AND WOL.Type = 'CHARGE'
															AND WOL.No_ = 'NOTE'
	WHERE WOH.[Account Administrator] = 'SVCDATA.CREATEWO'
		AND WOH.[Service Start Date] = '5/1/2022'
		AND WOH.[Service End Date] = '5/31/2022'

			SELECT	T.Customer_No		
					, T.Customer_name	
					, T.WO_No			
					, T.BATCH_ID		
					, T.No_Completed	
					, B.WO_No
					, B.BATCH_ID
					--, O.ORG_ID
					--, O.ORG_NAME
					, COUNT(*) AS Hearing_Ct
			FROM #TBL_TEMP T 
				LEFT OUTER JOIN dbo.BATCH B 
					INNER JOIN dbo.HEARING H 
							INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = H.ORG9_ID
						ON H.BATCH_ID = B.BATCH_ID
					ON B.WO_No = T.WO_No
						AND B.BATCH_ID = T.BATCH_ID
			WHERE T.WO_No = '618272'
			GROUP BY T.Customer_No		
					, T.Customer_name	
					, T.WO_No			
					, T.BATCH_ID		
					, T.No_Completed	
					, B.WO_No
					, B.BATCH_ID
					--, O.ORG_ID
					--, O.ORG_NAME
--where b.WO_No is null
--ORDER BY X.Customer_name


--SELECT * FROM dbo.BATCH WHERE BATCH_ID = '4795106'