DECLARE @PARM_START DATETIME DECLARE @PARM_STOP DATETIME
SET @PARM_START = ( SELECT CONVERT(DATETIME, CONVERT(DATE, MIN(CreatedDateTime))) AS MIN_CreatedDateTime FROM dbo.EXMFLW_Entities WHERE Year(CreatedDateTime) >= 2019 AND CurrentBaseStateID NOT IN (33, 34, 63))
SET @PARM_STOP  = DATEADD(DAY, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))

	SELECT	WO_No
			, CASE	WHEN DCP_Processor = 'Not Assigned' AND Service_type = 'DATASVCS' 
					THEN (SELECT DisplayName FROM DataPipe_PROD.dbo.EXMFLW_UserAccounts WHERE SAMAccountName = CSC)
					WHEN StateName IN ('No UPLOAD from Field', 'Missing DataPack from Field') THEN 'Operations'
					ELSE DCP_Processor END AS DCP_Processor
			, StateName
			--, StateName_OLD
			, Company_Name
			, Customer_Name
			, Service_type
			, WO_Status
			, Service_End_Date
			, Date_Received_DCP
			, CSC
			, Panels
			, Techs
			, DCP_Processor_ID
			, CASE WHEN LAG(WO_No) OVER (ORDER BY WO_No) <> WO_No OR LAG(WO_No) OVER (ORDER BY WO_No) IS NULL THEN 1 ELSE 0 END AS WO_CT
			, BaseStateName
			, DATAPACK_STATUS
			, BATCH_CT
			, RECEIVED_CT
			, WRE_AND_SUCH
	
	FROM
	(
		SELECT	DISTINCT 
				 CASE	WHEN T.Credit_Hold = 1 OR COALESCE(BS.BaseStateID, 0) = 81 THEN 'Credit Hold'
						--WHEN T.WRE_AND_SUCH > 0 AND T.BATCH_CT > 0 AND COALESCE(BS.BaseStateID, 0) <> 33 THEN 'Initially Assigned (Audio Review)'
						--WHEN T.WRE_AND_SUCH > 0 AND T.BATCH_CT = 0 AND COALESCE(BS.BaseStateID, 0) <> 33 THEN 'Initially Assigned (Audio Review)/No Batches' 
						WHEN (CHARINDEX('Partial', T.DATAPACK_STATUS) > 0 OR T.DATAPACK_STATUS = 'Not Received') AND T.BATCH_CT > 0 AND COALESCE(BS.BaseStateID, 0) <> 33 
							AND CASE WHEN PRO.OnClear_WO IS NOT NULL THEN 'PROSVCS OnClear' ELSE  COALESCE(BS.DCP_Processor, 'Not Assigned') END = 'DCP Management Team' THEN 'Missing DataPack from Field'
						--WHEN (CHARINDEX('Partial', T.DATAPACK_STATUS) > 0) AND T.RECEIVED_CT <> T.BATCH_CT AND COALESCE(BS.BaseStateID, 0) <> 33 THEN 'Missing Partial DataPack AND NO UPLOAD from Field'
						WHEN T.WRE_AND_SUCH = 0 AND COALESCE(BS.BaseStateID, 0) = 0 AND T.BATCH_CT > 0 THEN 'Other' 
						WHEN T.WRE_AND_SUCH = 0 AND COALESCE(BS.BaseStateID, 0) = 0 AND T.BATCH_CT = 0 AND T.Service_type NOT IN ('DATASVCS', 'PROSVCS')  THEN 'No UPLOAD from Field'
						WHEN COALESCE(BS.BaseStateID, 0) = 0 AND T.BATCH_CT = 0 AND T.Service_type IN ('DATASVCS')  THEN 'No BATCH created for DATASVCS WO'
						ELSE BS.BaseStateName END AS StateName


				--, CASE	WHEN T.Credit_Hold = 1 OR COALESCE(BS.BaseStateID, 0) = 81 THEN 'Credit Hold'
				--		--WHEN T.WRE_AND_SUCH > 0 AND T.BATCH_CT > 0 AND COALESCE(BS.BaseStateID, 0) <> 33 THEN 'Initially Assigned (Audio Review)'
				--		--WHEN T.WRE_AND_SUCH > 0 AND T.BATCH_CT = 0 AND COALESCE(BS.BaseStateID, 0) <> 33 THEN 'Initially Assigned (Audio Review)/No Batches' 
				--		WHEN (CHARINDEX('Partial', T.DATAPACK_STATUS) > 0 OR T.DATAPACK_STATUS = 'Not Received') AND T.BATCH_CT > 0 AND COALESCE(BS.BaseStateID, 0) <> 33 
				--			AND CASE WHEN PRO.OnClear_WO IS NOT NULL THEN 'PROSVCS OnClear' ELSE  COALESCE(BS.DCP_Processor, 'Not Assigned') END = 'DCP Management Team' THEN 'Missing DataPack from Field'
				--		--WHEN (CHARINDEX('Partial', T.DATAPACK_STATUS) > 0) AND T.RECEIVED_CT <> T.BATCH_CT AND COALESCE(BS.BaseStateID, 0) <> 33 THEN 'Missing Partial DataPack AND NO UPLOAD from Field'
				--		WHEN T.WRE_AND_SUCH = 0 AND COALESCE(BS.BaseStateID, 0) = 0 AND T.BATCH_CT > 0 THEN 'Other' 
				--		WHEN T.WRE_AND_SUCH = 0 AND COALESCE(BS.BaseStateID, 0) = 0 AND T.BATCH_CT = 0 THEN 'No UPLOAD from Field'
				--		ELSE BS.BaseStateName END AS StateName_OLD

				--, CASE	WHEN PRO.OnClear_WO IS NOT NULL THEN 'PROSVCS OnClear' 
				--		WHEN COALESCE(BS.BaseStateID, 0) = 0 AND T.BATCH_CT = 0 AND T.Service_type IN ('DATASVCS') THEN T.CSC
				--		ELSE  COALESCE(BS.DCP_Processor, 'Not Assigned') END AS DCP_Processor
				, CASE WHEN PRO.OnClear_WO IS NOT NULL THEN 'PROSVCS OnClear' ELSE  COALESCE(BS.DCP_Processor, 'Not Assigned') END AS DCP_Processor
				, BS.DCP_Processor_ID
				, T.WO_No
				, T.Company_Name									
				, T.Customer_Name
				, T.CSC
				, T.Service_type							
				, T.WO_Status								
				, T.Service_Date AS Service_End_Date							
				, T.Panels						
				, T.Date_Received_DCP						
				, T.Credit_Hold
				, T.WRE_AND_SUCH
				, T.WO_Status + CONVERT(VARCHAR(2), CASE WHEN T.WRE_AND_SUCH > 0 AND COALESCE(BS.BaseStateID, 0) <> 33 THEN 20	WHEN COALESCE(BS.BaseStateID, 0) = 0 THEN 0 ELSE BS.BaseStateID END) AS WOsToOmit
				, T.Techs
				, bs.BaseStateName
				, T.DATAPACK_STATUS
				, T.BATCH_CT
				, T.RECEIVED_CT
		FROM 
		(
			SELECT	WOH.No_ COLLATE Latin1_General_100_CI_AS AS WO_No
					, B.BATCH_ID
					, C.[Company No_] AS Company_No
					, C.[Company Name] AS Company_Name
					, WOH.[Customer No_] AS Customer_No
					, WOH.[Customer Name] AS Customer_Name
					, WOH.service_type AS Service_type
					, WOH.[Account Administrator] COLLATE Latin1_General_100_CI_AS AS CSC
					, S.WO_Status
					, S.Service_Date
					, CASE WHEN CUS.[Credit Limit (LCY)] <> 0 THEN 1 ELSE 0 END AS Credit_Hold
					, DCP.Date_Received_DCP
					, COALESCE(DCP.BATCH_CT, 0) AS BATCH_CT
					, COALESCE(DCP.RECEIVED_CT, 0) AS RECEIVED_CT
					, (	SELECT TOP 1 Type + '|' + No_ + '|' + Description
									FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line]
									WHERE [Work Order No_] = WOH.No_ COLLATE Latin1_General_100_CI_AS
										AND [No_ Scheduled] > 0
									ORDER BY [Line No_]) AS Panels
					, COALESCE(WRE.Test_No, 0) AS WRE_AND_SUCH
					, CASE	WHEN DCP.BATCH_CT = 0 OR DCP.RECEIVED_CT = 0 THEN 'Not Received'
							WHEN DCP.BATCH_CT <> DCP.RECEIVED_CT THEN 'Partial (' + CONVERT(VARCHAR(5), DCP.RECEIVED_CT) + ' of ' + CONVERT(VARCHAR(5), DCP.BATCH_CT) + ')'
							ELSE '' END AS DATAPACK_STATUS
					, STUFF((SELECT DISTINCT ';' + Description
							FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry]
							WHERE [Work Order No_] = WOH.No_
								AND Type = 1
								AND Purpose = 'SHIFT'
							FOR XML PATH('')),1,1,'') AS Techs

			FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_] 
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Customer] CUS ON CUS.No_ = WOH.[Customer No_] 
				INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				LEFT OUTER JOIN 
					(	
						SELECT	[Work Order No_] AS WO_No
								, COUNT(No_) AS Test_No
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line]
						WHERE No_ IN ('5031', '5033', '5070', '5071', '5072', '5073', '5074', '5075', '5076') 
						GROUP BY [Work Order No_] 
					) WRE ON WRE.WO_No = WOH.No_
				LEFT OUTER JOIN dbo.BATCH B 
						INNER JOIN 
							(	
								SELECT	WO_No
										, CurrentBaseStateID AS BaseStateID
								FROM
								(	
									SELECT DISTINCT B.WO_No
											, E.CurrentBaseStateID
											, ROW_NUMBER() OVER (PARTITION BY B.WO_No ORDER BY BS.State_Comparison_Weight) AS ROWNO
									FROM dbo.BATCH B
										INNER JOIN dbo.EXMFLW_Entities E 
												INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = E.CurrentBaseStateID
											ON E.Batch_ID = B.BATCH_ID
												AND E.Table_Ref = 'BATCH'
								) X
								WHERE ROWNO = 1
							) BS1 ON BS1.WO_No = B.WO_No
						LEFT OUTER JOIN
							(
								SELECT	WO_No
										, MAX(Date_Received_DCP) AS Date_Received_DCP
										, COUNT(BATCH_ID) AS BATCH_CT
										, SUM(CASE WHEN Date_Received_DCP IS NOT NULL THEN 1 ELSE 0 END) AS RECEIVED_CT
								FROM dbo.BATCH 
								GROUP BY WO_No
							) DCP ON DCP.WO_No = B.WO_No
					ON B.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
			WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
				AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED', 'REQUESTED')
				AND WOH.[Service_type] IN ('AUDIO', 'MMP', 'XRAY', 'DATASVCS', 'PROSVCS', 'COTTON DUST')
		) T
			LEFT OUTER JOIN 
				(	
					SELECT	WO_No
							, CurrentBaseStateID AS BaseStateID
							, BaseStateName
							, DCP_Processor_ID
							, DCP_Processor
					FROM
					(	
						SELECT DISTINCT B.WO_No
								, E.CurrentBaseStateID
								, BS.Name AS BaseStateName
								, UA.ID AS DCP_Processor_ID
								, UA.DisplayName AS DCP_Processor
								, ROW_NUMBER() OVER (PARTITION BY B.WO_No, UA.ID ORDER BY BS.State_Comparison_Weight) AS ROWNO
						FROM DataPipe_PROD.dbo.BATCH B
							INNER JOIN DataPipe_PROD.dbo.EXMFLW_Entities E ON E.Batch_ID = B.BATCH_ID
																		AND E.Table_Ref = 'BATCH'
							INNER JOIN DataPipe_PROD.dbo.EXMFLW_BaseStates BS ON BS.ID = E.CurrentBaseStateID
							INNER JOIN DataPipe_PROD.dbo.EXMFLW_UserAccounts UA ON UA.ID = E.CurrentOwnerID
					) X
					WHERE ROWNO = 1
				) BS ON BS.WO_No = T.WO_No COLLATE Latin1_General_100_CI_AS

			-- PROSVCS OnClear WO's
			LEFT OUTER JOIN 
				(	
					SELECT	WO_No AS OnClear_WO
					FROM
					(
						SELECT DISTINCT B.WO_No
								, SUM(CASE WHEN E.EntityTypeID = 1 THEN 1 ELSE 0 END) AS BATCH_CT
								, SUM(CASE WHEN E.EntityTypeID <> 1 THEN 1 ELSE 0 END) AS TEST_CATEGORY_CT
						FROM DataPipe_PROD.dbo.EXMFLW_Entities E
							INNER JOIN DataPipe_PROD.dbo.BATCH B 
									INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = B.WO_No COLLATE Latin1_General_100_CI_AS
																								AND WOH.service_type = 'PROSVCS'
								ON B.BATCH_ID = E.Batch_ID
									AND B.Source_Type = 'ONLINE'
									AND B.Source_Detail LIKE 'OnClear%'
						GROUP BY B.WO_No
					) P
					WHERE COALESCE(BATCH_CT, 0) > 0
						AND COALESCE(TEST_CATEGORY_CT, 0) = 0
				) PRO ON PRO.OnClear_WO = T.WO_No COLLATE Latin1_General_100_CI_AS
	) X
	WHERE X.WOsToOmit <> 'CLOSED33'
		AND NOT (CHARINDEX('5070', X.Panels) > 0 AND COALESCE(X.DCP_Processor, 'Not Assigned') = 'Not Assigned')
		AND NOT (X.WO_Status = 'CLOSED' AND COALESCE(X.DCP_Processor, 'Not Assigned') = 'Not Assigned')
		AND NOT (X.WO_Status <> 'CLOSED' AND StateName = 'Completed')
		AND NOT (X.Service_type IN ('AUDIO', 'MMP', 'XRAY') 
					AND StateName = 'Missing DataPack from Field' 
					AND Service_End_Date > DATEADD(WEEK, -2, DATEADD(DAY, 7 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))), CONVERT(DATETIME, CONVERT(DATE, GETDATE())))))
		AND NOT (X.Service_type IN ('AUDIO', 'MMP', 'XRAY') AND StateName = 'No UPLOAD from Field' AND Service_End_Date >= CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
and x.StateName = 'No BATCH created for DATASVCS WO'
order by X.WO_No

