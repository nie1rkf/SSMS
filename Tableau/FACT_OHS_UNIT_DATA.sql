USE [EXM_DW001]
GO

/****** Object:  StoredProcedure [dbo].[DIM_UPDATE_001]    Script Date: 5/6/2020 8:36:43 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE PROC [dbo].[sp_FACT_RSE_OHS_DATA] 
AS 
BEGIN 

	--======================================================================================================================================================
	-- DELETE from FACT_RSE_OHS_DATA of WO's that no long exist
	PRINT 'DELETE from FACT_RSE_OHS_DATA of WOs that no long exist:  ' + CONVERT(VARCHAR, GETDATE(), 22)
	DELETE
	FROM dbo.FACT_RSE_OHS_DATA
	WHERE WO_ID NOT IN (SELECT WO_ID FROM dbo.FACT_WO_DATA)

	DELETE
	FROM dbo.FACT_RSE_OHS_DATA
	WHERE ID IN (	SELECT	R.ID
					FROM dbo.FACT_RSE_OHS_DATA R
						LEFT OUTER JOIN
							(	
								SELECT	R.WO_No
										, R.DateKey
										, R.OHS_ID
								FROM
								(
									SELECT	DISTINCT RSE.[Work Order No_] AS WO_No
											, D.DateKey
											, T1.ID AS OHS_ID
									FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
										INNER JOIN dbo.DIM_DATES D ON D.FullDate = RSE.Date
										INNER JOIN dbo.DIM_TECHS T1 ON T1.RSE_No = RSE.No_ COLLATE Latin1_General_100_CI_AS
									WHERE RSE.Purpose = 'SHIFT'
										AND RSE.No_ <> ''
										AND RSE.Type = 1
								) R
							) RSE ON RSE.WO_No = R.WO_No COLLATE Latin1_General_100_CI_AS
								AND RSE.DateKey = R.DateKey
								AND RSE.OHS_ID = R.OHS_ID
					WHERE RSE.WO_No IS NULL)

	--======================================================================================================================================================
	-- UPDATE WOs FACT_RSE_OHS_DATA
	PRINT 'UPDATE WOs FACT_RSE_OHS_DATA:  ' + CONVERT(VARCHAR, GETDATE(), 22)
	UPDATE DIM
	SET DIM.RSE_OHS_Days = N.RSE_OHS_Days
		, DIM.RSE_OHS_Revenue = N.RSE_OHS_Revenue
	FROM dbo.FACT_RSE_OHS_DATA DIM
		INNER JOIN
			(
				SELECT	ID
						, COALESCE(CONVERT(VARCHAR, DateKey),'') + '~'
							+ COALESCE(CONVERT(VARCHAR, OHS_ID),'') + '~'
							+ COALESCE(CONVERT(VARCHAR, COALESCE(RSE_OHS_Days, 0)),'') + '~'
							+ COALESCE(CONVERT(VARCHAR, RSE_OHS_Revenue),'') AS Current_CompSTR
				FROM dbo.FACT_RSE_OHS_DATA
			) C ON C.ID = DIM.ID
		INNER JOIN
			(
				SELECT	R.ID
						, RSE.DateKey
						, RSE.OHS_ID
						, COALESCE(RSE.RSE_OHS_Days, 0)	AS RSE_OHS_Days
						, CONVERT(DEC(10,2), ROUND((WO.RPR_Revenue * 1.0) / COALESCE(RSE.RSE_CT, 1), 2)) AS RSE_OHS_Revenue
						, COALESCE(CONVERT(VARCHAR, RSE.DateKey),'') + '~'
							+ COALESCE(CONVERT(VARCHAR, RSE.OHS_ID),'') + '~'
							+ COALESCE(CONVERT(VARCHAR, COALESCE(RSE.RSE_OHS_Days, 0)),'') + '~'
							+ COALESCE(CONVERT(VARCHAR, CONVERT(DEC(10,2), ROUND((WO.RPR_Revenue * 1.0) / RSE.RSE_CT, 2))),'') AS NEW_CompSTR
				FROM dbo.FACT_RSE_OHS_DATA R
					INNER JOIN dbo.FACT_WO_DATA WO ON WO.ID = R.WO_ID
					INNER JOIN
						(	
							SELECT	R.WO_No
									, R.DateKey
									, R.OHS_ID
									, R.RSE_CT
									, SUM(CASE WHEN R.Shift_Duration <= R.Contract_Day THEN 0.5 ELSE 1.0 END) AS RSE_OHS_Days
							FROM
							(
								SELECT	RSE.[Work Order No_] AS WO_No
										, D.DateKey
										, T1.ID AS OHS_ID
										, CT.RSE_CT
										, CC.HDAY_Hrs AS Contract_Day
										, SUM(MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.[screening_start], RSE.[screening_stop])) AS Shift_Duration
								FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
									INNER JOIN EXM_DW001.dbo.FACT_WO_DATA WOH
											INNER JOIN EXM_DW001.dbo.DIM_CONTRACTS CC ON CC.Customer_ID = WOH.Customer_ID
										ON WOH.WO_No = RSE.[Work Order No_] COLLATE Latin1_General_100_CI_AS
									INNER JOIN dbo.DIM_DATES D ON D.FullDate = RSE.Date
									INNER JOIN dbo.DIM_TECHS T1 ON T1.RSE_No = RSE.No_ COLLATE Latin1_General_100_CI_AS
									INNER JOIN 
										(
											SELECT	[Work Order No_] AS WO_No
													, Purpose
													, Type
													, COUNT(DISTINCT No_) * COUNT(DISTINCT [Date]) AS RSE_CT
											FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry]
											WHERE Purpose = 'SHIFT'
												AND No_ <> ''
												AND Type = 1
											GROUP BY [Work Order No_]
													, Purpose
													, Type
										) CT ON CT.WO_No = RSE.[Work Order No_]
											AND CT.Purpose = RSE.Purpose
								WHERE RSE.Purpose = 'SHIFT'
									AND RSE.No_ <> ''
									AND RSE.Type = 1
								GROUP BY RSE.[Work Order No_]
										, D.DateKey
										, T1.ID
										, CT.RSE_CT
										, CC.HDAY_Hrs
							) R
							GROUP BY R.WO_No
									, R.DateKey
									, R.OHS_ID
									, R.RSE_CT
						) RSE ON RSE.WO_No = R.WO_No COLLATE Latin1_General_100_CI_AS
							AND RSE.DateKey = R.DateKey
							AND RSE.OHS_ID = R.OHS_ID
			) N ON N.ID = DIM.ID
	WHERE C.Current_CompSTR <> N.New_CompSTR

	--======================================================================================================================================================
	-- INSERT new FACT_RSE_OHS_DATA into dbo.FACT_RSE_UNIT_DATA table
	PRINT 'INSERT new FACT_RSE_OHS_DATA into dbo.FACT_RSE_UNIT_DATA table:  ' + CONVERT(VARCHAR, GETDATE(), 22)
	INSERT INTO dbo.FACT_RSE_OHS_DATA (WO_ID, WO_No, DateKey, OHS_ID, RSE_OHS_Days, RSE_OHS_Revenue)
		SELECT	WO.ID AS WO_ID
				, WO.WO_No
				, RSE.DateKey
				, RSE.OHS_ID
				, COALESCE(RSE.RSE_OHS_Days, 0)	AS RSE_OHS_Days
				, CONVERT(DEC(10,2), ROUND((WO.RPR_Revenue * 1.0) / RSE.RSE_CT, 2)) AS RSE_OHS_Revenue
		FROM dbo.FACT_WO_DATA WO
			LEFT OUTER JOIN dbo.FACT_RSE_OHS_DATA FACT ON FACT.WO_ID = WO.ID
			INNER JOIN
				(	
					SELECT	R.WO_No
							, R.DateKey
							, R.OHS_ID AS OHS_ID
							, R.RSE_CT
							, SUM(CASE WHEN R.Shift_Duration <= R.Contract_Day THEN 0.5 ELSE 1.0 END) AS RSE_OHS_Days
					FROM
					(
						SELECT	RSE.[Work Order No_] AS WO_No
								, D.DateKey
								, T1.ID AS OHS_ID
								, CT.RSE_CT
								, CC.HDAY_Hrs AS Contract_Day
								, SUM(MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.[screening_start], RSE.[screening_stop])) AS Shift_Duration
						FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
							INNER JOIN EXM_DW001.dbo.FACT_WO_DATA WOH
									INNER JOIN EXM_DW001.dbo.DIM_CONTRACTS CC ON CC.Customer_ID = WOH.Customer_ID
								ON WOH.WO_No = RSE.[Work Order No_] COLLATE Latin1_General_100_CI_AS
							INNER JOIN dbo.DIM_DATES D ON D.FullDate = RSE.Date
							INNER JOIN dbo.DIM_TECHS T1 ON T1.RSE_No = RSE.No_ COLLATE Latin1_General_100_CI_AS
							INNER JOIN 
								(
									SELECT	[Work Order No_] AS WO_No
											, Purpose
											, Type
											, COUNT(DISTINCT No_) * COUNT(DISTINCT [Date]) AS RSE_CT
									FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry]
									WHERE Purpose = 'SHIFT'
										AND No_ <> ''
										AND Type = 1
									GROUP BY [Work Order No_]
											, Purpose
											, Type
								) CT ON CT.WO_No = RSE.[Work Order No_]
									AND CT.Purpose = RSE.Purpose
						WHERE RSE.Purpose = 'SHIFT'
							AND RSE.No_ <> ''
							AND RSE.Type = 1
						GROUP BY RSE.[Work Order No_]
								, D.DateKey
								, T1.ID
								, CT.RSE_CT
								, CC.HDAY_Hrs
					) R
					GROUP BY R.WO_No
							, R.DateKey
							, R.OHS_ID
							, R.RSE_CT
				) RSE ON RSE.WO_No = WO.WO_No COLLATE Latin1_General_100_CI_AS
		WHERE FACT.ID IS NULL

	--======================================================================================================================================================
	-- DELETE from FACT_RSE_UNIT_DATA of WO's that no long exist
	PRINT 'DELETE from FACT_RSE_UNIT_DATA of WOs that no long exist:  ' + CONVERT(VARCHAR, GETDATE(), 22)
	DELETE
	FROM dbo.FACT_RSE_UNIT_DATA
	WHERE WO_ID NOT IN (SELECT WO_ID FROM dbo.FACT_WO_DATA)

	DELETE
	FROM dbo.FACT_RSE_UNIT_DATA
	WHERE ID IN (	SELECT	R.ID
					FROM dbo.FACT_RSE_UNIT_DATA R
						LEFT OUTER JOIN
							(	
								SELECT	R.WO_No
										, R.DateKey
										, R.UNIT_ID
								FROM
								(
									SELECT	DISTINCT RSE.[Work Order No_] AS WO_No
											, D.DateKey
											, U.ID AS UNIT_ID
									FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
										INNER JOIN dbo.DIM_DATES D ON D.FullDate = RSE.Date
										INNER JOIN dbo.DIM_MOBILEUNITS U ON U.RSE_No = RSE.No_ COLLATE Latin1_General_100_CI_AS
									WHERE RSE.Purpose = 'SHIFT'
										AND RSE.No_ <> ''
										AND RSE.Type = 2
								) R
							) RSE ON RSE.WO_No = R.WO_No COLLATE Latin1_General_100_CI_AS
								AND RSE.DateKey = R.DateKey
								AND RSE.UNIT_ID = R.UNIT_ID
					WHERE RSE.WO_No IS NULL)

	--======================================================================================================================================================
	-- UPDATE WOs FACT_RSE_UNIT_DATA
	PRINT 'UPDATE WOs FACT_RSE_UNIT_DATA:  ' + CONVERT(VARCHAR, GETDATE(), 22)
	UPDATE DIM
	SET DIM.RSE_UNIT_Days = N.RSE_UNIT_Days
		, DIM.RSE_UNIT_Revenue = N.RSE_UNIT_Revenue
	FROM dbo.FACT_RSE_UNIT_DATA DIM
		INNER JOIN
			(
				SELECT	ID
						, COALESCE(CONVERT(VARCHAR, DateKey),'') + '~'
							+ COALESCE(CONVERT(VARCHAR, UNIT_ID),'') + '~'
							+ COALESCE(CONVERT(VARCHAR, COALESCE(RSE_UNIT_Days, 0)),'') + '~'
							+ COALESCE(CONVERT(VARCHAR, RSE_UNIT_Revenue),'') AS Current_CompSTR
				FROM dbo.FACT_RSE_UNIT_DATA
			) C ON C.ID = DIM.ID
		INNER JOIN
			(
				SELECT	R.ID
						, RSE.DateKey
						, RSE.UNIT_ID
						, COALESCE(RSE.RSE_UNIT_Days, 0)	AS RSE_UNIT_Days
						, CONVERT(DEC(10,2), ROUND((WO.RPR_Revenue * 1.0) / COALESCE(RSE.RSE_CT, 1), 2)) AS RSE_UNIT_Revenue
						, COALESCE(CONVERT(VARCHAR, RSE.DateKey),'') + '~'
							+ COALESCE(CONVERT(VARCHAR, RSE.UNIT_ID),'') + '~'
							+ COALESCE(CONVERT(VARCHAR, COALESCE(RSE.RSE_UNIT_Days, 0)),'') + '~'
							+ COALESCE(CONVERT(VARCHAR, CONVERT(DEC(10,2), ROUND((WO.RPR_Revenue * 1.0) / RSE.RSE_CT, 2))),'') AS NEW_CompSTR
				FROM dbo.FACT_RSE_UNIT_DATA R
					INNER JOIN dbo.FACT_WO_DATA WO ON WO.ID = R.WO_ID
					INNER JOIN
						(	
							SELECT	R.WO_No
									, R.DateKey
									, R.UNIT_ID
									, R.RSE_CT
									, SUM(CASE WHEN R.Shift_Duration <= R.Contract_Day THEN 0.5 ELSE 1.0 END) AS RSE_UNIT_Days
							FROM
							(
								SELECT	RSE.[Work Order No_] AS WO_No
										, D.DateKey
										, U.ID AS UNIT_ID
										, CT.RSE_CT
										, CC.HDAY_Hrs AS Contract_Day
										, SUM(MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.[screening_start], RSE.[screening_stop])) AS Shift_Duration
								FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
									INNER JOIN EXM_DW001.dbo.FACT_WO_DATA WOH
											INNER JOIN EXM_DW001.dbo.DIM_CONTRACTS CC ON CC.Customer_ID = WOH.Customer_ID
										ON WOH.WO_No = RSE.[Work Order No_] COLLATE Latin1_General_100_CI_AS
									INNER JOIN dbo.DIM_DATES D ON D.FullDate = RSE.Date
									INNER JOIN dbo.DIM_MOBILEUNITS U ON U.RSE_No = RSE.No_ COLLATE Latin1_General_100_CI_AS
									INNER JOIN 
										(
											SELECT	[Work Order No_] AS WO_No
													, COUNT(DISTINCT No_) * COUNT(DISTINCT Date) AS RSE_CT
											FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry]
											WHERE Purpose = 'SHIFT'
												AND No_ <> ''
												AND Type = 2
											GROUP BY [Work Order No_]
										) CT ON CT.WO_No = RSE.[Work Order No_]
								WHERE RSE.Purpose = 'SHIFT'
									AND RSE.No_ <> ''
									AND RSE.Type = 2
								GROUP BY RSE.[Work Order No_]
										, D.DateKey
										, U.ID
										, CT.RSE_CT
										, CC.HDAY_Hrs
							) R
							GROUP BY R.WO_No
									, R.DateKey
									, R.UNIT_ID
									, R.RSE_CT
						) RSE ON RSE.WO_No = R.WO_No COLLATE Latin1_General_100_CI_AS
							AND RSE.DateKey = R.DateKey
							AND RSE.UNIT_ID = R.UNIT_ID
			) N ON N.ID = DIM.ID
	WHERE C.Current_CompSTR <> N.New_CompSTR

	--======================================================================================================================================================
	-- INSERT new FACT_RSE_UNIT_DATA into dbo.FACT_RSE_UNIT_DATA table
	PRINT 'INSERT new FACT_RSE_UNIT_DATA into dbo.FACT_RSE_UNIT_DATA table:  ' + CONVERT(VARCHAR, GETDATE(), 22)
	INSERT INTO dbo.FACT_RSE_UNIT_DATA (WO_ID, WO_No, DateKey, UNIT_ID, RSE_Unit_Days, RSE_Unit_Revenue)
		SELECT	WO.ID AS WO_ID
				, WO.WO_No
				, RSE.DateKey
				, RSE.UNIT_ID
				, COALESCE(RSE.RSE_Unit_Days, 0) AS RSE_Unit_Days
				, CONVERT(DEC(10,2), ROUND((WO.RPR_Revenue * 1.0) / RSE.RSE_CT, 2)) AS RSE_Unit_Revenue
		FROM dbo.FACT_WO_DATA WO
			LEFT OUTER JOIN dbo.FACT_RSE_UNIT_DATA FACT ON FACT.WO_ID = WO.ID
			INNER JOIN
				(			
					SELECT	R.WO_No
							, R.DateKey
							, R.UNIT_ID AS UNIT_ID
							, R.RSE_CT
							, SUM(CASE WHEN R.Shift_Duration <= R.Contract_Day THEN 0.5 ELSE 1.0 END) AS RSE_Unit_Days
					FROM
					(

						SELECT	RSE.[Work Order No_] AS WO_No
								, D.DateKey
								, U.ID AS UNIT_ID
								, CT.RSE_CT
								, CC.HDAY_Hrs AS Contract_Day
								, SUM(MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.[screening_start], RSE.[screening_stop])) AS Shift_Duration
						FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
							INNER JOIN EXM_DW001.dbo.FACT_WO_DATA WOH
									INNER JOIN EXM_DW001.dbo.DIM_CONTRACTS CC ON CC.Customer_ID = WOH.Customer_ID
								ON WOH.WO_No = RSE.[Work Order No_] COLLATE Latin1_General_100_CI_AS
							INNER JOIN dbo.DIM_DATES D ON D.FullDate = RSE.Date
							INNER JOIN dbo.DIM_MOBILEUNITS U ON U.RSE_No = RSE.No_ COLLATE Latin1_General_100_CI_AS
							INNER JOIN 
								(
									SELECT	[Work Order No_] AS WO_No
											, COUNT(DISTINCT No_) * COUNT(DISTINCT Date) AS RSE_CT
									FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry]
									WHERE Purpose = 'SHIFT'
										AND No_ <> ''
										AND Type = 2
									GROUP BY [Work Order No_]
								) CT ON CT.WO_No = RSE.[Work Order No_]
						WHERE RSE.Purpose = 'SHIFT'
							AND RSE.No_ <> ''
							AND RSE.Type = 2
						GROUP BY RSE.[Work Order No_]
								, D.DateKey
								, U.ID
								, CT.RSE_CT
								, CC.HDAY_Hrs
					) R
					GROUP BY R.WO_No
							, R.DateKey
							, R.RSE_CT
							, R.UNIT_ID
				) RSE ON RSE.WO_No = WO.WO_No COLLATE Latin1_General_100_CI_AS
		WHERE FACT.ID IS NULL

END 



GO


		