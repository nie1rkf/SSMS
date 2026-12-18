declare @PARM_LANGUAGE varchar(20)
set @PARM_LANGUAGE = 'spa'

SELECT
(SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Title_label', 'spa') AS uf_EXM_LanguageTranslation_41) AS Title_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Client_label', 'spa') AS uf_EXM_LanguageTranslation_40) AS Client_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Name_label', 'spa') AS uf_EXM_LanguageTranslation_39) AS Name_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Department_Label', 'spa') AS uf_EXM_LanguageTranslation_38) AS Dept_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Location_label', 'spa') AS uf_EXM_LanguageTranslation_37) AS Location_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Gender_label', 'spa') AS uf_EXM_LanguageTranslation_36) AS Gender_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Job_label', 'spa') AS uf_EXM_LanguageTranslation_35) AS Job_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'TWA_label', 'spa') AS uf_EXM_LanguageTranslation_34) AS TWA_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'TestDate_label', 'spa') AS uf_EXM_LanguageTranslation_33) AS TestDate_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'BirthDate_Label', 'spa') AS uf_EXM_LanguageTranslation_32) AS Birth_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'HireDate_Label', 'spa') AS uf_EXM_LanguageTranslation_31) AS Hire_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Shift_label', 'spa') AS uf_EXM_LanguageTranslation_30) AS Shift_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('BASE', 'RIGHTEAR', NULL, 'spa') AS uf_EXM_LanguageTranslation_29) AS Right_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('BASE', 'LEFTEAR', NULL, 'spa') AS uf_EXM_LanguageTranslation_28) AS Left_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Otoscope_label', 'spa') AS uf_EXM_LanguageTranslation_27) AS Otoscope_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'HighPitch_label', 'spa') AS uf_EXM_LanguageTranslation_26) AS HighPitch_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'HighPitch_detail_label', 'spa') AS uf_EXM_LanguageTranslation_25) AS HighPitch_detail_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Speech_label', 'spa') AS uf_EXM_LanguageTranslation_24) AS Speech_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Speech_detail_label', 'spa') AS uf_EXM_LanguageTranslation_23) AS Speech_detail_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Change_with_label', 'spa') AS uf_EXM_LanguageTranslation_22) AS Change_with_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Change_without_label', 'spa') AS uf_EXM_LanguageTranslation_21) AS Change_without_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Recordable_label', 'spa') AS uf_EXM_LanguageTranslation_20) AS Recordable_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Important_label', 'spa') AS uf_EXM_LanguageTranslation_19) AS Important_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Graph_label', 'spa') AS uf_EXM_LanguageTranslation_18) AS Graph_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Audiometer_label', 'spa') AS uf_EXM_LanguageTranslation_17) AS Audiometer_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'AudiometerMM_label', 'spa') AS uf_EXM_LanguageTranslation_16) AS AudiometerMM_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Make_label', 'spa') AS uf_EXM_LanguageTranslation_15) AS Make_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Model_label', 'spa') AS uf_EXM_LanguageTranslation_14) AS Model_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Serial_label', 'spa') AS uf_EXM_LanguageTranslation_13) AS Serial_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Annual_label', 'spa') AS uf_EXM_LanguageTranslation_12) AS Annual_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Tester_label', 'spa') AS uf_EXM_LanguageTranslation_11) AS Tester_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'TesterCert_label', 'spa') AS uf_EXM_LanguageTranslation_10) AS TesterCert_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Cert_label', 'spa') AS uf_EXM_LanguageTranslation_9) AS Cert_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Trained_label', 'spa') AS uf_EXM_LanguageTranslation_8) AS Trained_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Fitted_label', 'spa') AS uf_EXM_LanguageTranslation_7) AS Fitted_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Received_label', 'spa') AS uf_EXM_LanguageTranslation_6) AS Received_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'EmpSig_label', 'spa') AS uf_EXM_LanguageTranslation_5) AS EmpSig_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'SigDate_label', 'spa') AS uf_EXM_LanguageTranslation_4) AS SigDate_label
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'STS_alert', 'spa') AS uf_EXM_LanguageTranslation_3) AS STS_alert
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'otoscopic_alert', 'spa') AS uf_EXM_LanguageTranslation_2) AS otoscopic_alert
	, (SELECT Text2 FROM dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'UP_Phone', 'spa') AS uf_EXM_LanguageTranslation_1) AS UP_Phone
	, (SELECT Text2 FROM dbo.LANGUAGE_TRANSLATION WHERE TableName = 'SSRS_REPORT' AND KEY1 =  'AU0010' AND KEY2 = 'STS_Good' AND LanguageID = 'spa') AS STS_Good
	, (SELECT Text2 FROM dbo.LANGUAGE_TRANSLATION WHERE TableName = 'SSRS_REPORT' AND KEY1 =  'AU0010' AND KEY2 = 'BNSF_ANNUAL_NORMAL' AND LanguageID = 'spa') AS BNSF_ANNUAL_NORMAL
	, (SELECT Text2 FROM dbo.LANGUAGE_TRANSLATION WHERE TableName = 'SSRS_REPORT' AND KEY1 =  'AU0010' AND KEY2 = 'BNSF_ANNUAL_SHIFT' AND LanguageID = 'spa') AS BNSF_ANNUAL_SHIFT
	, (SELECT Text2 FROM dbo.LANGUAGE_TRANSLATION WHERE TableName = 'SSRS_REPORT' AND KEY1 =  'AU0010' AND KEY2 = 'BNSF_BASELINE_NORMAL' AND LanguageID = 'spa') AS BNSF_BASELINE_NORMAL
	, (SELECT Text2 FROM dbo.LANGUAGE_TRANSLATION WHERE TableName = 'SSRS_REPORT' AND KEY1 =  'AU0010' AND KEY2 = 'BNSF_BASELINE_HEARING_LOSS' AND LanguageID = 'spa') AS BNSF_BASELINE_HEARING_LOSS
	, (SELECT Text2 FROM dbo.LANGUAGE_TRANSLATION WHERE TableName = 'SSRS_REPORT' AND KEY1 =  'AU0010' AND KEY2 = 'BNSF_HEARING_LOSS' AND LanguageID = 'spa') AS BNSF_HEARING_LOSS
