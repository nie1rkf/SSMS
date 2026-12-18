

SELECT	'--'  + Table_Name + '-------------------------------------------------------------------------------------' + char(13) + char(10) 
		+ 'UPDATE dbo.' + X.Table_Name + ' SET RECORD_DELETED_BY = ''TPA\UnKnown'' WHERE RECORD_DELETED_BY IS NULL' + char(13) + char(10) 
		+ 'ALTER TABLE dbo.' + X.Table_Name + ' ALTER COLUMN RECORD_DELETED_BY varchar(20) not null' + char(13) + char(10) + char(13) + char(10) 
		+ 'UPDATE dbo.' + X.Table_Name + ' SET RECORD_DELETED_DATE = ''1/1/1900'' WHERE RECORD_DELETED_DATE IS NULL' + char(13) + char(10) 
		+ 'ALTER TABLE dbo.' + X.Table_Name + ' ALTER COLUMN RECORD_DELETED_DATE datetime not null' + char(13) + char(10) + char(13) + char(10) 
		+ 'UPDATE dbo.' + X.Table_Name + ' SET RECORD_DELETED_HOST_NAME	= ''PRE-EXISTING'' WHERE RECORD_DELETED_HOST_NAME IS NULL' + char(13) + char(10) 
		+ 'ALTER TABLE dbo.' + X.Table_Name + ' ALTER COLUMN RECORD_DELETED_HOST_NAME varchar(50) not null' + char(13) + char(10) 
		+ 'GO' + char(13) + char(10) 

	FROM
	(
		SELECT	name AS Table_Name
				, (select '[' + name + ']' FROM sys.columns C WHERE C.object_id = T.object_id ORDER BY column_id FOR XML PATH ('') ) AS col_list  
		FROM sys.objects t 
		WHERE type = 'u'
	) X
	WHERE col_list LIKE '%[~[]RECORD_DELETED_BY][~[]RECORD_DELETED_DATE][~[]RECORD_DELETED_HOST_NAME]%' escape '~'

	ORDER BY X.Table_Name


