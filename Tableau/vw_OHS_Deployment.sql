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

SELECT *
		, CASE	WHEN Purpose = 'SHIFT' AND TO_Purpose IS NULL THEN Purpose_Label
				WHEN Purpose = 'SHIFT' AND TO_Purpose IS NOT NULL THEN TO_Purpose_Label + '\' + CONVERT(VARCHAR(5), OHS_Day)
				WHEN TO_Purpose IS NOT NULL AND MIN_Option_Index = Option_Index THEN TO_Purpose_Label + '*'
				WHEN TO_Purpose IS NOT NULL AND MIN_Option_Index IS NOT NULL THEN TO_Purpose_Label
				WHEN MIN_Option_Index = Option_Index AND OHS_Day IS NULL THEN Purpose_Label
				WHEN Purpose = TO_Purpose THEN Purpose_Label
		END AS DisplayLabel
FROM
(
	SELECT	T1.RSE_ID
			, T1.RSE_NAME
			--, T1.Resource_Group
			--, T1.[State]
			--, T1.Employment_Date
			--, T1.Inactive
			--, T1.AccountingPeriodYear
			--, T1.AccountingPeriodNumber
			--, T1.AccountingPeriodName
			--, T1.WeekOf
			, T1.DTE
			--, T1.EnglishDayNameOfWeek
			, P1.Purpose AS TO_Purpose
			, P1.Purpose_Label AS TO_Purpose_Label
			, M.MIN_Option_Index
			, COALESCE(S.Row_No			, R.Row_No			) AS Row_No
			, COALESCE(S.Purpose_ID		, R.Purpose_ID		) AS Purpose_ID
			, COALESCE(P.Purpose		, P1.Purpose		) AS Purpose
			, COALESCE(P.Purpose_Label	, P1.Purpose_Label	) AS Purpose_Label
			, COALESCE(P.Option_Index	, P1.Option_Index	) AS Option_Index
			, COALESCE(S.Start_Time		, R.Start_Time		) AS Start_Time
			, COALESCE(S.Stop_Time		, R.Stop_Time		) AS Stop_Time
			, COALESCE(S.Shift_Duration	, R.Shift_Duration	) AS Shift_Duration
			, CASE	WHEN S.Purpose_ID = 18 THEN CASE WHEN S.Screening_Duration <= CC.HDAY_Hrs THEN 0.5 ELSE 1.0 END 
					END AS OHS_Day

			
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
		SELECT	T.ID AS RSE_ID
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
			--AND TD.AccountingPeriodMonth = 4
			--and td.FullDate = '2019-01-08 00:00:00.000'
	) T1
		LEFT OUTER JOIN dbo.FACT_RSE_OHS_DATA S 
				INNER JOIN dbo.DIM_RESSCHED_TYPE P ON P.ID = S.Purpose_ID
												AND P.Productive_Time = 1
				INNER JOIN dbo.DIM_CONTRACTS CC ON CC.WO_ID = S.WO_ID
				LEFT OUTER JOIN
					(
						SELECT	S.OHS_ID
								, DateKey
								, MIN(P.Option_Index) AS MIN_Option_Index
						FROM dbo.FACT_RSE_OHS_DATA S 
										INNER JOIN dbo.DIM_RESSCHED_TYPE P ON P.ID = S.Purpose_ID
																		AND P.Productive_Time = 1
						GROUP BY S.OHS_ID
								, DateKey
					) M ON M.OHS_ID = S.OHS_ID
						AND M.DateKey = S.DateKey
						AND M.MIN_Option_Index = P.Option_Index
			ON S.OHS_ID = T1.RSE_ID
				AND S.DateKey = T1.DateKey

		LEFT OUTER JOIN dbo.FACT_RSE_OHS_DATA R
				INNER JOIN dbo.DIM_RESSCHED_TYPE P1 ON P1.ID = R.Purpose_ID
											AND P1.Productive_Time <> 1
			ON R.OHS_ID = T1.RSE_ID
			AND R.DateKey = T1.DateKey
	--WHERE (T1.Inactive = 0 
	--	OR (T1.Inactive = 1 
	--		AND CASE WHEN O.TO_Label = 'R' AND COALESCE(S.RSE_OHS_Days, 0) > 0 
	--				THEN COALESCE(S.RSE_OHS_Days, 0) 
	--				ELSE COALESCE(S.RSE_OHS_Days, 0) + COALESCE(O.TO_Days, 0) END > 0))
	--WHERE R.Purpose_ID IS NOT NULL
) X
	order by X.RSE_ID, X.DTE


GO
--SELECT * FROM  dbo.FACT_RSE_OHS_DATA  WHERE OHS_ID = 191 AND DateKey = 20190423
--ORDER BY OHS_ID, DateKey, Row_No


----SELECT * FROM  dbo.FACT_RSE_OHS_DATA WHERE Purpose_ID = 17 AND Row_No > 1


--SELECT * FROM dbo.DIM_RESSCHED_TYPE 

