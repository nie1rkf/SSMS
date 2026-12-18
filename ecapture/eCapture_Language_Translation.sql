IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	key2	varchar(100)
	, text2 varchar(max)
)

insert into #TBL_TEMP
values ('Annual_Label', 'Fecha de calibracion anual:')
, ('Audiometer_Label', 'Audiometro:')
, ('AudiometerMM_Label', 'Audiometro Make/Modelo/# De Serie:')
, ('BirthDate_Label', 'Fecha de nacimiento:')
, ('BNSF_ANNUAL_NORMAL', 'El análisis de su examen de audición indica que usted no ha tenido ningún cambio significativo en su audición desde su examen inicial.')
, ('BNSF_ANNUAL_SHIFT', 'Los resultados de su examen de audición indican que es necesaria una evaluación adicional de su audición por parte de nuestros asesores.  Usted debe llamar al Departamento Médico al (888) 634-1011, opción 3, para hablar acerca de la evaluación necesaria.  Usted recibirá los resultados finales después de esta evaluación.')
, ('BNSF_BASELINE_HEARING_LOSS', 'Los resultados de su examen inicial de audición indican que usted tiene algo de pérdida de audición, según criterios reconocidos a nivel nacional.  Puede haber muchas causas de pérdida de audición, algunas de las cuales son tratables médicamente.  Por lo tanto, usted debería buscar el asesoramiento de un audiólogo o médico con respecto a su capacidad auditiva.')
, ('BNSF_BASELINE_NORMAL', 'El análisis de su examen de audición inicial indica que usted no requiere en este momento ningún seguimiento adicional.')
, ('BNSF_HEARING_LOSS', 'N. de Certificación:')
, ('Cert_Label', 'Cambio en la audición en comparación con el examen inicial. Desviación Estándar del Umbral (STS) (2k,3k,4k) - con ajuste por edad:')
, ('Change_With_Label', 'Cambio en la audición en comparación con el examen inicial. Desviación Estándar del Umbral (STS) (2k,3k,4k) - sin ajuste por edad:')
, ('Change_Without_Label', 'Cliente:')
, ('Client_Label', 'Departamento:')
, ('Department_Label', 'Firma del Empleado')
, ('EmpSig_Label', 'He recibido capacitación y me han ajustado los protectores auditivos.  ______ Solo demostración.')
, ('Fitted_Label', 'Sexo:')
, ('Gender_Label', 'Gráfico de los resultados del examen de audición (Audiograma)')
, ('Graph_Label', '(silbidos; pájaros; señales de giro; algunos sonidos de la voz)')
, ('HighPitch_detail_Label', 'Estado de audición para sonidos agudos (3k, 4k, 6k):')
, ('HighPitch_Label', 'Fecha de contratación:')
, ('HireDate_Label', 'ES EXTREMADAMENTE IMPORTANTE QUE USTED SIEMPRE USE PROTECCIÓN AUDITIVA AL EXPONERSE A RUIDOS FUERTES, TANTO DENTRO COMO FUERA DEL TRABAJO.')
, ('Important_Label', 'Trabajo:')
, ('Job_Label', 'Lugar:')
, ('Location_Label', 'Marca:')
, ('Make_Label', 'Modelo:')
, ('Model_Label', 'Nombre:')
, ('Name_Label', 'Resultados de examinar sus oídos con un otoscopio (linterna para los oídos):')
, ('Otoscope_Label', 'Usted debería usar OREJERAS en vez de tapones de oídos hasta que reciba la autorización de su médico. Se recomienda que consulte a su médico si usted actualmente no está recibiendo tratamiento por este problema.')
, ('Otoscopic_Alert', 'He recibido una copia de los resultados de mi examen de audición.')
, ('Received_Label', 'Desviación registrable con ajuste por edad y 25dB min. promedio: (2k,3k,4k)')
, ('Recordable_Label', 'N. de serie:')
, ('Serial_Label', 'Desviación:')
, ('Shift_Label', 'Fecha')
, ('SigDate_Label', '(la mayoría de las voces; la mayoría de los sonidos cotidianos)')
, ('Speech_Detail_Label', 'Estado de audición para el rango de voz (500,1k,2k,3k):')
, ('Speech_Label', 'Los resultados de su examen muestran un cambio desde su examen inicial. Esto se denomina como Desviación Estándar del Umbral. Puede haber muchos motivos para un cambio en la audición, incluyendo: medicamentos, problemas con los exámenes, exposición al ruido mientras no se usa protección auditiva, o problemas de oído tal como cera o infección.')
, ('STS_alert', 'Fecha del examen:')
, ('STS_Good', 'La revisión de su cheque audiencia indica que usted ha tenido ningún cambio significativo en su audiencia desde su examen inicial.')
, ('TestDate_Label', 'Examinador:')
, ('Tester_Label', 'Examinador / N. de Certificación:')
, ('TesterCert_Label', 'INFORME DEL EXAMEN DE AUDICIÓN DEL EMPLEADO')
, ('Title_Label', 'He recibido capacitación acerca de')
, ('Trained_Label', 'He sido entrenado en 1) El efecto del sonido fuerte en mi audicion; 2) El proposito de la prueba audiometrica 3) El proposito de los protectores de la audicion (tapones), Tipos disponibles y como debo cuidarius')
, ('TWA_Label', 'Si tiene preguntas adicionales acerca de su audición, no dude en llamar a la LÍNEA DIRECTA DE INFORMACIÓN SOBRE CONSERVACIÓN DE LA AUDICIÓN, al 1-800-356-3783')
, ('UP_Phone', 'If you have additional questions concerning your hearing, feel free to call the HEARING CONSERVATION INFORMATION HOTLINE at 1-800-356-3783')



