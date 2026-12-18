USE [DataPipe_PROD]
GO


SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


/*




-- =============================================
-- Author:		Randy Frain
-- Create date: 06/02/2020
-- Description:	Data DCP WO Analysis
-- =============================================
alter FUNCTION [dbo].[uf_EXM_DCP_WO_Analysis]
(	
	@PARM_START		DATETIME
	, @PARM_STOP	DATETIME
	--, @PARM_STATUS	VARCHAR(20) = NULL
)
RETURNS TABLE 
AS
RETURN 
(
*/
	DECLARE @PARM_START DATETIME
	DECLARE @PARM_STOP DATETIME
	SET @PARM_START = ( SELECT CONVERT(DATETIME, CONVERT(DATE, MIN(CreatedDateTime))) AS MIN_CreatedDateTime FROM dbo.EXMFLW_Entities WHERE Year(CreatedDateTime) >= 2019 AND CurrentBaseStateID NOT IN (33, 34, 63))
	SET @PARM_STOP  = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
	--select @PARM_START, @PARM_STOP

	SELECT DISTINCT WO_No
			, CASE	WHEN DCP_Processor = 'Not Assigned' AND Service_type IN ('DATASVCS', 'PROSVCS')
					THEN COALESCE((SELECT DisplayName FROM DataPipe_PROD.dbo.EXMFLW_UserAccounts WHERE SAMAccountName = CSC), REPLACE(CSC, '.', ' '))
					WHEN StateName = 'Waiting For LAB Results' THEN 'Medical Services'
					WHEN StateName IN ('No UPLOAD from Field', 'Missing DataPack from Field') AND (Panels = 'No Panels\Tests Scheduled' OR Service_type IN ('COVID', 'COTTON DUST')) THEN 'CSCs'
					WHEN StateName IN ('No UPLOAD from Field', 'Missing DataPack from Field') AND Panels <> 'No Panels\Tests Scheduled' THEN 'Operations'
					ELSE DCP_Processor END AS DCP_Processor
			, StateName
			, Company_No
			, Company_Name
			, Customer_No
			, Customer_Name
			, Service_type
			, WO_Status
			, PriorityName
			, Service_End_Date
			, CASE WHEN StateName IN ('No UPLOAD from Field', 'Missing DataPack from Field') THEN NULL ELSE Date_Received_DCP END AS Date_Received_DCP
			
			, MSHA
			, DONOT_LEAVE_REPORTS
			, CONTRACTUAL_TA			
			, Panels
			, CSC
			, Unit
			, Techs
			, No_Scheduled AS Tests_Scheduled
			, CASE	WHEN DCP_Processor = 'Not Assigned' AND Service_type IN ('DATASVCS', 'PROSVCS')
					THEN (SELECT ID FROM DataPipe_PROD.dbo.EXMFLW_UserAccounts WHERE SAMAccountName = CSC)
					WHEN StateName IN ('No UPLOAD from Field', 'Missing DataPack from Field') THEN NULL
					ELSE DCP_Processor_ID END AS DCP_Processor_ID
			, COALESCE(State_Comparison_Weight, 10) AS BaseStateOrder
			, BaseStateID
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
				, COALESCE(T.Panels, 'No Panels\Tests Scheduled') AS Panels
				, MAX(T.Date_Received_DCP) AS Date_Received_DCP
				, T.Credit_Hold
				, T.WRE_AND_SUCH
				, T.BATCH_CT
				, T.Unit
				, T.Techs
				, T.No_Scheduled
				, T.MSHA
				, T.DONOT_LEAVE_REPORTS
				, T.CONTRACTUAL_TA
				, T.PriorityID
				, T.PriorityName
		FROM 
		(
			SELECT	DISTINCT WOH.No_ COLLATE Latin1_General_100_CI_AS AS WO_No
					, C.[Company No_] AS Company_No
					, C.[Company Name] AS Company_Name
					, WOH.[Customer No_] AS Customer_No
					, WOH.[Customer Name] AS Customer_Name
					, WOH.[Account Administrator] COLLATE Latin1_General_100_CI_AS AS CSC
					, WOH.service_type AS Service_type
					, S.WO_Status
					, WOH.Reported
					, S.Service_Date
					, CASE WHEN CUS.[Credit Limit (LCY)] <> 0 THEN 1 ELSE 0 END AS Credit_Hold
					, B.Date_Received_DCP
					, COALESCE(DCP.BATCH_CT, 0) AS BATCH_CT
					, COALESCE(DCP.RECEIVED_CT, 0) AS RECEIVED_CT
					, (	SELECT TOP 1 Type + '|' + No_ + '|' + Description + '|' + [Billing Option]
									FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line]
									WHERE [Work Order No_] = WOH.No_
										AND (COALESCE(NULLIF([No_ Scheduled], 0), [No_ Serviced]) > 0 
											OR ([No_ Scheduled] = 0 AND [Billing Option] = 'CANCELLED'))
										--AND [No_ Scheduled] > 0
										AND Type NOT IN ('CHARGE', 'NOTE')
									ORDER BY [Line No_]) AS Panels
					, COALESCE(WRE.Test_No, 0) AS WRE_AND_SUCH
					, CASE	WHEN DCP.BATCH_CT = 0 OR DCP.RECEIVED_CT = 0 THEN 'Not Received'
							WHEN DCP.BATCH_CT <> DCP.RECEIVED_CT THEN 'Partial (' + CONVERT(VARCHAR(5), DCP.RECEIVED_CT) + ' of ' + CONVERT(VARCHAR(5), DCP.BATCH_CT) + ')'
							ELSE '' END AS DATAPACK_STATUS
					, STUFF((SELECT DISTINCT ';' + No_
							FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry]
							WHERE [Work Order No_] = WOH.No_
								AND Type = 2
								AND Purpose = 'SHIFT'
							FOR XML PATH('')),1,1,'') AS Unit
					, STUFF((SELECT DISTINCT ';' + Description
							FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry]
							WHERE [Work Order No_] = WOH.No_
								AND Type = 1
								AND Purpose = 'SHIFT'
							FOR XML PATH('')),1,1,'') AS Techs
					, B.Source_Type
					, BS.PriorityID
					, BS.PriorityName
					, BS.BaseStateID
					, BS.BaseStateName
					, BS.State_Comparison_Weight
					, BS.DCP_Processor_ID
					, PRO.OnClear_WO
					, CASE WHEN PRO.OnClear_WO IS NOT NULL THEN 'PROSVCS OnClear' ELSE  COALESCE(BS.DCP_Processor, 'Not Assigned') END AS DCP_Processor
					, COALESCE(WOL_SCHED.No_Scheduled, 0) AS No_Scheduled
					, CASE WHEN C.regulatory_agency = 'MSHA' THEN 'X' END AS MSHA
					, CASE WHEN C.[Company No_] IN ('100692', '102293', '102457', '110390', '110544', '110619', '100656', '104579', '100845', '113274', '112267', '102427', '100813', '110338', '110865')
							THEN 'X' END AS DONOT_LEAVE_REPORTS
					, CASE WHEN C.[Company No_] IN ('112690', '110525', '110543', '102354') THEN 'X' END AS CONTRACTUAL_TA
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
				LEFT OUTER JOIN dbo.BATCH B 
					LEFT OUTER JOIN
						(
							SELECT	WO_No
									, COUNT(BATCH_ID) AS BATCH_CT
									, SUM(CASE WHEN Date_Received_DCP IS NOT NULL THEN 1 ELSE 0 END) AS RECEIVED_CT
							FROM dbo.BATCH 
							GROUP BY WO_No
						) DCP ON DCP.WO_No = B.WO_No
					LEFT OUTER JOIN 
						(	
							SELECT	WO_No
									, BATCH_ID
									, PriorityID
									, PriorityName
									, CurrentBaseStateID AS BaseStateID
									, BaseStateName
									, State_Comparison_Weight
									, DCP_Processor_ID
									, DCP_Processor
							FROM
							(	
								SELECT DISTINCT B.WO_No
										, B.BATCH_ID
										, E.PriorityID
										, P.Name AS PriorityName
										, E.CurrentBaseStateID
										, BS.Name AS BaseStateName
										, BS.State_Comparison_Weight
										, UA.ID AS DCP_Processor_ID
										, UA.DisplayName AS DCP_Processor
										, ROW_NUMBER() OVER (PARTITION BY B.WO_No, B.BATCH_ID ORDER BY BS.State_Comparison_Weight) AS ROWNO
								FROM DataPipe_PROD.dbo.BATCH B
									INNER JOIN DataPipe_PROD.dbo.EXMFLW_Entities E
											INNER JOIN DataPipe_PROD.dbo.EXMFLW_BaseStates BS ON BS.ID = E.CurrentBaseStateID
											INNER JOIN DataPipe_PROD.dbo.EXMFLW_UserAccounts UA ON UA.ID = E.CurrentOwnerID
											INNER JOIN DataPipe_PROD.dbo.EXMFLW_EntityPriorities P ON P.ID = E.PriorityID
										ON E.Batch_ID = B.BATCH_ID
											AND E.Table_Ref = 'BATCH'
							) X
							WHERE ROWNO = 1
						) BS ON BS.WO_No = B.WO_No COLLATE Latin1_General_100_CI_AS
							AND BS.BATCH_ID = B.BATCH_ID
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
			WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
				AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED', 'REQUESTED')
				AND NOT (S.WO_Status = 'CLOSED' AND BS.BaseStateID = 33)
				AND NOT (S.WO_Status = 'CLOSED' AND COALESCE(WOL_SCHED.No_Scheduled, 0) = 0)
				AND OCC.No_ <> 'OCCUSCAN'
		) T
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
				, COALESCE(T.Panels, 'No Panels\Tests Scheduled')
				, T.Credit_Hold
				, T.WRE_AND_SUCH
				, T.BATCH_CT
				, T.Unit
				, T.Techs
				, T.No_Scheduled
				, T.MSHA
				, T.DONOT_LEAVE_REPORTS
				, T.CONTRACTUAL_TA
				, T.PriorityID
				, T.PriorityName
	) X
	WHERE COALESCE(BaseStateID, 0) NOT IN (33, 34)	-- 'Completed', 'Cancelled'
		AND NOT (StateName = 'No BATCH created for DATASVCS WO' AND X.Reported = 1)
			AND NOT (X.Service_type IN ('AUDIO', 'MMP', 'XRAY') AND StateName = 'Missing DataPack from Field' 
						AND Service_End_Date > DATEADD(WEEK, -1, DATEADD(DAY, 7 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))), CONVERT(DATETIME, CONVERT(DATE, GETDATE())))))
			AND NOT (X.Service_type IN ('AUDIO', 'MMP', 'XRAY') AND StateName = 'No UPLOAD from Field' AND Service_End_Date >= CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
--)


GO
