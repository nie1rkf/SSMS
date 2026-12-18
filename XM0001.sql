DECLARE @PARM_CLIENTID		INT
DECLARE @PARM_FACILITYID	INT
DECLARE @PARM_INTERNALID	INT
DECLARE	@PARM_EMPLOYERID	VARCHAR(50)
DECLARE	@PARM_GOVTID		VARCHAR(25)	
DECLARE @PARM_LAST			VARCHAR(50)
DECLARE @PARM_FIRST			VARCHAR(50)
DECLARE @PARM_NAMESORT		VARCHAR(10)

SET @PARM_CLIENTID = 59
--SET @PARM_FACILITYID = 5193
--SET @PARM_INTERNALID	= 12483529
--SET @PARM_EMPLOYERID	= '068347'
--SET @PARM_GOVTID		= '000068347'
SET @PARM_LAST = 'GAUDET'
--SET @PARM_FIRST = 'KEVIN'

DECLARE @PAM_CLIENTID	INT
DECLARE @PAM_FACILITYID	INT
DECLARE @PAM_INTERNALID	INT
DECLARE	@PAM_EMPLOYERID	VARCHAR(50)
DECLARE	@PAM_GOVTID		VARCHAR(25)	
DECLARE @PAM_LAST		VARCHAR(50)
DECLARE @PAM_FIRST		VARCHAR(50)
DECLARE @PAM_NAMESORT	VARCHAR(10)

SET @PAM_CLIENTID	 = @PARM_CLIENTID	
SET @PAM_FACILITYID	 = @PARM_FACILITYID	
SET @PAM_INTERNALID	 = @PARM_INTERNALID	
SET @PAM_EMPLOYERID	 = @PARM_EMPLOYERID	
SET @PAM_GOVTID		 = @PARM_GOVTID		
SET @PAM_LAST		 = @PARM_LAST		
SET @PAM_FIRST		 = @PARM_FIRST		
SET @PAM_NAMESORT	 = @PARM_NAMESORT	

DECLARE @TBL_TEMP TABLE
(
	XID					INT
	, EID				VARCHAR(50)
	, SSN				VARCHAR(25)	
	, LAST_NAME			VARCHAR(50)
	, FIRST_NAM			VARCHAR(50)
	, LNF_NAME			VARCHAR(150)
	, DISPLAY_NAME		VARCHAR(150)
	, ORG2_ID			INT
	, ORG2_NAME			VARCHAR(85)
	, ORG9_ID			INT
	, ORG9_NAME			VARCHAR(150)
	, GENDER			VARCHAR(1)
	, DOB				DATETIME
	, Cur_Job_Title		VARCHAR(50)
	, Cur_Org_Unit_Name	VARCHAR(50)
)

IF @PAM_INTERNALID IS NOT NULL
BEGIN
	INSERT INTO @TBL_TEMP
		SELECT	E.Employee_id		AS XID
				, EID.IDCode		AS EID
				, E.Govmt_id		AS SSN
				, E.LastName		AS LAST_NAME
				, E.FirstName		AS FIRST_NAME
				, E.LastName + ', ' + E.FirstName + COALESCE(' ' + 	E.MI, '') AS LNF_NAME
				, CASE WHEN @PAM_NAMESORT = 'FNF' 
					THEN E.FirstName + COALESCE(' ' + E.MI, '') + ' ' + E.LastName
					ELSE  E.LastName + ', ' + E.FirstName + COALESCE(' ' + E.MI, '')
					END AS DISPLAY_NAME
				, E.Cur_Client_id	AS ORG2_ID
				, O2.Client_Name	AS ORG2_NAME
				, E.Cur_Location_id	AS ORG9_ID
				, O9.Location_Desc	AS ORG9_NAME
				, E.Sex				AS GENDER
				, CONVERT(VARCHAR(10), E.DOB, 101) AS DOB
				, E.Cur_Job_Title
				, E.Cur_Org_Unit_Name
		FROM dbo.Employees E
			INNER JOIN dbo.Clients O2 ON O2.Client_id = E.Cur_Client_id
			LEFT OUTER JOIN dbo.Locations O9 ON O9.Location_id = E.Cur_Location_id 
			LEFT OUTER JOIN 
				(
					SELECT ID.Employee_id
							, ID.IDCode
					FROM dbo.Emp_IDCodes ID
						INNER JOIN dbo.Emp_IDCode_Types IDT ON IDT.IDCode_Type_id = ID.IDCode_Type_id
															AND IDT.[Type_Name] IN ('Employee #', 'Employee ID')
				)  EID ON EID.Employee_id = E.Employee_id
		WHERE E.Cur_Client_id = @PAM_CLIENTID
			AND	(E.Cur_Location_id = @PAM_FACILITYID OR @PAM_FACILITYID IS NULL)
			AND E.Employee_id = @PAM_INTERNALID
