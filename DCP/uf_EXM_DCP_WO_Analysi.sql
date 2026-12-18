USE [DataPipe_PROD]
GO

/****** Object:  UserDefinedFunction [dbo].[uf_EXM_DCP_WO_Analysis]    Script Date: 9/29/2023 2:45:19 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO




-- =============================================
-- Author:		Randy Frain
-- Create date: 06/02/2020
-- Description:	Data DCP WO Analysis
-- =============================================
CREATE FUNCTION [dbo].[uf_EXM_DCP_WO_Analysis]
(	
	@PARM_START		DATETIME
	, @PARM_STOP	DATETIME
	--, @PARM_STATUS	VARCHAR(20) = NULL
)
RETURNS TABLE 
AS
RETURN 
(
	--DECLARE @PARM_START DATETIME
	--DECLARE @PARM_STOP DATETIME
	--SET @PARM_START = ( SELECT CONVERT(DATETIME, CONVERT(DATE, MIN(CreatedDateTime))) AS MIN_CreatedDateTime FROM dbo.EXMFLW_Entities WHERE Year(CreatedDateTime) >= 2019 AND CurrentBaseStateID NOT IN (33, 34, 63))
	--SET @PARM_STOP  = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
	--select @PARM_START, @PARM_STOP

		SELECT WO_No
			, CASE	WHEN DCP_Processor = 'Not Assigned' AND Service_type IN ('DATASVCS', 'PROSVCS')
					THEN COALESCE((SELECT DisplayName FROM DataPipe_PROD.dbo.EXMFLW_UserAccounts WHERE SAMAccountName = CSC), REPLACE(CSC, '.', ' '))
					WHEN StateName = 'Waiting For LAB Results' OR BaseStateID  IN (17, 24, 25, 77, 26) THEN 'Medical Services'
					--WHEN StateName IN ('No UPLOAD from Field', 'Missing DataPack from Field') AND (Missing_DataPack_Tests IS NULL OR Service_type IN ('COVID', 'COTTON DUST')) THEN 'CSCs'
					WHEN StateName IN ('No UPLOAD from Field', 'Missing DataPack from Field') THEN 'Operations'
					ELSE DCP_Processor END AS DCP_Processor
			, StateName
			, Service_End_Date
			, CASE WHEN StateName IN ('No UPLOAD from Field', 'Missing DataPack from Field') THEN NULL ELSE Date_Received_DCP END AS Date_Received_DCP
			, CurrentStateDate
			, Company_No
			, Company_Name
			, Customer_No
			, Customer_Name
			, Service_type
			, WO_Status
			, PriorityName
			, MSHA
			, DONOT_LEAVE_REPORTS
			, CONTRACTUAL_TA			
			, Table_Entities
			, Panels
			, CSC
			, Unit
			, Techs
			, Tech_No
			, No_Scheduled AS Tests_Scheduled
			, CASE	WHEN DCP_Processor = 'Not Assigned' AND Service_type IN ('DATASVCS', 'PROSVCS')
					THEN (SELECT ID FROM DataPipe_PROD.dbo.EXMFLW_UserAccounts WHERE SAMAccountName = CSC)
					WHEN StateName IN ('No UPLOAD from Field', 'Missing DataPack from Field') THEN NULL
					ELSE DCP_Processor_ID END AS DCP_Processor_ID
			--, COALESCE(State_Comparison_Weight, 10) AS BaseStateOrder
			, CASE StateName
				WHEN 'No UPLOAD from Field' THEN 5
				WHEN 'No BATCH created for DATASVCS WO' THEN 10
				WHEN 'Missing DataPack from Field' THEN 20
				WHEN 'Waiting For LAB Results' THEN 30 
				WHEN 'Credit Hold' THEN 9993 
				ELSE State_Comparison_Weight END AS BaseStateOrder
			, BaseStateID
			, Storage_Box
			, Comments
	FROM
	(
		SELECT	CASE	WHEN T.Credit_Hold = 1 OR COALESCE(T.BaseStateID, 0) = 81 THEN 'Credit Hold'
						WHEN T.Source_Type = 'LAB' AND T.Date_Received_DCP IS NULL THEN 'Waiting For LAB Results'
						WHEN (CHARINDEX('Partial', T.DATAPACK_STATUS) > 0 OR T.DATAPACK_STATUS = 'Not Received') AND T.BATCH_CT > 0 AND COALESCE(T.BaseStateID, 0) <> 33 
							AND CASE WHEN T.OnClear_WO IS NOT NULL THEN 'PROSVCS OnClear' ELSE  COALESCE(T.DCP_Processor, 'Not Assigned') END = 'DCP Management Team' THEN 'Missing DataPack from Field'
						WHEN T.WRE_AND_SUCH = 0 AND COALESCE(T.BaseStateID, 0) = 0 AND T.BATCH_CT > 0 THEN 'Other' 
						WHEN (T.WRE_AND_SUCH = 0 AND COALESCE(T.BaseStateID, 0) = 0 AND T.BATCH_CT = 0 AND T.Service_type NOT IN ('DATASVCS', 'PROSVCS'))
							OR (COALESCE(T.BaseStateID, 0) = 0 AND T.BATCH_CT = 0 AND T.Service_type = 'COTTON DUST') THEN 'No UPLOAD from Field'
						WHEN COALESCE(T.BaseStateID, 0) = 0 AND T.BATCH_CT = 0 AND T.Service_type IN ('DATASVCS', 'PROSVCS')  THEN 'No BATCH created for DATASVCS WO'
						ELSE T.BaseStateName END AS StateName
				, T.CurrentStateDate
				, T.BaseStateID
				, T.State_Comparison_Weight
				, T.DCP_Processor
				, T.DCP_Processor_ID
				, T.WO_No
				, T.Company_No
				, T.Company_Name
				, T.Customer_No
				, T.Customer_Name
				, T.CSC
				, T.Service_type							
				, T.WO_Status
				, T.Reported							
				, T.Service_Date AS Service_End_Date							
				, T.Panels
				, T.Date_Received_DCP
				, T.Credit_Hold
				, T.WRE_AND_SUCH
				, T.BATCH_CT
				, T.Table_Entities
				, T.Unit
				, COALESCE(T.Techs, 'No Tech(s) Assigned') AS Techs
				, T.Tech_No
				, T.No_Scheduled
				, T.MSHA
				, T.DONOT_LEAVE_REPORTS
				, T.CONTRACTUAL_TA
				, T.PriorityID
				, T.PriorityName
				, CASE	WHEN T.Credit_Hold = 1 OR COALESCE(T.BaseStateID, 0) = 81 THEN 'Credit Hold' ELSE T.Comments END AS Comments
				, T.Storage_Box
		FROM 
		(
			SELECT	DISTINCT WOH.No_ COLLATE Latin1_General_100_CI_AS AS WO_No
					, C.[Company No_] AS Company_No
					, C.[Company Name] AS Company_Name
					, WOH.[Customer No_] AS Customer_No
					, WOH.[Customer Name] AS Customer_Name
					, WOH.[Account Administrator] COLLATE Latin1_General_100_CI_AS AS CSC
					, CASE WHEN R.WO_No IS NOT NULL THEN 'OHS' ELSE WOH.service_type END AS Service_Type
					, S.WO_Status
					, WOH.Reported
					, S.Service_Date
					, CASE WHEN CUS.[Credit Limit (LCY)] <> 0 THEN 1 ELSE 0 END AS Credit_Hold
					, DCP.Date_Received_DCP
					, COALESCE(DCP.BATCH_CT, 0) AS BATCH_CT
					, COALESCE(DCP.RECEIVED_CT, 0) AS RECEIVED_CT
					
					, STUFF((SELECT	DISTINCT '|' + 
								CASE Test_Category
									WHEN 'HEARING'		 THEN 'Audio'
									WHEN 'BLOODRESULT'	 THEN 'Blood'
									WHEN 'URINERESULT'	 THEN 'Urine'
									WHEN 'CVISIT'		 THEN 'Vitals'	
									WHEN 'EXM_CLEARANCE' THEN 'Clearance'	
									WHEN 'ILOX'			 THEN 'ILOX'
									WHEN 'RESPFIT'		 THEN 'RespFit'	
									WHEN 'SPIROMETRY'	 THEN 'PFT'	
									WHEN 'VISION'		 THEN 'Vision'
									WHEN 'XRAY'		 THEN 'Vision'
									ELSE Test_Category END
						FROM
						(
							SELECT	DISTINCT W.[Work Order No_] AS WO_No
									, T.dp_table AS Test_Category
							FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
								INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
								INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
								INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
							WHERE (W.[No_ Scheduled] > 0 OR W.[No_ Serviced] > 0)
								AND W.TYPE = 'PANEL'
								AND T.dp_table NOT IN ('', 'QUESTIONNAIRE', 'IMMUNIZATION')
								--AND T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'VISION', 'RESPFIT')

							UNION ALL
							SELECT	DISTINCT W.[Work Order No_] AS WO_No
									, T.dp_table AS Test_Category
							FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
								INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
							WHERE (W.[No_ Scheduled] > 0 OR W.[No_ Serviced] > 0)
								AND W.TYPE = 'TEST'
								AND T.dp_table NOT IN ('', 'QUESTIONNAIRE', 'IMMUNIZATION')
								--AND T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'VISION', 'RESPFIT')
						) A
						WHERE A.WO_No = WOH.No_
							FOR XML PATH('')),1,1,'') AS Panels

					, COALESCE(WRE.Test_No, 0) AS WRE_AND_SUCH
					, CASE	WHEN DCP.BATCH_CT = 0 OR DCP.RECEIVED_CT = 0 THEN 'Not Received'
							WHEN DCP.BATCH_CT <> DCP.RECEIVED_CT THEN 'Partial (' + CONVERT(VARCHAR(5), DCP.RECEIVED_CT) + ' of ' + CONVERT(VARCHAR(5), DCP.BATCH_CT) + ')'
							ELSE '' END AS DATAPACK_STATUS
					, STUFF((SELECT DISTINCT ';' + No_
							FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry]
							WHERE [Work Order No_] = WOH.No_
								AND Date BETWEEN @PARM_START AND @PARM_STOP
								AND Type = 2
								AND Purpose = 'SHIFT'
								AND No_ <> ''
							FOR XML PATH('')),1,1,'') AS Unit
					, STUFF((SELECT DISTINCT ';' + Description
							FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry]
							WHERE [Work Order No_] = WOH.No_
								AND Date BETWEEN @PARM_START AND @PARM_STOP
								AND Type = 1
								AND Purpose = 'SHIFT'
								AND No_ <> ''
								AND CHARINDEX('Nurse', Description) = 0
								AND CHARINDEX('Group', Description) = 0
							FOR XML PATH('')),1,1,'') AS Techs
					, (SELECT DISTINCT TOP 1 No_ FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] WHERE [Work Order No_] = WOH.No_ AND Type = 1 AND Purpose = 'SHIFT') AS Tech_No
					, B.Source_Type
					--, COALESCE(REPLACE(B.Hearing_Comments, CHAR(10), ''), '') + COALESCE(REPLACE(B.Multiphasic_Comments, CHAR(10), ''), '')/* + COALESCE(REPLACE(BS.Notes_Comments, CHAR(10), ''), '') */ AS Comments
					, STUFF((SELECT DISTINCT ';' + COALESCE(REPLACE(B1.Hearing_Comments, CHAR(10), ''), '') + COALESCE(REPLACE(B1.Multiphasic_Comments, CHAR(10), ''), '')
							FROM dbo.BATCH B1
							WHERE B1.Date_Created >= @PARM_START
								AND B1.WO_No = B.WO_No
								AND COALESCE(REPLACE(B1.Hearing_Comments, CHAR(10), ''), '') + COALESCE(REPLACE(B1.Multiphasic_Comments, CHAR(10), ''), '') <> ''
							FOR XML PATH('')),1,1,'') AS Comments
					, BS.Table_Entities
					, BS.PriorityID
					, BS.PriorityName
					, BS.BaseStateID
					, BS.BaseStateName
					, BS.CurrentStateDate
					, BS.State_Comparison_Weight
					, BS.DCP_Processor_ID
					, PRO.OnClear_WO
					, CASE WHEN PRO.OnClear_WO IS NOT NULL THEN 'PROSVCS OnClear' ELSE  COALESCE(BS.DCP_Processor, 'Not Assigned') END AS DCP_Processor
					, COALESCE(WOL_SCHED.No_Scheduled, 0) AS No_Scheduled
					, CASE WHEN C.regulatory_agency = 'MSHA' THEN 'X' END AS MSHA
					, CASE WHEN C.[Company No_] IN ('100692', '102293', '102457', '110390', '110544', '110619', '100656', '104579', '100845', '113274', '112267', '102427', '100813', '110338', '110865')
							THEN 'X' END AS DONOT_LEAVE_REPORTS
					, CASE WHEN C.[Company No_] IN ('112690', '110525', '110543', '102354') THEN 'X' END AS CONTRACTUAL_TA
					, WOH.storage_box AS Storage_Box
			FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_] 
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Customer] CUS ON CUS.No_ = WOH.[Customer No_] 
				INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_

				LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] OCC ON OCC.[Work Order No_] = WOH.No_
				LEFT OUTER JOIN
					(	
						SELECT	[Work Order No_] AS WO_No
								, CONVERT(INT, SUM([No_ Scheduled])) AS No_Scheduled
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line]
						WHERE Type IN ('PANEL', 'TEST')
							AND No_ NOT IN ('1810') -- Sanitation Supply Fee
						GROUP BY [Work Order No_] 
					) WOL_SCHED ON WOL_SCHED.WO_No = WOH.No_
				LEFT OUTER JOIN 
					(	
						SELECT	[Work Order No_] AS WO_No
								, COUNT(No_) AS Test_No
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line]
						WHERE No_ IN ('5031', '5033', '5070', '5071', '5072', '5073', '5074', '5075', '5076') 
						GROUP BY [Work Order No_] 
					) WRE ON WRE.WO_No = WOH.No_

				LEFT OUTER JOIN
					(
						SELECT DISTINCT WOH1.No_ AS WO_No
						FROM dbo.EXMFLW_Entities E1
							INNER JOIN dbo.BATCH B1 
									INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH1 ON WOH1.No_ = B1.WO_No COLLATE Latin1_General_100_CI_AS
																							AND WOH1.service_type = 'AUDIO'
							ON B1.BATCH_ID = E1.Batch_ID
						WHERE E1.Table_Ref IN ('RESPFIT', 'CVISIT', 'EXM_CLEARANCE', 'SPIROMETRY')
					) R ON R.WO_No = WOH.No_
				LEFT OUTER JOIN dbo.BATCH B 
					LEFT OUTER JOIN
						(
							SELECT	B1.WO_No
									, MAX(B1.Date_Received_DCP) AS Date_Received_DCP
									, COUNT(B1.BATCH_ID) AS Batch_CT
									, COUNT(B1.Date_Received_DCP) AS Received_CT
								FROM dbo.BATCH B1
									LEFT OUTER JOIN dbo.EXMFLW_Entities E1 ON E1.Batch_ID = B1.BATCH_ID
														AND E1.EntityTypeID NOT IN (1, 8)
								WHERE B1.Date_Created BETWEEN @PARM_START AND @PARM_STOP
								GROUP BY B1.WO_No
						) DCP ON DCP.WO_No = B.WO_No

				LEFT OUTER JOIN 
					(	
						SELECT	WO_No
								, BATCH_ID
								, EntityID
								, STUFF((SELECT DISTINCT '|' + E.Table_Ref
										FROM dbo.EXMFLW_Entities E
											INNER JOIN dbo.BATCH B ON B.BATCH_ID = E.Batch_ID
										WHERE E.CurrentOwnerID = X.DCP_Processor_ID
											AND B.WO_No = X.WO_No
											AND E.Table_Ref <> 'BATCH'
											AND E.CurrentBaseStateID <> 33
										FOR XML PATH('')),1,1,'') AS Table_Entities
								, PriorityID
								, PriorityName
								, CurrentBaseStateID AS BaseStateID
								, CurrentFlowStateDateTime AS CurrentStateDate
								, BaseStateName
								, State_Comparison_Weight
								, DCP_Processor_ID
								, DCP_Processor
								--, Notes_Comments
						FROM
						(	
							SELECT DISTINCT B.WO_No
									, E.ID AS EntityID
									, B.BATCH_ID
									, E.Table_Ref
									, E.PriorityID
									, P.Name AS PriorityName
									, E.CurrentBaseStateID
									, CONVERT(DATETIME, CONVERT(DATE, E.CurrentFlowStateDateTime)) AS CurrentFlowStateDateTime
									, BS.Name AS BaseStateName
									, BS.State_Comparison_Weight
									, UA.ID AS DCP_Processor_ID
									, UA.DisplayName AS DCP_Processor
									--, ESH.Notes_Comments
									, ROW_NUMBER() OVER (PARTITION BY B.WO_No/*, UA.ID , B.BATCH_ID*/ ORDER BY BS.State_Comparison_Weight) AS ROWNO
							FROM DataPipe_PROD.dbo.BATCH B
								INNER JOIN DataPipe_PROD.dbo.EXMFLW_Entities E
										INNER JOIN DataPipe_PROD.dbo.EXMFLW_BaseStates BS ON BS.ID = E.CurrentBaseStateID
										INNER JOIN DataPipe_PROD.dbo.EXMFLW_UserAccounts UA ON UA.ID = E.CurrentOwnerID
										INNER JOIN DataPipe_PROD.dbo.EXMFLW_EntityPriorities P ON P.ID = E.PriorityID
										--LEFT OUTER JOIN
										--	(
										--		SELECT	ESH.EntityID
										--				, ESH.Notes_Comments
										--		FROM DataPipe_PROD.dbo.EXMFLW_EntityStateHistory ESH
										--			INNER JOIN  dbo.EXMFLW_FlowStates FS
										--					INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.id = FS.BaseStateID
										--													AND BS.ID = 72
										--				ON FS.id = ESH.CurrentFlowStateID
										--	) ESH ON ESH.EntityID = E.ID
									ON E.Batch_ID = B.BATCH_ID
										AND (E.Table_Ref = 'BATCH' AND BS.ID NOT IN (17, 24, 25, 77, 26, 37)
											OR  E.Table_Ref <> 'BATCH' AND BS.ID IN (17, 24, 25, 77, 26, 37))
							WHERE B.Date_Created BETWEEN @PARM_START AND @PARM_STOP
						) X
						WHERE ROWNO = 1
					) BS ON BS.WO_No = B.WO_No COLLATE Latin1_General_100_CI_AS
						--AND BS.BATCH_ID = B.BATCH_ID
				ON B.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS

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
				) PRO ON PRO.OnClear_WO = WOH.No_ COLLATE Latin1_General_100_CI_AS
			WHERE S.Service_End_Date BETWEEN @PARM_START AND @PARM_STOP
				AND C.[Company No_] <> '100001'
				AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED', 'REQUESTED')
				AND WOH.service_type NOT IN ('COVID', 'ON DEMAND', 'SAFETY')
				AND NOT ((S.WO_Status = 'CLOSED' OR WOH.Reported = 1) AND BS.BaseStateID = 33)
				AND NOT ((S.WO_Status = 'CLOSED' OR WOH.Reported = 1) AND COALESCE(WOL_SCHED.No_Scheduled, 0) = 0)
				AND OCC.No_ NOT IN ('OCCUSCAN', '5145')
		) T