union all
SELECT
	  (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Title_label', 'spa') AS uf_EXM_LanguageTranslation_41) AS Title_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Client_label', 'spa') AS uf_EXM_LanguageTranslation_40) AS Client_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Name_label', 'spa') AS uf_EXM_LanguageTranslation_39) AS Name_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Department_Label', 'spa') AS uf_EXM_LanguageTranslation_38) AS Dept_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Location_label', 'spa') AS uf_EXM_LanguageTranslation_37) AS Location_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Gender_label', 'spa') AS uf_EXM_LanguageTranslation_36) AS Gender_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Job_label', 'spa') AS uf_EXM_LanguageTranslation_35) AS Job_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'TWA_label', 'spa') AS uf_EXM_LanguageTranslation_34) AS TWA_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'TestDate_label', 'spa') AS uf_EXM_LanguageTranslation_33) AS TestDate_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'BirthDate_Label', 'spa') AS uf_EXM_LanguageTranslation_32) AS Birth_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'HireDate_Label', 'spa') AS uf_EXM_LanguageTranslation_31) AS Hire_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Shift_label', 'spa') AS uf_EXM_LanguageTranslation_30) AS Shift_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('BASE', 'RIGHTEAR', NULL, 'spa') AS uf_EXM_LanguageTranslation_29) AS Right_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('BASE', 'LEFTEAR', NULL, 'spa') AS uf_EXM_LanguageTranslation_28) AS Left_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Otoscope_label', 'spa') AS uf_EXM_LanguageTranslation_27) AS Otoscope_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'HighPitch_label', 'spa') AS uf_EXM_LanguageTranslation_26) AS HighPitch_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'HighPitch_detail_label', 'spa') AS uf_EXM_LanguageTranslation_25) AS HighPitch_detail_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Speech_label', 'spa') AS uf_EXM_LanguageTranslation_24) AS Speech_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Speech_detail_label', 'spa') AS uf_EXM_LanguageTranslation_23) AS Speech_detail_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Change_with_label', 'spa') AS uf_EXM_LanguageTranslation_22) AS Change_with_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Change_without_label', 'spa') AS uf_EXM_LanguageTranslation_21) AS Change_without_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Recordable_label', 'spa') AS uf_EXM_LanguageTranslation_20) AS Recordable_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Important_label', 'spa') AS uf_EXM_LanguageTranslation_19) AS Important_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Graph_label', 'spa') AS uf_EXM_LanguageTranslation_18) AS Graph_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Audiometer_label', 'spa') AS uf_EXM_LanguageTranslation_17) AS Audiometer_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'AudiometerMM_label', 'spa') AS uf_EXM_LanguageTranslation_16) AS AudiometerMM_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Make_label', 'spa') AS uf_EXM_LanguageTranslation_15) AS Make_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Model_label', 'spa') AS uf_EXM_LanguageTranslation_14) AS Model_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Serial_label', 'spa') AS uf_EXM_LanguageTranslation_13) AS Serial_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Annual_label', 'spa') AS uf_EXM_LanguageTranslation_12) AS Annual_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Tester_label', 'spa') AS uf_EXM_LanguageTranslation_11) AS Tester_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'TesterCert_label', 'spa') AS uf_EXM_LanguageTranslation_10) AS TesterCert_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Cert_label', 'spa') AS uf_EXM_LanguageTranslation_9) AS Cert_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Trained_label', 'spa') AS uf_EXM_LanguageTranslation_8) AS Trained_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Fitted_label', 'spa') AS uf_EXM_LanguageTranslation_7) AS Fitted_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Received_label', 'spa') AS uf_EXM_LanguageTranslation_6) AS Received_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'EmpSig_label', 'spa') AS uf_EXM_LanguageTranslation_5) AS EmpSig_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'SigDate_label', 'spa') AS uf_EXM_LanguageTranslation_4) AS SigDate_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'STS_alert', 'spa') AS uf_EXM_LanguageTranslation_3) AS STS_alert
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'otoscopic_alert', 'spa') AS uf_EXM_LanguageTranslation_2) AS otoscopic_alert
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'UP_Phone', 'spa') AS uf_EXM_LanguageTranslation_1) AS UP_Phone
	, (SELECT Text2 FROM datapipe_prod.dbo.EXM_LanguageTranslations WHERE Table_Name = 'SSRS_REPORT' AND KEY1 =  'AU0010' AND KEY2 = 'STS_Good' AND Language_ID = 'spa') AS STS_Good
	, (SELECT Text2 FROM datapipe_prod.dbo.EXM_LanguageTranslations WHERE Table_Name = 'SSRS_REPORT' AND KEY1 =  'AU0010' AND KEY2 = 'BNSF_ANNUAL_NORMAL' AND Language_ID = 'spa') AS BNSF_ANNUAL_NORMAL
	, (SELECT Text2 FROM datapipe_prod.dbo.EXM_LanguageTranslations WHERE Table_Name = 'SSRS_REPORT' AND KEY1 =  'AU0010' AND KEY2 = 'BNSF_ANNUAL_SHIFT' AND Language_ID = 'spa') AS BNSF_ANNUAL_SHIFT
	, (SELECT Text2 FROM datapipe_prod.dbo.EXM_LanguageTranslations WHERE Table_Name = 'SSRS_REPORT' AND KEY1 =  'AU0010' AND KEY2 = 'BNSF_BASELINE_NORMAL' AND Language_ID = 'spa') AS BNSF_BASELINE_NORMAL
	, (SELECT Text2 FROM datapipe_prod.dbo.EXM_LanguageTranslations WHERE Table_Name = 'SSRS_REPORT' AND KEY1 =  'AU0010' AND KEY2 = 'BNSF_BASELINE_HEARING_LOSS' AND Language_ID = 'spa') AS BNSF_BASELINE_HEARING_LOSS
	, (SELECT Text2 FROM datapipe_prod.dbo.EXM_LanguageTranslations WHERE Table_Name = 'SSRS_REPORT' AND KEY1 =  'AU0010' AND KEY2 = 'BNSF_HEARING_LOSS' AND Language_ID = 'spa') AS BNSF_HEARING_LOSS
