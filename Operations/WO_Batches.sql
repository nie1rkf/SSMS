SELECT	BH.batch_no
		, BH.pack_no
		, BH.workorder_no
		, BH.source_type
		, BH.source
		, CONVERT(VARCHAR(10), NULLIF(BH.first_test_date, '17530101'), 101) AS first_test_date
		, CONVERT(VARCHAR(10), NULLIF(BH.last_test_date, '17530101'), 101) AS last_test_date
		, CONVERT(VARCHAR(10), NULLIF(BH.xm_dpreceived_date, '17530101'), 101) AS XM_dpreceived_date
		, BH.xm_total_participants
		, BH.xm_total_tests
		, BH.xm_keyer
		, BH.xm_keyed
		, CONVERT(VARCHAR(10), NULLIF(BH.xm_keydate, '17530101'), 101) AS xm_keydate
		, BH.xm_proofer
		, BH.xm_proofed
		, CONVERT(VARCHAR(10), NULLIF(BH.xm_proofdate, '17530101'), 101) AS xm_proofdate
		, BH.xm_reviewer
		, CONVERT(VARCHAR(10), NULLIF(BH.xm_reviewdate, '17530101'), 101) AS xm_reviewdate
		, BH.xm_badentries, BH.xm_duplicateentries
		, CONVERT(VARCHAR(10), NULLIF(BH.xm_maildate, '17530101'), 101) AS xm_maildate
		, BH.mmp_total_participants
		, BH.questionnaire_total
		, BH.ecg_total
		, CONVERT(VARCHAR(10), NULLIF(BH.ecg_outdate, '17530101'), 101) AS ecg_outdate
		, BH.ecg_in
		, CONVERT(VARCHAR(10), NULLIF(BH.ecg_indate, '17530101'), 101) AS ecg_indate
		, BH.xray_total
		, BH.xray_ilototal
		, BH.xray_comptotal
		, CONVERT(VARCHAR(10), NULLIF(BH.xray_outdate, '17530101'), 101) AS xray_outdate
		, BH.xray_in
		, CONVERT(VARCHAR(10), NULLIF(BH.xray_indate, '17530101'), 101) AS xray_indate
		, BH.mmp_owner
		, BH.comments
		, BH.modified_by
		, CONVERT(VARCHAR(10), NULLIF(BH.modified_date, '17530101'), 101) AS modified_date
		, BL.customer_no
		, BL.panel_no
		, BL.mdp_qc
		, BL.mdp_mailed
		, CONVERT(VARCHAR(10), NULLIF(PH.received_date, '17530101'), 101) AS received_date
		, BH.xm_markedreview, BH.xm_approved
		, BL.mdp_respclears AS mdp_clearances
		, BL.mdp_respcleared AS mdp_cleared
		, BL.mdp_otherclears
		, BL.mdp_othercleared
		, BH.xm_mailmethod
		, CONVERT(VARCHAR(10), NULLIF(BH.mmp_maildate, '17530101'), 101) AS mdp_maildate
		, BH.mmp_mailmethod
FROM dbo.Examinetics$pack_header PH 
	LEFT OUTER JOIN dbo.Examinetics$batch_header AS BH ON PH.pack_no = BH.pack_no 
	LEFT OUTER JOIN dbo.Examinetics$batch_lines AS BL ON BH.batch_no = BL.batch_no
WHERE BH.workorder_no = @PARM_WO 
	AND BH.cancelled = 0 
	AND (@PARM_Batch IS NULL 
		OR @PARM_Batch = '' 
		OR @PARM_Batch = BH.batch_no)