END
ELSE
IF @PAM_EMPLOYERID IS NOT NULL
BEGIN
	INSERT INTO @TBL_TEMP
		SELECT	E.Employee_id		AS XID
				, EID.IDCode		AS EID
				, E.Govmt_id		AS SSN
				, E.LastName		AS LAST_NAME
				, E.FirstName		AS FIRST_NAME
				, E.LastName + ', ' + E.FirstName + COALESCE(' ' + 	E.MI, '') AS LNF_NAME
				, CASE WHEN @PAM_NAMESORT = 'FNF' 
					THEN E.FirstName + COALESCE(' ' + E.MI, '') + ' ' + E.LastName
					ELSE  E.LastName + ', ' + E.FirstName + COALESCE(' ' + E.MI, '')
					END AS DISPLAY_NAME
				, E.Cur_Client_id	AS ORG2_ID
				, O2.Client_Name	AS ORG2_NAME
				, E.Cur_Location_id	AS ORG9_ID
				, O9.Location_Desc	AS ORG9_NAME
				, E.Sex				AS GENDER
				, CONVERT(VARCHAR(10), E.DOB, 101) AS DOB
				, E.Cur_Job_Title
				, E.Cur_Org_Unit_Name
		FROM dbo.Employees E
			INNER JOIN dbo.Clients O2 ON O2.Client_id = E.Cur_Client_id
			LEFT OUTER JOIN dbo.Locations O9 ON O9.Location_id = E.Cur_Location_id 
			LEFT OUTER JOIN 
				(
					SELECT ID.Employee_id
							, ID.IDCode
					FROM dbo.Emp_IDCodes ID
						INNER JOIN dbo.Emp_IDCode_Types IDT ON IDT.IDCode_Type_id = ID.IDCode_Type_id
															AND IDT.[Type_Name] IN ('Employee #', 'Employee ID')
				)  EID ON EID.Employee_id = E.Employee_id
		WHERE E.Cur_Client_id = @PAM_CLIENTID
			AND	(E.Cur_Location_id = @PAM_FACILITYID OR @PAM_FACILITYID IS NULL)
			AND EID.IDCode = @PAM_EMPLOYERID
END
ELSE
IF @PAM_GOVTID IS NOT NULL
BEGIN
	INSERT INTO @TBL_TEMP
		SELECT	E.Employee_id		AS XID
				, EID.IDCode		AS EID
				, E.Govmt_id		AS SSN
				, E.LastName		AS LAST_NAME
				, E.FirstName		AS FIRST_NAME
				, E.LastName + ', ' + E.FirstName + COALESCE(' ' + 	E.MI, '') AS LNF_NAME
				, CASE WHEN @PAM_NAMESORT = 'FNF' 
					THEN E.FirstName + COALESCE(' ' + E.MI, '') + ' ' + E.LastName
					ELSE  E.LastName + ', ' + E.FirstName + COALESCE(' ' + E.MI, '')
					END AS DISPLAY_NAME
				, E.Cur_Client_id	AS ORG2_ID
				, O2.Client_Name	AS ORG2_NAME
				, E.Cur_Location_id	AS ORG9_ID
				, O9.Location_Desc	AS ORG9_NAME
				, E.Sex				AS GENDER
				, CONVERT(VARCHAR(10), E.DOB, 101) AS DOB
				, E.Cur_Job_Title
				, E.Cur_Org_Unit_Name
		FROM dbo.Employees E
			INNER JOIN dbo.Clients O2 ON O2.Client_id = E.Cur_Client_id
			LEFT OUTER JOIN dbo.Locations O9 ON O9.Location_id = E.Cur_Location_id 
			LEFT OUTER JOIN 
				(
					SELECT ID.Employee_id
							, ID.IDCode
					FROM dbo.Emp_IDCodes ID
						INNER JOIN dbo.Emp_IDCode_Types IDT ON IDT.IDCode_Type_id = ID.IDCode_Type_id
															AND IDT.[Type_Name] IN ('Employee #', 'Employee ID')
				)  EID ON EID.Employee_id = E.Employee_id
		WHERE E.Cur_Client_id = @PAM_CLIENTID
			AND	(E.Cur_Location_id = @PAM_FACILITYID OR @PAM_FACILITYID IS NULL)
			AND E.Govmt_id = @PAM_GOVTID
