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
		+ 'AND GETDATE() BETWEEN datecreated AND expires' + CHAR(13) + CHAR(10) + CHAR(9) + CHAR(9) + CHAR(9)+ CHAR(9)
		+ 'AND AffectedTriggerType = ''DELETE_LOGGING''' + CHAR(13) + CHAR(10) + CHAR(9) + CHAR(9) + CHAR(9)
		+ ')' + CHAR(13) + CHAR(10) + CHAR(9) + CHAR(9) + CHAR(9)
		+ 'BEGIN'  + CHAR(13) + CHAR(10) + CHAR(9) + CHAR(9) + CHAR(9) + CHAR(9)
		+ 'PRINT ''Trigger Muted''' + CHAR(13) + CHAR(10) + CHAR(9) + CHAR(9) + CHAR(9)
		+ 'RETURN'  + CHAR(13) + CHAR(10) + CHAR(9) + CHAR(9) + CHAR(9)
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
	SELECT	Trigger_Name
			, Table_Name 
			, (select '[' + name + ']' FROM sys.columns C WHERE C.object_id = X.Table_ID AND C.system_type_id NOT IN (34, 35) ORDER BY column_id FOR XML PATH ('') ) AS Col_List
	FROM
	(
		SELECT	DISTINCT so.name	AS Trigger_Name 
				, t.object_id		AS Table_ID
				, t.name			AS Table_Name
		FROM sysobjects so
			INNER JOIN sys.tables t ON t.object_id  = so.parent_obj
			INNER JOIN sys.columns c ON c.object_id = t.object_id
		WHERE so.type = 'TR' 
				AND so.name LIKE '%DeleteLog'
	) X
) T1 
ORDER BY Table_Name