UNION ALL
SELECT
	  (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Title_label', 'eng') AS uf_EXM_LanguageTranslation_41) AS Title_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Client_label', 'eng') AS uf_EXM_LanguageTranslation_40) AS Client_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Name_label', 'eng') AS uf_EXM_LanguageTranslation_39) AS Name_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Department_Label', 'eng') AS uf_EXM_LanguageTranslation_38) AS Dept_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Location_label', 'eng') AS uf_EXM_LanguageTranslation_37) AS Location_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Gender_label', 'eng') AS uf_EXM_LanguageTranslation_36) AS Gender_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Job_label', 'eng') AS uf_EXM_LanguageTranslation_35) AS Job_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'TWA_label', 'eng') AS uf_EXM_LanguageTranslation_34) AS TWA_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'TestDate_label', 'eng') AS uf_EXM_LanguageTranslation_33) AS TestDate_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'BirthDate_label', 'eng') AS uf_EXM_LanguageTranslation_32) AS Birth_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'HireDate_label', 'eng') AS uf_EXM_LanguageTranslation_31) AS Hire_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Shift_label', 'eng') AS uf_EXM_LanguageTranslation_30) AS Shift_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('BASE', 'RIGHTEAR', NULL, 'eng') AS uf_EXM_LanguageTranslation_29) AS Right_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('BASE', 'LEFTEAR', NULL, 'eng') AS uf_EXM_LanguageTranslation_28) AS Left_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Otoscope_label', 'eng') AS uf_EXM_LanguageTranslation_27) AS Otoscope_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'HighPitch_label', 'eng') AS uf_EXM_LanguageTranslation_26) AS HighPitch_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'HighPitch_detail_label', 'eng') AS uf_EXM_LanguageTranslation_25) AS HighPitch_detail_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Speech_label', 'eng') AS uf_EXM_LanguageTranslation_24) AS Speech_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Speech_detail_label', 'eng') AS uf_EXM_LanguageTranslation_23) AS Speech_detail_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Change_with_label', 'eng') AS uf_EXM_LanguageTranslation_22) AS Change_with_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Change_without_label', 'eng') AS uf_EXM_LanguageTranslation_21) AS Change_without_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Recordable_label', 'eng') AS uf_EXM_LanguageTranslation_20) AS Recordable_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Important_label', 'eng') AS uf_EXM_LanguageTranslation_19) AS Important_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Graph_label', 'eng') AS uf_EXM_LanguageTranslation_18) AS Graph_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Audiometer_label', 'eng') AS uf_EXM_LanguageTranslation_17) AS Audiometer_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'AudiometerMM_label', 'eng') AS uf_EXM_LanguageTranslation_16) AS AudiometerMM_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Make_label', 'eng') AS uf_EXM_LanguageTranslation_15) AS Make_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Model_label', 'eng') AS uf_EXM_LanguageTranslation_14) AS Model_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Serial_label', 'eng') AS uf_EXM_LanguageTranslation_13) AS Serial_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Annual_label', 'eng') AS uf_EXM_LanguageTranslation_12) AS Annual_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Tester_label', 'eng') AS uf_EXM_LanguageTranslation_11) AS Tester_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'TesterCert_label', 'eng') AS uf_EXM_LanguageTranslation_10) AS TesterCert_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Cert_label', 'eng') AS uf_EXM_LanguageTranslation_9) AS Cert_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Trained_label', 'eng') AS uf_EXM_LanguageTranslation_8) AS Trained_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Fitted_label', 'eng') AS uf_EXM_LanguageTranslation_7) AS Fitted_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'Received_label', 'eng') AS uf_EXM_LanguageTranslation_6) AS Received_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'EmpSig_label', 'eng') AS uf_EXM_LanguageTranslation_5) AS EmpSig_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'SigDate_label', 'eng') AS uf_EXM_LanguageTranslation_4) AS SigDate_label
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'STS_alert', 'eng') AS uf_EXM_LanguageTranslation_3) AS STS_alert
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'otoscopic_alert', 'eng') AS uf_EXM_LanguageTranslation_2) AS otoscopic_alert
	, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('SSRS_REPORT', 'AU0010', 'UP_Phone', 'eng') AS uf_EXM_LanguageTranslation_1) AS UP_Phone
	, (SELECT Text2 FROM datapipe_prod.dbo.EXM_LanguageTranslations WHERE Table_Name = 'SSRS_REPORT' AND KEY1 =  'AU0010' AND KEY2 = 'STS_Good' AND Language_ID = 'eng') AS STS_Good
	, (SELECT Text2 FROM datapipe_prod.dbo.EXM_LanguageTranslations WHERE Table_Name = 'SSRS_REPORT' AND KEY1 =  'AU0010' AND KEY2 = 'BNSF_ANNUAL_NORMAL' AND Language_ID = 'eng') AS BNSF_ANNUAL_NORMAL
	, (SELECT Text2 FROM datapipe_prod.dbo.EXM_LanguageTranslations WHERE Table_Name = 'SSRS_REPORT' AND KEY1 =  'AU0010' AND KEY2 = 'BNSF_ANNUAL_SHIFT' AND Language_ID = 'eng') AS BNSF_ANNUAL_SHIFT
	, (SELECT Text2 FROM datapipe_prod.dbo.EXM_LanguageTranslations WHERE Table_Name = 'SSRS_REPORT' AND KEY1 =  'AU0010' AND KEY2 = 'BNSF_BASELINE_NORMAL' AND Language_ID = 'eng') AS BNSF_BASELINE_NORMAL
	, (SELECT Text2 FROM datapipe_prod.dbo.EXM_LanguageTranslations WHERE Table_Name = 'SSRS_REPORT' AND KEY1 =  'AU0010' AND KEY2 = 'BNSF_BASELINE_HEARING_LOSS' AND Language_ID = 'eng') AS BNSF_BASELINE_HEARING_LOSS
	, (SELECT Text2 FROM datapipe_prod.dbo.EXM_LanguageTranslations WHERE Table_Name = 'SSRS_REPORT' AND KEY1 =  'AU0010' AND KEY2 = 'BNSF_HEARING_LOSS' AND Language_ID = 'eng') AS BNSF_HEARING_LOSS



