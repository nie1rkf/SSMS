SELECT	so.name											AS trigger_name 
		,USER_NAME(so.uid)								AS trigger_owner 
		,s.name											AS table_schema 
		,OBJECT_NAME(parent_obj)						AS table_name 
		,OBJECTPROPERTY(id, 'ExecIsUpdateTrigger')		AS isupdate 
		,OBJECTPROPERTY(id, 'ExecIsDeleteTrigger')		AS isdelete 
		,OBJECTPROPERTY(id, 'ExecIsInsertTrigger')		AS isinsert 
		,OBJECTPROPERTY(id, 'ExecIsAfterTrigger')		AS isafter 
		,OBJECTPROPERTY(id, 'ExecIsInsteadOfTrigger')	AS isinsteadof 
		,OBJECTPROPERTY(id, 'ExecIsTriggerDisabled')	AS [disabled] 
FROM sysobjects so
INNER JOIN sys.tables t ON  t.object_id = so.parent_obj
INNER JOIN sys.schemas s ON s.schema_id = t.schema_id
WHERE so.type = 'TR' 
	AND so.name NOT IN ('TGR_ClearanceUpdateForOnlineClearances'
						, 'ut_EXM_CVisItem_DenyDeleteOfBizRuleData'
						, 'TGR_PersonnelUpdate_RuleScopeOverride'
						, 'trig_InsertDefaultDemographics'
						, 'TR_TC_ALLOWED_MOD'
						, 'TGR_EXMFLWEntityInsert_LogInitialEntityState'
						, 'TGR_EXMFLWEntityStateHistoryAfterInsert_LogBatchStateChanges'
						, 'TGR_ExmSch_Personnel_Insert_New'
						, 'TGR_ExmSch_Personnel_Update_New'
						, 'TGR_HearingInsertID'
						, 'TGR_RespfitInsteadOf'
						, 'TR_I_TASKREL_01'
						)

ORDER BY CASE	WHEN SO.name LIKE '%[~_]DeleteLog' escape '~' THEN 9 
				WHEN SO.name LIKE '%[~_]ModLog' escape '~' THEN 8 
				WHEN SO.name LIKE '%[~_]UpdateLog' escape '~' THEN 8 
				WHEN SO.name LIKE '%[~_]CDF' escape '~' THEN 5 
				WHEN SO.name LIKE '%[~_]ClearanceUpdateForOnlineClearances' escape '~' THEN 12 
				WHEN SO.name LIKE '%[~_]CreateWorkflowEntities' escape '~' THEN 4 
				WHEN SO.name LIKE '%[~_]DenyDeleteOfBizRuleData' escape '~' THEN 99 
				WHEN SO.name LIKE '%[~_]RuleScopeOverride' escape '~' THEN 99 
				ELSE 1 END
		, table_name
		, trigger_name 