SELECT
	  (SELECT Text2 FROM #tbl_temp where key2 = 'Title_label')				 AS Title_label
	, (SELECT Text2 FROM #tbl_temp where key2 = 'Client_label')				 AS Client_label
	, (SELECT Text2 FROM #tbl_temp where key2 = 'Name_label')				 AS Name_label
	, (SELECT Text2 FROM #tbl_temp where key2 = 'Department_label')			 AS Dept_label
	, (SELECT Text2 FROM #tbl_temp where key2 = 'Location_label')			 AS Location_label
	, (SELECT Text2 FROM #tbl_temp where key2 = 'Gender_label')				 AS Gender_label
	, (SELECT Text2 FROM #tbl_temp where key2 = 'Job_label')				 AS Job_label
	, (SELECT Text2 FROM #tbl_temp where key2 = 'TWA_label')				 AS TWA_label
	, (SELECT Text2 FROM #tbl_temp where key2 = 'TestDate_label')			 AS TestDate_label
	, (SELECT Text2 FROM #tbl_temp where key2 = 'BirthDate_label')			 AS Birth_label
	, (SELECT Text2 FROM #tbl_temp where key2 = 'HireDate_label')			 AS Hire_label
	, (SELECT Text2 FROM #tbl_temp where key2 = 'Shift_label')				 AS Shift_label
	, (SELECT Text2 FROM #tbl_temp where key2 = 'Otoscope_label')			 AS Otoscope_label
	, (SELECT Text2 FROM #tbl_temp where key2 = 'HighPitch_label')			 AS HighPitch_label
	, (SELECT Text2 FROM #tbl_temp where key2 = 'HighPitch_detail_label')	 AS HighPitch_detail_label
	, (SELECT Text2 FROM #tbl_temp where key2 = 'Speech_label')				 AS Speech_label
	, (SELECT Text2 FROM #tbl_temp where key2 = 'Speech_detail_label')		 AS Speech_detail_label
	, (SELECT Text2 FROM #tbl_temp where key2 = 'Change_with_label')		 AS Change_with_label
	, (SELECT Text2 FROM #tbl_temp where key2 = 'Change_without_label')		 AS Change_without_label
	, (SELECT Text2 FROM #tbl_temp where key2 = 'Recordable_label')			 AS Recordable_label
	, (SELECT Text2 FROM #tbl_temp where key2 = 'Important_label')			 AS Important_label
	, (SELECT Text2 FROM #tbl_temp where key2 = 'Graph_label')				 AS Graph_label
	, (SELECT Text2 FROM #tbl_temp where key2 = 'Audiometer_label')			 AS Audiometer_label
	, (SELECT Text2 FROM #tbl_temp where key2 = 'AudiometerMM_label')		 AS AudiometerMM_label
	, (SELECT Text2 FROM #tbl_temp where key2 = 'Make_label')				 AS Make_label
	, (SELECT Text2 FROM #tbl_temp where key2 = 'Model_label')				 AS Model_label
	, (SELECT Text2 FROM #tbl_temp where key2 = 'Serial_label')				 AS Serial_label
	, (SELECT Text2 FROM #tbl_temp where key2 = 'Annual_label')				 AS Annual_label
	, (SELECT Text2 FROM #tbl_temp where key2 = 'Tester_label')				 AS Tester_label
	, (SELECT Text2 FROM #tbl_temp where key2 = 'TesterCert_label')			 AS TesterCert_label
	, (SELECT Text2 FROM #tbl_temp where key2 = 'Cert_label')				AS Cert_label
	, (SELECT Text2 FROM #tbl_temp where key2 = 'Trained_label')			AS Trained_label
	, (SELECT Text2 FROM #tbl_temp where key2 = 'Fitted_label')				AS Fitted_label
	, (SELECT Text2 FROM #tbl_temp where key2 = 'Received_label')			AS Received_label
	, (SELECT Text2 FROM #tbl_temp where key2 = 'EmpSig_label')				AS EmpSig_label
	, (SELECT Text2 FROM #tbl_temp where key2 = 'SigDate_label')			AS SigDate_label
	, (SELECT Text2 FROM #tbl_temp where key2 = 'STS_alert'	)				AS STS_alert
	, (SELECT Text2 FROM #tbl_temp where key2 = 'otoscopic_alert')			AS otoscopic_alert
	, (SELECT Text2 FROM #tbl_temp where key2 = 'UP_Phone')					AS UP_Phone
	, (SELECT Text2 FROM #tbl_temp WHERE KEY2 = 'STS_Good')					AS STS_Good
	, (SELECT Text2 FROM #tbl_temp WHERE KEY2 = 'BNSF_ANNUAL_NORMAL')		AS BNSF_ANNUAL_NORMAL
	, (SELECT Text2 FROM #tbl_temp WHERE KEY2 = 'BNSF_ANNUAL_SHIFT')			AS BNSF_ANNUAL_SHIFT
	, (SELECT Text2 FROM #tbl_temp WHERE KEY2 = 'BNSF_BASELINE_NORMAL')		AS BNSF_BASELINE_NORMAL
	, (SELECT Text2 FROM #tbl_temp WHERE KEY2 = 'BNSF_BASELINE_HEARING_LOSS') AS BNSF_BASELINE_HEARING_LOSS
	, (SELECT Text2 FROM #tbl_temp WHERE KEY2 = 'BNSF_HEARING_LOSS')			 AS BNSF_HEARING_LOSS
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
	--, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('BASE', 'RIGHTEAR', NULL, 'spa') AS uf_EXM_LanguageTranslation_29) AS Right_label
	--, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('BASE', 'LEFTEAR', NULL, 'spa') AS uf_EXM_LanguageTranslation_28) AS Left_label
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
	--, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('BASE', 'RIGHTEAR', NULL, 'eng') AS uf_EXM_LanguageTranslation_29) AS Right_label
	--, (SELECT Text2 FROM datapipe_prod.dbo.uf_EXM_LanguageTranslation('BASE', 'LEFTEAR', NULL, 'eng') AS uf_EXM_LanguageTranslation_28) AS Left_label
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