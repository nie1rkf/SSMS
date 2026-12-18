USE [EXM_DW001]
GO

/****** Object:  View [dbo].[vw_OHS_Deployment]    Script Date: 6/26/2020 2:10:09 PM ******/
SET ANSI_NULLS ON
GO
/*
SET QUOTED_IDENTIFIER ON
GO




CREATE VIEW [dbo].[vw_OHS_Deployment]
AS
*/
	SELECT	T1.ID
			, T1.RSE_NAME
			, T1.Resource_Group
			, T1.[State]
			, T1.Employment_Date
			, T1.Inactive
			, T1.AccountingPeriodYear
			, T1.AccountingPeriodNumber
			, T1.AccountingPeriodName
			, T1.WeekOf
			, T1.DTE
			, T1.EnglishDayNameOfWeek
			, R.*
			, S.Row_No
			, S.Purpose_ID
			, P.Purpose
			, P.Purpose_Label
			, S.Start_Time
			, S.Stop_Time
			, S.Shift_Duration
			, S.Screening_Start
			, S.Screening_Stop
			, S.Screening_Duration
			, CASE WHEN S.Purpose_ID = 18 THEN CASE WHEN S.Screening_Duration <= CC.HDAY_Hrs THEN 0.5 ELSE 1.0 END END AS OHS_Day
			, CASE WHEN S.Purpose_ID = 18 THEN CASE WHEN S.Screening_Duration <= CC.HDAY_Hrs THEN 0.5 ELSE 1.0 END END AS OHS_Day
			
			--, CASE	WHEN O.TO_Label = 'R' AND COALESCE(S.RSE_OHS_Days, 0) > 0 THEN 'ROTSHIFT' 
			--		WHEN COALESCE(S.RSE_OHS_Days, 0) > 0 THEN 'SHIFT' ELSE O.TO_Purpose END AS Purpose
			--, CASE	WHEN COALESCE(D.FullDate, D1.FullDate) < T1.Employment_Date THEN 'X' 
			--		WHEN COALESCE(S.RSE_OHS_Days, 0) > 0 THEN 'S' ELSE COALESCE(O.TO_Label, 'NA') END AS Purpose_Label
			--, S.RSE_OHS_Days
			--, O.TO_Days
			--, CASE WHEN O.TO_Label = 'R' AND COALESCE(S.RSE_OHS_Days, 0) > 0 THEN COALESCE(S.RSE_OHS_Days, 0) ELSE COALESCE(S.RSE_OHS_Days, 0) + COALESCE(O.TO_Days, 0) END AS Total_Days
			--, CASE	WHEN COALESCE(D.FullDate, D1.FullDate) < T1.Employment_Date THEN 'X'
			--		WHEN O.TO_Label = 'R' AND COALESCE(S.RSE_OHS_Days, 0) > 0 THEN 'R/' + CONVERT(VARCHAR(5), S.RSE_OHS_Days) 
			--		WHEN COALESCE(S.RSE_OHS_Days, 0) > 0 THEN CONVERT(VARCHAR(5), S.RSE_OHS_Days) 
			--		ELSE O.TO_Label END AS DisplayLabel
	FROM
	(
		SELECT	T.ID
				, T.RSE_NAME
				, T.Resource_Group
				, T.[State]
				, T.Employment_Date
				, T.Inactive
				, TD.AccountingPeriodYear
				, TD.AccountingPeriodNumber
				, TD.AccountingPeriodName
				, TD.WeekOf
				, TD.DateKey
				, TD.FullDate AS DTE
				, LEFT(TD.EnglishDayNameOfWeek, 3) AS EnglishDayNameOfWeek
		FROM dbo.DIM_TECHS T
				CROSS JOIN dbo.DIM_DATES TD
		WHERE TD.FullDate BETWEEN T.Employment_Date AND COALESCE(T.Termination_Date, '29990101')
			AND TD.AccountingPeriodYear = 2019
			and t.id = 191
			AND TD.AccountingPeriodMonth = 4
	) T1
		LEFT OUTER JOIN dbo.FACT_RSE_OHS_DATA S 
				INNER JOIN dbo.DIM_RESSCHED_TYPE P ON P.ID = S.Purpose_ID
				INNER JOIN dbo.DIM_CONTRACTS CC ON CC.WO_ID = S.WO_ID
			ON S.OHS_ID = T1.ID
				AND S.DateKey = T1.DateKey
		LEFT OUTER JOIN
			(
				SELECT	OHS_ID
						, DateKey
						, Row_No
						, Purpose_Label
				FROM dbo.FACT_RSE_OHS_DATA A
					INNER JOIN dbo.DIM_RESSCHED_TYPE P ON P.ID = A.Purpose_ID
				WHERE Purpose_ID = 17 -- ROTATION
			) R ON R.OHS_ID = T1.ID
				AND R.DateKey = T1.DateKey
	--WHERE (T1.Inactive = 0 
	--	OR (T1.Inactive = 1 
	--		AND CASE WHEN O.TO_Label = 'R' AND COALESCE(S.RSE_OHS_Days, 0) > 0 
	--				THEN COALESCE(S.RSE_OHS_Days, 0) 
	--				ELSE COALESCE(S.RSE_OHS_Days, 0) + COALESCE(O.TO_Days, 0) END > 0))
	--WHERE P.Purpose_Label = 'R'
	order by T1.ID, t1.DTE


GO
--SELECT * FROM  dbo.FACT_RSE_OHS_DATA  WHERE OHS_ID = 191 AND DateKey = 20190423
--ORDER BY OHS_ID, DateKey, Row_No


----SELECT * FROM  dbo.FACT_RSE_OHS_DATA WHERE Purpose_ID = 17 AND Row_No > 1


--SELECT * FROM dbo.DIM_RESSCHED_TYPE 