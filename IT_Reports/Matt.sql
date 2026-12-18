-- select * from dbo.[Examinetics$Work Order Line] where [Work Order No_] = '459611'
DECLARE @PARM_PERIOD	VARCHAR(31)
SET @PARM_PERIOD	= 'Period 7 2020'

DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = (SELECT period_start FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = @PARM_PERIOD)
SET @PARM_STOP	= (SELECT period_stop FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = @PARM_PERIOD)

select	DV1.Code AS DIV_No
		, DV1.Name AS DIV_Name
		, DV2.Code AS DEPT_No
		, DV2.Name AS DEPT_Name
		, GLE.[G_L Account No_] AS GL_Account_No
		, GLA.Name AS GL_Account_Name
		, GLE.[Posting Date] AS Posting_Date
		, GLE.[Document No_]
		, GLE.[Description]
		, GLE.[Amount]
		, GLE.[Document Date]
		, GLE.[Work Order]
		, v.[Search Name] 
		
FROM dbo.[Examinetics$G_L Entry] GLE 
		INNER JOIN dbo.[Examinetics$G_L Account] GLA ON GLA.No_ = GLE.[G_L Account No_]
		INNER JOIN dbo.[Examinetics$Dimension Value] DV1 ON DV1.Code = GLE.[Global Dimension 1 Code]
		INNER JOIN dbo.[Examinetics$Dimension Value] DV2 ON DV2.Code = GLE.[Global Dimension 2 Code]
		INNER JOIN dbo.[Examinetics$Sales Invoice Header] SIH ON SIH.No_ = GLE.[Document No_]
		LEFT OUTER JOIN dbo.Examinetics$Vendor V ON V.No_ = GLE.[Source No_]
												--AND V.[Invoice Disc_ Code] = GLE.[Document No_]
where GLE.[Document Date] BETWEEN @PARM_START AND @PARM_STOP
AND GLE.[Document Date] BETWEEN '7/12/2020' AND '7/17/2020'
and DV2.Code = 540
AND GLE.[G_L Account No_] NOT IN (4100, 4103, 4105, 4851, 4102, 4104, 5160)
--and SIH.[Work Order No_] = '518060'
--and v.[Search Name] = 'KING, BRAD'
--AND GLE.[Document No_] = '255530'

--select * FROM [dbo].[Examinetics$G_L Account] GLA where GLA.No_	= 5312

--select * from dbo.[Examinetics$Sales Invoice Header] where [Work Order No_] in ('518060') --, 255722, 255137)
--select [Work Order No_], * from dbo.[Examinetics$Sales Invoice Line] where [Document No_] in ('300920') --, 255722, 255137)


--SELECT * FROM dbo.[Examinetics$Resource Schedule Entry] WHERE Description LIKE '%KING%' AND DATE BETWEEN '7/12/2020' AND '7/18/2020' AND No_ = '101704'
