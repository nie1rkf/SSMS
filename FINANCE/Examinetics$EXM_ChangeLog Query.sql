DECLARE @PARM_WO	VARCHAR(20)
DECLARE @PARM_tableName	VARCHAR(50)
SET @PARM_WO = '461164'
SET @PARM_tableName = 'Work Order Header'

SELECT WO_No
		, TableName
		, WOL_Line
		, FieldName
		, OldValue
		, NewValue
		, ChangeDate
		, ChangeTime
		, Description
		, Perpetrator
		, ComputerName
		, SystemUser
FROM
(
	SELECT	CONVERT(XML, keyValue).value('(/key/wono)[1]', 'VARCHAR(20)') 	AS WO_No
			, tableName AS TableName
			, CONVERT(XML, keyValue).value('(/key/lnno)[1]', 'VARCHAR(20)') AS WOL_Line
			, fieldName	AS FieldName
			, oldValue	AS OldValue
			, newValue	AS NewValue
			, CONVERT(DATE, changeDateTime) AS ChangeDate
			, CONVERT(TIME, changeDateTime) AS ChangeTime
			, description	AS Description
			, [user_id]		AS Perpetrator
			, [host_name]	AS ComputerName
			, [system_user]	AS SystemUser
	FROM dbo.Examinetics$EXM_ChangeLog
) X
WHERE tableName = @PARM_tableName
	AND WO_No = @PARM_WO
	--AND fieldName IN ('Service End Date', 'Service Start Date') 

UNION ALL
SELECT	keyValue AS WO_No
		, tableName AS TableName
		, CONVERT(XML, keyValue).value('(/key/lnno)[1]', 'VARCHAR(20)') AS WOL_Line
		, fieldName	AS FieldName
		, oldValue	AS OldValue
		, newValue	AS NewValue
		, CONVERT(DATE, changeDateTime) AS ChangeDate
		, CONVERT(TIME, changeDateTime) AS ChangeTime
		, description	AS Description
		, [user_id]		AS Perpetrator
		, [host_name]	AS ComputerName
		, [system_user]	AS SystemUser
FROM dbo.Examinetics$EXM_ChangeLog
WHERE tableName = @PARM_tableName
	and keyValue = @PARM_WO
	--AND fieldName IN ('Service End Date', 'Service Start Date') 
order by ChangeDate, ChangeTime

