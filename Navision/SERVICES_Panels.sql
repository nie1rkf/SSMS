DECLARE @PARM_Show INT
SET @PARM_Show = 0

SELECT	Panel_No
		, Description
		, Test_No
		, Test_Name
		, ActiveDate
		, InactiveDate
		, CurrentDate
FROM
(
	SELECT	P.panel_no AS Panel_No
			, P.description AS Description
			, T.test_no AS Test_No
			, T.name	AS Test_Name
			, P.active_date AS ActiveDate
			, NULLIF(P.inactive_date, '17530101') AS InactiveDate
			, CONVERT(DATETIME, CONVERT(DATE, GETDATE())) AS CurrentDate
	FROM dbo.Examinetics$panel P 
		INNER JOIN dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no 
		INNER JOIN dbo.Examinetics$test T ON T.test_no = PL.test_no
) X
WHERE (@PARM_Show = 0 AND ActiveDate IS NOT NULL AND ActiveDate <= CurrentDate AND (InactiveDate IS NULL OR InactiveDate >= CurrentDate))
		OR (@PARM_Show = 1 AND ActiveDate IS NOT NULL AND ActiveDate <= CurrentDate)
         OR @PARM_Show = 2