/*
		GROUP BY CASE	WHEN T.Credit_Hold = 1 OR COALESCE(T.BaseStateID, 0) = 81 THEN 'Credit Hold'
						WHEN T.Source_Type = 'LAB' AND T.Date_Received_DCP IS NULL THEN 'Waiting For LAB Results'
						WHEN (CHARINDEX('Partial', T.DATAPACK_STATUS) > 0 OR T.DATAPACK_STATUS = 'Not Received') AND T.BATCH_CT > 0 AND COALESCE(T.BaseStateID, 0) <> 33 
							AND CASE WHEN T.OnClear_WO IS NOT NULL THEN 'PROSVCS OnClear' ELSE  COALESCE(T.DCP_Processor, 'Not Assigned') END = 'DCP Management Team' THEN 'Missing DataPack from Field'
						WHEN T.WRE_AND_SUCH = 0 AND COALESCE(T.BaseStateID, 0) = 0 AND T.BATCH_CT > 0 THEN 'Other' 
						WHEN (T.WRE_AND_SUCH = 0 AND COALESCE(T.BaseStateID, 0) = 0 AND T.BATCH_CT = 0 AND T.Service_type NOT IN ('DATASVCS', 'PROSVCS'))
							OR (COALESCE(T.BaseStateID, 0) = 0 AND T.BATCH_CT = 0 AND T.Service_type = 'COTTON DUST') THEN 'No UPLOAD from Field'
						WHEN COALESCE(T.BaseStateID, 0) = 0 AND T.BATCH_CT = 0 AND T.Service_type IN ('DATASVCS', 'PROSVCS')  THEN 'No BATCH created for DATASVCS WO'
						ELSE T.BaseStateName END
				, T.BaseStateID
				, T.CurrentStateDate
				, T.State_Comparison_Weight
				, T.DCP_Processor
				, T.DCP_Processor_ID
				, T.WO_No
				, T.Company_No
				, T.Company_Name
				, T.Customer_No
				, T.Customer_Name
				, T.CSC
				, T.Service_type							
				, T.WO_Status
				, T.Reported							
				, T.Service_Date
				, T.Table_Entities
				, T.Panels
				, T.Credit_Hold
				, T.WRE_AND_SUCH
				, T.BATCH_CT
				, T.Unit
				, T.Techs
				, T.Tech_No
				, T.No_Scheduled
				, T.MSHA
				, T.DONOT_LEAVE_REPORTS
				, T.CONTRACTUAL_TA
				, T.PriorityID
				, T.PriorityName
				, T.Comments
*/

	) X
	WHERE COALESCE(BaseStateID, 0) NOT IN (33, 34)	-- 'Completed', 'Cancelled'
		AND NOT (StateName = 'No BATCH created for DATASVCS WO' AND X.Reported = 1)
			AND NOT (X.Service_type IN ('AUDIO', 'MMP', 'XRAY') AND StateName = 'Missing DataPack from Field' 
						AND Service_End_Date > DATEADD(WEEK, -1, DATEADD(DAY, 7 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))), CONVERT(DATETIME, CONVERT(DATE, GETDATE())))))
			AND NOT (X.Service_type IN ('AUDIO', 'MMP', 'XRAY') AND StateName = 'No UPLOAD from Field' AND Service_End_Date >= CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
			AND NOT (X.StateName = 'No BATCH created for DATASVCS WO' AND X.Service_type = 'PROSVCS')
)

GO