/*
select 'DataPipe' AS DB
		, Table_Name
		, Language_ID
		, Key1
		, Key2
		, Text2
from datapipe_prod.dbo.EXM_LanguageTranslations T
where Table_Name = 'SSRS_REPORT'
	and Key1 = 'AU0010'
	AND Language_ID = 'SPA'
	--and Key2 = 'Shift_label'
-- order by Key2

	
--select 'eCapture' AS DB
--		, TableName
--		, LanguageID
--		, Key1
--		, Key2
--		, Text2
--from dbo.LANGUAGE_TRANSLATION T
--where TableName = 'SSRS_REPORT'
--	and Key1 = 'AU0010'
--	AND LanguageID = 'SPA'
--order by Key2
*/

--select 'DataPipe' AS DB
--		, Table_Name
--		, Language_ID
--		, Key1
--		, Key2
--		, Text2
--from datapipe_prod.dbo.EXM_LanguageTranslations T
--where Table_Name = 'SSRS_REPORT'
--	and Key1 = 'AU0010'
--	AND Language_ID = 'SPA'

--update t
--set t.Text2 = 'La revisión de su prueba de audición indica que no ha tenido cambios significativos en su audición desde su examen inicial.'
--from datapipe_prod.dbo.EXM_LanguageTranslations T
--where Table_Name = 'SSRS_REPORT'
--	and Key1 = 'AU0010'
--	AND Language_ID = 'SPA'
--	and Key2 = 'sts_good'

--select * from dbo.CLIENT_DATA