END
ELSE
IF @PAM_LAST IS NOT NULL
BEGIN
	INSERT INTO @TBL_TEMP
		SELECT	E.Employee_id		AS XID
				, EID.IDCode		AS EID
				, E.Govmt_id		AS SSN
				, E.LastName		AS LAST_NAME
				, E.FirstName		AS FIRST_NAME
				, E.LastName + ', ' + E.FirstName + COALESCE(' ' + 	E.MI, '') AS LNF_NAME
				, CASE WHEN @PAM_NAMESORT = 'FNF' 
					THEN E.FirstName + COALESCE(' ' + E.MI, '') + ' ' + E.LastName
					ELSE  E.LastName + ', ' + E.FirstName + COALESCE(' ' + E.MI, '')
					END AS DISPLAY_NAME
				, E.Cur_Client_id	AS ORG2_ID
				, O2.Client_Name	AS ORG2_NAME
				, E.Cur_Location_id	AS ORG9_ID
				, O9.Location_Desc	AS ORG9_NAME
				, E.Sex				AS GENDER
				, CONVERT(VARCHAR(10), E.DOB, 101) AS DOB
				, E.Cur_Job_Title
				, E.Cur_Org_Unit_Name
		FROM dbo.Employees E
			INNER JOIN dbo.Clients O2 ON O2.Client_id = E.Cur_Client_id
			LEFT OUTER JOIN dbo.Locations O9 ON O9.Location_id = E.Cur_Location_id 
			LEFT OUTER JOIN 
				(
					SELECT ID.Employee_id
							, ID.IDCode
					FROM dbo.Emp_IDCodes ID
						INNER JOIN dbo.Emp_IDCode_Types IDT ON IDT.IDCode_Type_id = ID.IDCode_Type_id
															AND IDT.[Type_Name] IN ('Employee #', 'Employee ID')
				)  EID ON EID.Employee_id = E.Employee_id
		WHERE E.Cur_Client_id = @PAM_CLIENTID
			AND	(E.Cur_Location_id = @PAM_FACILITYID OR @PAM_FACILITYID IS NULL)
			AND LEFT(E.LastName, LEN(@PAM_LAST)) = @PAM_LAST
			AND (LEFT(E.FirstName, LEN(@PAM_FIRST)) = @PAM_FIRST OR @PAM_FIRST IS NULL)
END

--SELECT * FROM @TBL_TEMP

	SELECT	T.XID					
			, T.EID				
			, T.SSN				
			, T.LAST_NAME			
			, T.FIRST_NAM			
			, T.LNF_NAME			
			, T.DISPLAY_NAME		
			, T.ORG2_ID			
			, T.ORG2_NAME			
			, T.ORG9_ID			
			, T.ORG9_NAME			
			, T.GENDER			
			, T.DOB				
			, T.Cur_Job_Title		
			, T.Cur_Org_Unit_Name
			, A.CITY_ST
	FROM @TBL_TEMP T
		LEFT OUTER JOIN
			(
				SELECT	A.Employee_id
						, A.City + ', ' + A.[State]  AS CITY_ST
				FROM dbo.Emp_Address A
				INNER JOIN
					(
						SELECT	Employee_id
								, MAX(CONVERT(DATETIME, Active_Date)) AS MAX_DTE
						FROM dbo.Emp_Address
						GROUP BY Employee_id
					) M ON M.Employee_id = A.Employee_id
						AND M.MAX_DTE = CONVERT(DATETIME, A.Active_Date)
			) A ON A.Employee_id = T.XID
ORDER BY DISPLAY_NAME

