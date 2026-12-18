USE [MIS_Reports]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

alter VIEW dbo.uv_BI_OHSTech_TimeCard_Summary
AS
	SELECT	DISTINCT X.Supervisor_No
			, X.Supervisor
			, X.Tech_No
			, X.Tech_NAME
			, X.Resource_Group
			, X.Position
			, X.Employment_Date
			, X.Skill_Set
			, X.Address
			, X.City
			, X.State
			, X.ZipCode
			, X.Placeholder
			, X.Tech_Lat
			, X.Tech_Long
			, X.WeekOf
			, TC.[Shift]
			, TC.[Drive]
			, TC.[Travel]
			, TC.[Admin]
			, TC.[Training]
			, TC.[Maint]
			, TC.[Tot Prod Hrs]
			, TC.[Tot NonProd Hrs]
			, TC.[AT]
			, TC.[ST]
			, TC.[OT]
			, TC.[DT]
			, TC.[Rotation]
			, TC.[LOA]
			, TC.[Holiday]
			, TC.[PTO_Flag]
			, TC.[Final_PTO]
			, TC.[Timecard_PTO]
			, TC.[Prod_Off_PTO]
			, TC.[Bereave]
			, TC.[Jury]
			, TC.[UTO]
			, TC.[UNSCHEDPTO]
			, TC.[Working on MMP]
			, TC.[DOT]
			, TC.[Night]
			, TC.[WE]
	FROM
	(
		SELECT	DISTINCT  COALESCE(NULLIF(E.[Supervisor ID], ''), '101109') AS Supervisor_No
				, COALESCE(NULLIF(SUP.[Last Name] + ', ' + SUP.[First Name], ''), 'Gardner, Merle') AS Supervisor
				, T.Tech_No
				, T.Tech_NAME
				, T.Resource_Group
				, T.Position
				, T.Employment_Date
				, T.Tech_Rank AS Skill_Set
				, T.Address
				, T.City
				, T.State
				, T.ZipCode
				, T.Tech_Lat
				, T.Tech_Long
				, D.WeekOf
				, T.Placeholder
		FROM MIS_Reports.dbo.uv_BI_OHS_Techs T
			LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Employee E 
				INNER JOIN EXM_NAVISION.dbo.Examinetics$Employee SUP ON SUP.No_ = E.[Supervisor ID]
				ON E.No_ = T.Tech_No
			
			CROSS JOIN MIS_Reports.dbo.Tableau_DimDate D
		WHERE D.FullDate BETWEEN DATEADD(YEAR, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) AND DATEADD(MONTH, 2, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
	) X
		LEFT OUTER JOIN MIS_Reports.dbo.NAV_Tech_Timecard_Summary TC ON TC.Res_No = X.Tech_No COLLATE Latin1_General_100_CI_AS
																AND TC.WeekOf = X.WeekOf


GO