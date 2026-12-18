------------------------------------------------------------------------------------------------------------------------------------------------------------
SELECT  '------------------------------------------------------------------------------------------------------------------------------------------------------------'
		+ CHAR(13) + CHAR(10)
		+ 'ALTER TRIGGER [dbo].[TGR_' + Table_Name + '_DeleteLog]' + CHAR(13) + CHAR(10) + CHAR(9)
		+ 'ON  dbo.' + Table_Name + CHAR(13) + CHAR(10) + CHAR(9)
		+ 'AFTER DELETE' + CHAR(13) + CHAR(10)
		+ 'AS' + CHAR(13) + CHAR(10) + CHAR(9)
		+ 'BEGIN' + CHAR(13) + CHAR(10) + CHAR(9) + CHAR(9)
		+ 'DECLARE @Cinfo VARBINARY(128)' + CHAR(13) + CHAR(10) + CHAR(9) + CHAR(9)
		+ 'SELECT @Cinfo = Context_Info()' + CHAR(13) + CHAR(10) + CHAR(9) + CHAR(9)
		
		+ 'IF EXISTS' + CHAR(13) + CHAR(10) + CHAR(9) + CHAR(9)
		+ '(SELECT 1' + CHAR(13) + CHAR(10) + CHAR(9) + CHAR(9) + CHAR(9)
		+ 'FROM dbo.EXM_TriggerControl' + CHAR(13) + CHAR(10) + CHAR(9) + CHAR(9) + CHAR(9)
		+ 'WHERE code = @Cinfo' + CHAR(13) + CHAR(10) + CHAR(9) + CHAR(9) + CHAR(9) + CHAR(9)
		+ 'AND SYSTEM_USER = username' + CHAR(13) + CHAR(10) + CHAR(9) + CHAR(9) + CHAR(9) + CHAR(9)
		+ 'AND GETDATE() BETWEEN datecreated AND expires' + CHAR(13) + CHAR(10) + CHAR(9) + CHAR(9) + CHAR(9)
		+ ')' + CHAR(13) + CHAR(10) + CHAR(9) + CHAR(9)

		--+ 'IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273' + CHAR(13) + CHAR(10) + CHAR(9) + CHAR(9) + CHAR(9)
		--+ 'OR'  + CHAR(13) + CHAR(10) + CHAR(9) + CHAR(9) + CHAR(9)
		--+ '@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273'  + CHAR(13) + CHAR(10) + CHAR(9) + CHAR(9) + CHAR(9)
		
		+ 'BEGIN'  + CHAR(13) + CHAR(10) + CHAR(9) + CHAR(9)  + CHAR(9)
		+ 'RETURN'  + CHAR(13) + CHAR(10) + CHAR(9) + CHAR(9)
		+ 'END'  + CHAR(13) + CHAR(10) + CHAR(9) + CHAR(9)  + CHAR(9)
		+ 'ELSE'  + CHAR(13) + CHAR(10) + CHAR(9) + CHAR(9)
		+ 'BEGIN'  + CHAR(13) + CHAR(10) + CHAR(9) + CHAR(9) + CHAR(9)
		+ 'PRINT ''Trigger Muted''' + CHAR(13) + CHAR(10) + CHAR(9) + CHAR(9)
		+ 'END'  + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + CHAR(9) + CHAR(9)
				
		+ 'SET NOCOUNT ON;'  + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + CHAR(9) + CHAR(9) + CHAR(9)
		+ 'INSERT INTO DataPipe_Deleted.dbo.' + Table_Name + CHAR(13) + CHAR(10) + CHAR(9) + CHAR(9) + CHAR(9) + CHAR(9) + CHAR(9) + CHAR(9)
		+ '(' + LEFT(REPLACE(REPLACE(REPLACE(col_list, '[', ''), ']', ', '), ', RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME', ''), LEN(REPLACE(REPLACE(REPLACE(col_list, '[', ''), ']', ', '), ', RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME', '')) - 1)
		+ CHAR(13) + CHAR(10) + CHAR(9) + CHAR(9) + CHAR(9) + CHAR(9) + CHAR(9) + CHAR(9)
		+ ', RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)'
		+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + CHAR(9) + CHAR(9) + CHAR(9) + CHAR(9)
		+ 'SELECT' + CHAR(9) + 	LEFT(REPLACE(REPLACE(REPLACE(col_list, '[', ''), ']', ', '), ', RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME', ''), LEN(REPLACE(REPLACE(REPLACE(col_list, '[', ''), ']', ', '), ', RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME', '')) - 1)
		+ CHAR(13) + CHAR(10) + CHAR(9) + CHAR(9) + CHAR(9) + CHAR(9) + CHAR(9) + CHAR(9) 
		+ ', SYSTEM_USER, GETDATE(), HOST_NAME()' 
		+ CHAR(13) + CHAR(10) + CHAR(9) + CHAR(9) + CHAR(9) + CHAR(9)
		+ 'FROM DELETED D'
		+ CHAR(13) + CHAR(10) + CHAR(9)
		+ 'END' + CHAR(13) + CHAR(10)
		+ 'GO' + CHAR(13) + CHAR(10)

FROM
(
	SELECT	Table_Name 
			, (select '[' + name + ']' FROM sys.columns C WHERE C.object_id = X.Table_ID AND C.system_type_id NOT IN (34, 35) ORDER BY column_id FOR XML PATH ('') ) AS col_list
	FROM
	(
		SELECT	t.object_id AS Table_ID
				, t.name AS Table_Name
		FROM sys.objects t
			INNER JOIN sys.columns c ON c.object_id = t.object_id
		WHERE type = 'u'
			AND (c.name IN ('EMPLOYEE_ID', 'USER_EMPLOYEE_ID')
				OR (t.name = 'EXM_RuleLogTemplateTable' AND c.name = 'EmployeeID'))
			AND t.name NOT IN ('EXM_CLEARANCE_OLD'
								, 'EXM_Clearance_OLD_A'
								, 'EXM_EMPLOYEE_DELETE_LOG'
								, 'EXM_EMPLOYEE_FEED_100500'
								, 'EXM_PERSONNEL_FIX_001'
								, 'EXM_ProductionStatus'
								, 'EXM_RESPFIT_EXPORT'
								, 'EXMCDF_Start'
								, 'EXMDTK_BusinessRuleBatchLog')
	) X
) t1 
WHERE col_list LIKE '%[~[]RECORD_DELETED_BY][~[]RECORD_DELETED_DATE][~[]RECORD_DELETED_HOST_NAME]%' escape '~'
ORDER BY Table_Name


