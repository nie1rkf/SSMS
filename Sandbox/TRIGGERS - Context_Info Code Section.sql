	DECLARE @Cinfo VARBINARY(128)  
		SELECT @Cinfo = Context_Info()  

		IF EXISTS
			(SELECT 1 
				FROM dbo.EXM_TriggerControl
				WHERE code = @Cinfo
					AND SYSTEM_USER = username 
					AND GETDATE() BETWEEN DateCreated and Expires 
					 AND AffectedTriggerType = 'MOD_LOGGING' 
			)
		BEGIN
			PRINT 'Trigger Muted' 
			RETURN  
		END 


				-- AND AffectedTriggerType = 'MOD_LOGGING' 
					-- AND AffectedTriggerType = 'DELETE_LOGGING'
					-- AND AffectedTriggerType = 'CREATE_WORKFLOW'
					-- AND AffectedTriggerType = 'CDF'
