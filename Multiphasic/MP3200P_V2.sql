DECLARE @PARM_INTERNALID	VARCHAR(25)
DECLARE @PARM_TESTDATETIME	DATETIME
DECLARE @PARM_USAGE			VARCHAR(25)
DECLARE @PARM_LANGUAGE		VARCHAR(5)
DECLARE @PARM_RUN			INT

SET @PARM_INTERNALID	= '14598978' -- Level D
SET @PARM_TESTDATETIME	= '2025-06-16 21:00:22.000'
SET @PARM_INTERNALID	= '19218423' -- Level C
SET @PARM_TESTDATETIME	= '2025-10-21 18:58:00.000'
SET @PARM_INTERNALID	= '1548365' -- Level B
SET @PARM_TESTDATETIME	= '2025-09-04 23:30:00.000'
--SET @PARM_INTERNALID	= '19296578' -- Level A
--SET @PARM_TESTDATETIME	= '2025-06-16 00:39:02.000'
SET @PARM_USAGE			= 'EMPLOYEE'
--SET @PARM_USAGE			= 'EMPLOYER'
SET @PARM_LANGUAGE		= 'eng'
SET @PARM_RUN			= 1


--select * from dbo.PERSONNEL where ORG2_ID = '100692' and SECOND_ID = '106495'
	--select * from EXM_Clearance where ORG2_ID = '100692' AND YEAR(Test_Date) = 2021

IF @PARM_RUN > 0
BEGIN

DECLARE @PAM_INTERNALID	VARCHAR(25)
SET @PAM_INTERNALID = @PARM_INTERNALID

DECLARE @PARM_CLIENTID						VARCHAR(12)
DECLARE @PARM_FACILTIYID					VARCHAR(12)
DECLARE @PARM_EVENTID						VARCHAR(25)
DECLARE @PARM_BATCHID						VARCHAR(20)
DECLARE @PARM_Regagency						VARCHAR(20)
DECLARE @PARM_State							VARCHAR(30)
DECLARE @PARM_Country						VARCHAR(10)
DECLARE @PARM_FNL_NAME						VARCHAR(120)
DECLARE @PARM_ClearanceLevel				INT
DECLARE @PARM_Highest_ClearanceLevel		INT
DECLARE @PARM_Highest_Category_Precedence	INT
DECLARE @PARM_MedicalReviewFindings			INT
DECLARE @PARM_PHONE_NUMBER					VARCHAR(20)
DECLARE	@PARM_Special_Processing_Code		INT
DECLARE @PARM_Medical_Review_Completed		INT
DECLARE	@VAR_p1								VARCHAR(MAX)
DECLARE	@VAR_p1a							VARCHAR(MAX)
DECLARE @VAR_p2								VARCHAR(MAX)
DECLARE @VAR_p3								VARCHAR(MAX)
DECLARE @VAR_p4								VARCHAR(MAX)
DECLARE @VAR_p5								VARCHAR(MAX)
DECLARE @VAR_p6								VARCHAR(MAX)
DECLARE @VAR_p7								VARCHAR(MAX)
DECLARE @VAR_p7a							VARCHAR(MAX)
DECLARE @VAR_p8								VARCHAR(MAX)
DECLARE @VAR_p8a							VARCHAR(MAX)
DECLARE @VAR_p9								VARCHAR(MAX)
DECLARE @VAR_p10							VARCHAR(MAX)
DECLARE @VAR_p11							VARCHAR(MAX)
DECLARE @VAR_p12							VARCHAR(MAX)
DECLARE @DrDate	DATETIME

SET @DrDate = '4/1/2024'

IF @PARM_EVENTID IS NULL
BEGIN
	SET @PARM_BATCHID = (SELECT TOP 1 BATCH_ID FROM dbo.EXM_Clearance WHERE EMPLOYEE_ID = @PAM_INTERNALID AND REVIEW_CATEGORY_ID = 2 ORDER BY TEST_DATE + TEST_TIME DESC)
	SET @PARM_EVENTID = (SELECT COALESCE(WO_No, 'B' + BATCH_ID) FROM dbo.BATCH WHERE BATCH_ID = @PARM_BATCHID)
END

SET @PARM_CLIENTID		= (SELECT ORG2_ID FROM dbo.PERSONNEL WHERE EMPLOYEE_ID = @PAM_INTERNALID)

SET @PARM_FACILTIYID	= (SELECT ORG9_ID FROM dbo.PERSONNEL WHERE EMPLOYEE_ID = @PAM_INTERNALID)

SET @PARM_Regagency		= (	SELECT COALESCE(O.REGULATORY_AGENCY, 'OSHA')
							FROM dbo.PERSONNEL P
								INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = P.ORG9_ID
							WHERE P.EMPLOYEE_ID = @PAM_INTERNALID)

SET @PARM_State			= (	SELECT C.County
							FROM dbo.PERSONNEL P
								INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer C ON C.No_ = P.ORG9_ID COLLATE SQL_Latin1_General_CP1_CI_AS
							WHERE P.EMPLOYEE_ID = @PAM_INTERNALID)

SET @PARM_Country		= ( SELECT C.[Country_Region Code] --C.[Country_Region Code]
							FROM dbo.PERSONNEL P
								INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer C ON C.No_ = P.ORG9_ID COLLATE SQL_Latin1_General_CP1_CI_AS
							WHERE P.EMPLOYEE_ID = @PAM_INTERNALID)

SET @PARM_FNL_NAME		= (SELECT FIRST_NAME + ' ' + LAST_NAME + COALESCE(' ' + NICKNAME, '') FROM dbo.PERSONNEL WHERE EMPLOYEE_ID = @PAM_INTERNALID)

SET @PARM_ClearanceLevel				= (	SELECT TOP 1 LEVEL_ID 
											FROM dbo.EXM_Clearance 
											WHERE EMPLOYEE_ID = @PAM_INTERNALID 
												AND TEST_DATE + TEST_TIME = @PARM_TESTDATETIME 
												AND REVIEW_CATEGORY_ID = 2
											ORDER BY TEST_DATE + TEST_TIME DESC)

SET @PARM_Highest_ClearanceLevel		= (	SELECT TOP 1 CL.Level_ID
											FROM dbo.EXM_Clearance C
												INNER JOIN dbo.EXM_ClearanceProtocolLevels CP ON CP.Protocol_ID = C.Protocol_ID
												INNER JOIN dbo.EXM_ClearanceLevels CL ON CL.Level_ID = CP.Level_ID
											WHERE EMPLOYEE_ID = @PAM_INTERNALID 
												AND TEST_DATE + TEST_TIME = @PARM_TESTDATETIME
												AND C.REVIEW_CATEGORY_ID = 2
											ORDER BY Category_Precedence)

SET @PARM_Highest_Category_Precedence	= (	SELECT TOP 1 Target_Minimum_Level_ID
											FROM dbo.EXM_Clearance
											WHERE EMPLOYEE_ID = @PAM_INTERNALID 
												AND TEST_DATE + TEST_TIME = @PARM_TESTDATETIME
												AND REVIEW_CATEGORY_ID = 2
											ORDER BY TEST_DATE + TEST_TIME DESC)

SET @PARM_MedicalReviewFindings			= (	SELECT	COALESCE(COUNT(Finding_ID), 0)
											FROM	dbo.EXM_MedicalReviewFindings
											WHERE	Employee_ID = @PAM_INTERNALID
												AND Test_Date + Test_Time = @PARM_TESTDATETIME
												AND Review_Category_ID = 2
												AND Clearance_Not_Reached = 0)

SET @PARM_PHONE_NUMBER					= '(913) 323-2441'

SET @PARM_Special_Processing_Code		= (	SELECT COALESCE(Special_Processing_Code, 0)
											FROM dbo.EXM_Clearance
											WHERE EMPLOYEE_ID = @PAM_INTERNALID 
												AND TEST_DATE + TEST_TIME = @PARM_TESTDATETIME
												AND REVIEW_CATEGORY_ID = 2
												AND Status <> 'COMPL')

SET @PARM_Medical_Review_Completed		= (	SELECT COALESCE(Medical_Review_Completed, 0)
											FROM dbo.EXM_Clearance
											WHERE EMPLOYEE_ID = @PAM_INTERNALID 
												AND TEST_DATE + TEST_TIME = @PARM_TESTDATETIME
												AND REVIEW_CATEGORY_ID = 2)
--============================================================================================================================================================
--	@PARM_Special_Processing_Code IN (1, 2) AND @PARM_Medical_Review_Completed = 0
--============================================================================================================================================================
IF @PARM_Special_Processing_Code IN (1, 2) AND @PARM_Medical_Review_Completed = 0
BEGIN
-- ====================================================================================================================================================
-- Paragraph 1, Explain the program and regulatory agency
	IF @PARM_LANGUAGE = 'eng'
	BEGIN
		SET @VAR_p1 =
			CASE WHEN @PARM_USAGE = 'EMPLOYEE'
				THEN 'You have successfully submitted your Respiratory Protection Questionnaire'
				ELSE 'The following individual has successfully submitted their Respiratory Protection Questionnaire'
			END
			+
			CASE WHEN @PARM_Country = 'CAN'																	THEN ' as recommended by CSA Z94.4-11 Selection, Use, and Care of Respirators, Annex E Health Surveillance.'
					WHEN @PARM_Regagency = 'OSHA' AND @PARM_State <> 'CA' AND @PARM_FACILTIYID <> '156414'	THEN ' as required by the Occupational Safety & Health Administration under 29CFR1910.134.'
					WHEN @PARM_FACILTIYID = '156414'														THEN ' as required by the Cal OSHA Title 8: Section 3409.' -- Separate OSHA statement for NOR CAL-W SACRAMENTO CA
					WHEN @PARM_Regagency = 'CAL_OSHA' OR @PARM_State = 'CA'									THEN ' as required by the Occupational Safety & Health Administration under 29CFR1910.134 and the California Code of Regulations Title 8 §5141.1 and 5144.'
					WHEN @PARM_Regagency = 'FRA'															THEN '.'
					WHEN @PARM_Regagency = 'MSHA'															THEN ' as recommended by the Mine Safety & Health Administration.'
			END
	END
	IF @PARM_LANGUAGE = 'spa'
	BEGIN
		SET @VAR_p1 = 
			CASE WHEN @PARM_USAGE = 'EMPLOYEE'
				THEN 'Usted ha participado recientemente en el Programa de Evaluación Médica para Uso de Respirador,'
				ELSE 'El siguiente individuo participó en el Programa de Evaluación Médica para Uso de Respirador participado recientemente en el Programa de Evaluación Médica para Uso de Respirador,'
			END
			+
			CASE WHEN @PARM_Country = 'CAN'																	THEN ' según lo recomendado por la CSA Z94.4-11 Selección, uso y cuidado de respiradores, Anexo E de Vigilancia de la Salud.'
					WHEN @PARM_Regagency = 'OSHA' AND @PARM_State <> 'CA' AND @PARM_FACILTIYID <> '156414'	THEN ' como lo requiere la Ley de Seguridad y Salud Ocupacional 29CFR1910.134.'
					WHEN @PARM_FACILTIYID = '156414'														THEN ' como es requerido por la Cal OSHA Título 8: Sección 3409.'	-- Separate OSHA statement for NOR CAL-W SACRAMENTO CA
					WHEN @PARM_Regagency = 'CAL_OSHA' OR @PARM_State = 'CA'									THEN ' como lo requiere la Ley de Seguridad y Salud Ocupacional 29CFR1910.134 y la Norma de Protección Respiratoria CAL / OSHA, Título 8, CCR 5144.'
					WHEN @PARM_Regagency = 'FRA'															THEN '.'
					WHEN @PARM_Regagency = 'MSHA'															THEN ' según lo recomendado por el Mine Safety & Health Administration.'
			END

	END
-- ====================================================================================================================================================
-- Paragraph 2, lead-in to result of clearance
	IF @PARM_LANGUAGE = 'eng'
	BEGIN
		SET @VAR_p2 = 'Based on this Questionnaire Evaluation, '
						+ CASE	WHEN @PARM_USAGE = 'EMPLOYEE' 
								THEN ' you are cleared to be Respirator Fit Tested on the following types of respirators:'	
								ELSE ' this individual has been cleared to wear the following types of respirators:' END
	END
	IF @PARM_LANGUAGE = 'spa'
	BEGIN
		SET @VAR_p2 = 'Basado en esta Evaluación del Cuestionario, '
						+ CASE	WHEN @PARM_USAGE = 'EMPLOYEE' 
								THEN ' usted está autorizado para ser Respirator Fit Probado en los siguientes tipos de respiradores:'	
								ELSE ' este individuo ha sido autorizado a usar los siguientes tipos de respiradores:' END
	END
-- ====================================================================================================================================================
-- Paragraph 3, LIST of valid respirators
	IF @PARM_LANGUAGE = 'eng'
	BEGIN
		SET @VAR_p3 = '- Disposable particulate filter mask'			+ CHAR(13) + CHAR(10)
						+ '- Half-face negative pressure respirator'	+ CHAR(13) + CHAR(10)
						+ '- Full-face negative pressure respirator'	+ CHAR(13) + CHAR(10)
						+ '- Powered air purifying respirators (PAPR)'	+ CHAR(13) + CHAR(10)
						+ '- SCBA for escape use only'					+ CHAR(13) + CHAR(10)
						+ '- Supplied Air (Airline)'					+ CHAR(13) + CHAR(10)
						+ '- Positive Pressure respirator' 

	END
	IF @PARM_LANGUAGE = 'spa'
	BEGIN
		SET @VAR_p3 = '- Máscara de filtro de partículas desechable'				+ CHAR(13) + CHAR(10)
						+ '- Respirador de media cara de presión negativa'			+ CHAR(13) + CHAR(10)
						+ '- Respirador de presión negativa de cara completa'		+ CHAR(13) + CHAR(10)
						+ '- Respiradores purificadores de aire motorizado (PAPR)'	+ CHAR(13) + CHAR(10)
						+ '- SCBA para el escape solo uso'							+ CHAR(13) + CHAR(10)
						+ '- Suministro de aire (aerolínea)'						+ CHAR(13) + CHAR(10)
						+ '- Respirador de presión positiva' 
	END
-- ====================================================================================================================================================
-- Paragraph 5, After a physical examination language 
	IF @PARM_LANGUAGE = 'eng'
	BEGIN
		SET @VAR_p5 = CASE	WHEN @PARM_USAGE = 'EMPLOYEE' 
							THEN 'After a physical examination you will be considered for a higher level of Medical Clearance if necessary.'
							ELSE 'After a physical examination, the individual will be considered for a higher level of Medical Clearance if necessary.'
							END
	END
	IF @PARM_LANGUAGE = 'spa'
	BEGIN
		SET @VAR_p5 = CASE	WHEN @PARM_USAGE = 'EMPLOYEE' 
							THEN 'Después de un examen físico usted será considerado para un nivel más alto de Liquidación Médica si es necesario.'
							ELSE 'Después de un examen físico, el individuo será considerado para un nivel más alto de Liquidación Médica si es necesario.'
							END
	END
-- ====================================================================================================================================================
-- Paragraph 7, After a physical examination additional language 
	IF @PARM_LANGUAGE = 'eng'
	BEGIN
		IF @PARM_Special_Processing_Code = 1
		BEGIN
			SET @VAR_p7 = CASE	WHEN @PARM_USAGE = 'EMPLOYEE' 
								THEN 'This is a preliminary clearance and does not replace your current Medical Clearance on file.'
								ELSE 'This is a preliminary clearance and does not replace the individual current Medical Clearance on file.'
								END
		END
		IF @PARM_Special_Processing_Code = 2
		BEGIN
			SET @VAR_p7 = CASE	WHEN @PARM_USAGE = 'EMPLOYEE' 
								THEN 'You may continue to wear the same respirators that you have used up to now. A final Clearance letter will be issued after your Examinetics examination has occurred.'
								ELSE 'The individual may continue to wear the same respirators as before until a final clearance letter is received.'
								END
		END
	END
	IF @PARM_LANGUAGE = 'spa'
	BEGIN
		IF @PARM_Special_Processing_Code = 1
		BEGIN
			SET @VAR_p7 = CASE	WHEN @PARM_USAGE = 'EMPLOYEE' 
								THEN 'Esta es una autorización preliminar y no reemplaza su Liquidación Médica actual en el archivo.'
								ELSE 'Esta es una autorización preliminar y no reemplaza a la Liquidación médica individual actual en el archivo.'
								END
		END
		IF @PARM_Special_Processing_Code = 2
		BEGIN
			SET @VAR_p7 = CASE	WHEN @PARM_USAGE = 'EMPLOYEE' 
								THEN 'Puede continuar usando los mismos respiradores que ha usado hasta ahora. Se emitirá una carta de aprobación final después de que se haya realizado su examen de Examinetics.'
								ELSE 'El individuo puede continuar usando los mismos respiradores que antes hasta que se reciba una carta de aprobación final.'
								END
		END
	END

-- ====================================================================================================================================================
-- Paragraph 9, Final Information Provided and How to Contact Us for Follow Up
	IF @PARM_LANGUAGE = 'eng'
	BEGIN
		SET @VAR_p9 = CASE	WHEN @PARM_USAGE = 'EMPLOYEE' 
							THEN 'A copy of your clearance status for respirator use has been provided to your employer.  '
								+ 'The specific brand(s)/model(s) of respirator(s) to be worn will be determined by your employer.  '
								+ 'If you have any questions about what to do next please contact your supervisor.  '
								+ 'If you have any questions about your clearance results, call the Medical Review Nurse at ' + @PARM_PHONE_NUMBER
							ELSE 'This recommendation has been mailed to the above individual, '
								+ 'along with an explanation that the specific brand(s)/model(s) of respirators(s) to be worn are determined by the employer.'
								+ 'We recommend renewal of medical clearance to wear any respirator, except SCBA, at least every three years.'
							END
		SET @VAR_p11= 'Thank you for participating in the Medical Evaluation for Respirator Use Program.'
	END
	IF @PARM_LANGUAGE = 'spa'
	BEGIN
		SET @VAR_p9 = CASE	WHEN @PARM_USAGE = 'EMPLOYEE' 
							THEN 'Se le ha proporcionado una copia de su estado de autorización para el uso del respirador a su empleador.  '
								+ 'La marca o modelos específicos de los respiradores que se usarán serán determinados por su empleador.  '
								+ 'Si tiene alguna pregunta sobre qué hacer a continuación, comuníquese con su supervisor.  '
								+ 'Si tiene alguna pregunta sobre los resultados de su autorización, llame a la enfermera de revisión médica al ' + @PARM_PHONE_NUMBER
							ELSE 'Esta recomendación ha sido enviada por correo a la persona mencionada, '
								+ 'Junto con una explicación de que la marca o modelos específicos de los respiradores que se deben usar son determinados por el empleador.  '
								+ CASE @PARM_ClearanceLevel
										WHEN 4 THEN '  Recomendamos la renovación anual de la autorización médica para utilizar un SCBA.'
										WHEN 5 THEN '  Recomendamos renovar la autorización médica para usar cualquier respirador, excepto SCBA, al menos cada tres años.'
										WHEN 6 THEN '  Recomendamos renovar la autorización médica para usar cualquier respirador, excepto SCBA, al menos cada tres años.' END
							END
		SET @VAR_p11= 'Gracias por participar en el Programa de Evaluación Médica para el Uso de Respiradores.'
	END
END
ELSE



--============================================================================================================================================================
--	@PARM_Special_Processing_Code IS NULL
--============================================================================================================================================================
BEGIN
-- ===================================================================
-- Paragraph 1, Explain the program and regulatory agency
	IF @PARM_LANGUAGE = 'eng'
	BEGIN
		IF @PARM_CLIENTID <> '102457'	-- Exclude BSNF
		BEGIN
			IF @PARM_ClearanceLevel IN (4,5,6,97,98,99,100)
			BEGIN
				SET @VAR_p1 = CASE WHEN @PARM_USAGE = 'EMPLOYEE' THEN ''
									-- EMPLOYER
									ELSE 'The following individual has participated in the Medical Evaluation for Respirator Clearance Use program' 
										+ CASE WHEN @PARM_Country = 'CAN'																THEN ' as recommended by CSA Z94.4-11 Selection, Use, and Care of Respirators, Annex E Health Surveillance.'
												WHEN @PARM_Regagency = 'OSHA' AND @PARM_State <> 'CA' AND @PARM_FACILTIYID <> '156414'	THEN ' as required by the Occupational Safety & Health Administration under 29CFR1910.134.'
												WHEN @PARM_FACILTIYID = '156414'														THEN ' as required by the Cal OSHA Title 8: Section 3409.' -- Separate OSHA statement for NOR CAL-W SACRAMENTO CA
												WHEN @PARM_Regagency = 'CAL_OSHA' OR @PARM_State = 'CA'									THEN ' as required by the Occupational Safety & Health Administration under 29CFR1910.134 and the California Code of Regulations Title 8 §5141.1 and 5144.'
												WHEN @PARM_Regagency = 'FRA'															THEN '.'
												WHEN @PARM_Regagency = 'MSHA'															THEN ' as recommended by the Mine Safety & Health Administration.' END END
			END
		END
		IF @PARM_CLIENTID = '102457'	-- Custom BNSF text
		BEGIN
			SET @VAR_p1 = 
				CASE WHEN @PARM_ClearanceLevel IN (4,5,97,98,99)
					THEN 'Thank you for completing the OSHA Respirator Medical Questionnaire which is part of the respirator-use medical clearance process.'
					ELSE 'Thank you for participating in the BNSF Respirator-Use Clearance Process.'
				END
		END
	END

	IF @PARM_LANGUAGE = 'spa'
	BEGIN
		IF @PARM_CLIENTID <> '102457'	-- Exclude BSNF
		BEGIN
			IF @PARM_ClearanceLevel IN (4,5,6,97,98,99,100)
			BEGIN
				SET @VAR_p1 = CASE WHEN @PARM_USAGE = 'EMPLOYEE' THEN ''
									-- EMPLOYER
									ELSE 'El siguiente individuo ha participado en el programa de Evaluación Médica para el Uso del Espacio de Respiración'
										+ CASE	WHEN @PARM_Country = 'CAN'																	THEN ' según lo recomendado por la CSA Z94.4-11 Selección, uso y cuidado de respiradores, Anexo E de Vigilancia de la Salud.'
												 WHEN (@PARM_Regagency = 'OSHA' AND @PARM_State <> 'CA') AND @PARM_FACILTIYID <> '156414'	THEN ' como lo requiere la Ley de Seguridad y Salud Ocupacional 29CFR1910.134.'
												 WHEN @PARM_FACILTIYID = '156414'															THEN ' como es requerido por la Cal OSHA Título 8: Sección 3409.'	-- Separate OSHA statement for NOR CAL-W SACRAMENTO CA
												 WHEN @PARM_Regagency = 'CAL_OSHA' OR @PARM_State = 'CA' OR @PARM_CLIENTID = '163397'		THEN ' según lo requerido por la Ley de Seguridad y Salud Ocupacional bajo 29CFR1910.134 y el Código de Regulaciones de California Título 8 §5141.1 y 5144.'
												 WHEN @PARM_Regagency = 'FRA'																THEN '.'
												 WHEN @PARM_Regagency = 'MSHA'																THEN ' según lo recomendado por el Mine Safety & Health Administration.' END END
			END
		END
		IF @PARM_CLIENTID = '102457'	-- Custom BNSF text
		BEGIN
			SET @VAR_p1 = 
				CASE WHEN @PARM_ClearanceLevel IN (4,5,97,98,99)
					THEN 'Gracias por completar el cuestionario médico OSHA respirador que es parte del proceso de autorización médica respirador uso ti.'
					ELSE 'Gracias por participar en el proceso de uso de respirador Liquidación BNSF usted.'
				END
		END
	END
-- ===================================================================
-- Paragraph 2, lead-in to result of clearance
	IF @PARM_LANGUAGE = 'eng'
	BEGIN
		IF @PARM_CLIENTID <> '102457'	-- Exclude BSNF
		BEGIN
			IF @PARM_ClearanceLevel IN (4,5,6,97,98,99,100)
				SET @VAR_p2 = CASE	WHEN @PARM_USAGE = 'EMPLOYEE'
									THEN 'Based on this Medical Evaluation'
										+ CASE	WHEN @PARM_MedicalReviewFindings > 0 THEN ', and follow-up review by Examinetics,' ELSE ',' END
										 + ' you are cleared to wear the following types of respirators:'
									-- EMPLOYER
									ELSE 'Based on this Medical Evaluation of the questionnaire responses'
										+ CASE	WHEN @PARM_MedicalReviewFindings > 0 THEN ', and follow-up review by Examinetics,' ELSE ',' END
										+ ' this individual has been cleared to wear the following types of respirators:' END
			ELSE
				SET @VAR_p2 = 'Based on this Medical Evaluation'
								+ CASE	WHEN @PARM_MedicalReviewFindings > 0 THEN ', and follow-up review by Examinetics:' ELSE ':' END
		END
		IF @PARM_CLIENTID = '102457'	-- Custom BNSF text
		BEGIN
			IF @PARM_ClearanceLevel IN (4,5,97,98,99)
				SET @VAR_p2 = 'Based on a review of this questionnaire, no medical reasons for disallowing your using a respirator were noted.'
			ELSE
				SET @VAR_p2 = 'It has been determined that it would be unsafe for you to wear a half-faced or full-faced negative pressure respirator.'
		END
	END
	-------------------------------------------------------------------------------------------------------------------------------------------------------
	IF @PARM_LANGUAGE = 'spa'
	BEGIN
		IF @PARM_CLIENTID <> '102457'	-- Exclude BSNF
		BEGIN
			IF @PARM_ClearanceLevel IN (4,5,6,97,98,99,100)
				SET @VAR_p2 = CASE	WHEN @PARM_USAGE = 'EMPLOYEE'
									THEN 'Basado en esta Evaluación Médica'
										+ CASE	WHEN @PARM_MedicalReviewFindings > 0 THEN ', y revisión de seguimiento por parte de Examinetics,' ELSE ',' END
										 + ' Está autorizado a usar los siguientes tipos de respiradores:'
									-- EMPLOYER
									ELSE 'Con base en esta evaluación médica de las respuestas del cuestionario'
										+ CASE	WHEN @PARM_MedicalReviewFindings > 0 THEN ', y revisión de seguimiento por parte de Examinetics,' ELSE ',' END
										+ ' A esta persona se le ha autorizado a usar los siguientes tipos de respiradores.:' END
			ELSE
				SET @VAR_p2 = 'Basado en esta Evaluación Médica'
					+ CASE	WHEN @PARM_MedicalReviewFindings > 0 THEN ', y revisión de seguimiento por parte de Examinetics:' ELSE ':' END
		END
		IF @PARM_CLIENTID = '102457'	-- Custom BNSF text
		BEGIN
			IF @PARM_ClearanceLevel IN (4,5,97,98,99)
				SET @VAR_p2 = 'Con base en una revisión de este cuestionario, no se observaron razones médicas para no permitirle usar un respirador.'
			ELSE
				SET @VAR_p2 = 'Se ha determinado que no sería seguro para usted usar un respirador de presión negativa de media cara o de cara completa..'
		END
	END

-- ====================================================================================================================================================
-- Paragraph 3, LIST of valid respirators
	IF @PARM_LANGUAGE = 'eng'
	BEGIN
		IF @PARM_CLIENTID <> '102457'	-- Exclude BSNF
		BEGIN
			SET @VAR_p3 = 
				CASE @PARM_ClearanceLevel
					WHEN 4 THEN	  '- Particulate filtering facepiece respirators (disposable dust mask)'	+ CHAR(13) + CHAR(10)
								+ '- Powered air purifying respirators (PAPR)'	+ CHAR(13) + CHAR(10)
								+ '- Half face elastomeric respirators'			+ CHAR(13) + CHAR(10)
								+ '- Supplied air respirators'					+ CHAR(13) + CHAR(10)
								+ '- Full face elastomeric respirators'			+ CHAR(13) + CHAR(10)
								+ '- Self-contained breathing apparatus (SCBA)'
					WHEN 5 THEN  '- Particulate filtering facepiece respirators (disposable dust mask)'	+ CHAR(13) + CHAR(10)
								+ '- Powered air purifying respirators (PAPR)'	+ CHAR(13) + CHAR(10)
								+ '- Half face elastomeric respirators'			+ CHAR(13) + CHAR(10)
								+ '- Supplied air respirators'					+ CHAR(13) + CHAR(10)
								+ '- Full face elastomeric respirators'
					WHEN 6 THEN '- Particulate filtering facepiece respirators (disposable dust mask)'	+ CHAR(13) + CHAR(10)
								+ '- Powered air purifying respirators (PAPR)'
					WHEN 7 THEN 
						CASE WHEN @PARM_USAGE = 'EMPLOYEE' THEN 'Further personal medical evaluation is required before you can be given a medical clearance to wear any type of respirator.'
								+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) 
							-- FAIRMOUNT SANTROL (110595) does not want their employees call Examinetics Review Nurse - 9/8/2014
								+ CASE WHEN @PARM_CLIENTID <> '110595' THEN 'Please contact an Examinetics Medical Review Nurse at ' + @PARM_PHONE_NUMBER + ', M-F, 7a-5p Central Time.' ELSE '' END  
							 ELSE 'Requires further personal medical evaluation before you can be given a medical clearance to wear any type of respirator.'
								+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) 
							-- FAIRMOUNT SANTROL (110595) does not want their employees call Examinetics Review Nurse - 9/8/2014
								+ CASE WHEN @PARM_CLIENTID <> '110595' THEN 'Your employee must contact an Examinetics Medical Review Nurse at ' + @PARM_PHONE_NUMBER + ', M-F, 7a-5p Central Time.' ELSE '' END
						END
					WHEN 97 THEN	  '- Particulate filtering facepiece respirators (disposable dust mask)'	+ CHAR(13) + CHAR(10)
								+ '- Powered air purifying respirators (PAPR)'	+ CHAR(13) + CHAR(10)
								+ '- Half face elastomeric respirators'			+ CHAR(13) + CHAR(10)
								+ '- Supplied air respirators'					+ CHAR(13) + CHAR(10)
								+ '- Full face elastomeric respirators'			+ CHAR(13) + CHAR(10)
								+ '- Self-contained breathing apparatus (SCBA)'
					WHEN 98 THEN  '- Particulate filtering facepiece respirators (disposable dust mask)'	+ CHAR(13) + CHAR(10)
								+ '- Powered air purifying respirators (PAPR)'	+ CHAR(13) + CHAR(10)
								+ '- Half face elastomeric respirators'			+ CHAR(13) + CHAR(10)
								+ '- Supplied air respirators'					+ CHAR(13) + CHAR(10)
								+ '- Full face elastomeric respirators'
					WHEN 99 THEN  '- Particulate filtering facepiece respirators (disposable dust mask)'	+ CHAR(13) + CHAR(10)
								+ '- Powered air purifying respirators (PAPR)'	+ CHAR(13) + CHAR(10)
								+ '- Half face elastomeric respirators'
					WHEN 100 THEN '- Particulate filtering facepiece respirators (disposable dust mask)'	+ CHAR(13) + CHAR(10)
								+ '- Powered air purifying respirators (PAPR)'
					WHEN 101 THEN 
						CASE WHEN @PARM_USAGE = 'EMPLOYEE' THEN 'Further personal medical evaluation is required before you can be given a medical clearance to wear any type of respirator.'
								+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) 
							-- FAIRMOUNT SANTROL (110595) does not want their employees call Examinetics Review Nurse - 9/8/2014
								+ CASE WHEN @PARM_CLIENTID <> '110595' THEN 'Please contact an Examinetics Medical Review Nurse at ' + @PARM_PHONE_NUMBER + ', M-F, 7a-5p Central Time.' ELSE '' END  
							 ELSE 'Requires further personal medical evaluation before you can be given a medical clearance to wear any type of respirator.'
								+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) 
							-- FAIRMOUNT SANTROL (110595) does not want their employees call Examinetics Review Nurse - 9/8/2014
								+ CASE WHEN @PARM_CLIENTID <> '110595' THEN 'Your employee must contact an Examinetics Medical Review Nurse at ' + @PARM_PHONE_NUMBER + ', M-F, 7a-5p Central Time.' ELSE '' END
						END
					ELSE 
						CASE WHEN @PARM_USAGE = 'EMPLOYEE' THEN 'Further personal medical history evaluation is required before you can be given a medical clearance to wear any type of respirator.'
								+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) 
							-- FAIRMOUNT SANTROL (110595) does not want their employees call Examinetics Review Nurse - 9/8/2014
								+ CASE WHEN @PARM_CLIENTID <> '110595' THEN 'Please contact an Examinetics Medical Review Nurse at ' + @PARM_PHONE_NUMBER + ', M-F, 7a-5p Central Time.' ELSE '' END
							 ELSE 'Requires further personal medical evaluation before you can be given a medical clearance to wear any type of respirator.'
								+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) 
							-- FAIRMOUNT SANTROL (110595) does not want their employees call Examinetics Review Nurse - 9/8/2014
								+ CASE WHEN @PARM_CLIENTID <> '110595' THEN 'Your employee must contact an Examinetics Medical Review Nurse at ' + @PARM_PHONE_NUMBER + ', M-F, 7a-5p Central Time.' ELSE '' END
						END
					END
		END
		ELSE
		IF @PARM_CLIENTID = '102457'	-- Custom BNSF text
		BEGIN
			SET @VAR_p3 =
				CASE WHEN @PARM_ClearanceLevel IN (4,5,97,98,99)
					THEN '> Half-face negative pressure respirator' + CHAR(13) + CHAR(10)
							+ '> Full-face negative pressure respirator'
					ELSE 'You are not currently medically cleared to wear such a respirator.'
					END
		END
	END
	-------------------------------------------------------------------------------------------------------------------------------------------------------
	IF @PARM_LANGUAGE = 'spa'
	BEGIN
		IF @PARM_CLIENTID <> '102457'	-- Exclude BSNF
		BEGIN
			SET @VAR_p3 = 
				CASE @PARM_ClearanceLevel
					WHEN 4 THEN	  '- Respiradores con máscara facial con filtro de partículas (máscara antipolvo desechable)'	+ CHAR(13) + CHAR(10)
								+ '- Respiradores purificadores de aire motorizados (PAPR)'	+ CHAR(13) + CHAR(10)
								+ '- Respiradores elastoméricos de media cara'				+ CHAR(13) + CHAR(10)
								+ '- Respiradores de aire suministrado'						+ CHAR(13) + CHAR(10)
								+ '- Respiradores elastoméricos de cara completa'			+ CHAR(13) + CHAR(10)
								+ '- Equipo de respiración autónomo (SCBA)'
					WHEN 5 THEN  '- Respiradores con máscara facial con filtro de partículas (máscara antipolvo desechable)'	+ CHAR(13) + CHAR(10)
								+ '- Respiradores purificadores de aire motorizados (PAPR)'	+ CHAR(13) + CHAR(10)
								+ '- Respiradores elastoméricos de media cara'				+ CHAR(13) + CHAR(10)
								+ '- Respiradores de aire suministrado'						+ CHAR(13) + CHAR(10)
								+ '- Respiradores elastoméricos de cara completa'
					WHEN 6 THEN   '- Respiradores con máscara facial con filtro de partículas (máscara antipolvo desechable)'	+ CHAR(13) + CHAR(10)
								+ '- Respiradores purificadores de aire motorizados (PAPR)'
					WHEN 7 THEN 
						CASE WHEN @PARM_USAGE = 'EMPLOYEE' THEN 'Se requiere más evaluación médica personal antes de que se puede dar una autorización médica para usar cualquier tipo de respirador.'
								+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) 
							-- FAIRMOUNT SANTROL (110595) does not want their employees call Examinetics Review Nurse - 9/8/2014
								+ CASE WHEN @PARM_CLIENTID <> '110595' THEN 'Comuníquese con una enfermera de revisión médica de Examinetics al ' + @PARM_PHONE_NUMBER + ', M-F, 7a-5p hora central.' ELSE '' END
							ELSE 'Requiere una evaluación médica más personal antes de que se puede dar una autorización médica para usar cualquier tipo de respirador.'
								+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) 
							-- FAIRMOUNT SANTROL (110595) does not want their employees call Examinetics Review Nurse - 9/8/2014
								+ CASE WHEN @PARM_CLIENTID <> '110595' THEN 'Su empleado debe comunicarse con una enfermera de revisión médica de Examinetics al ' + @PARM_PHONE_NUMBER + 'M-F, 7a-5p hora central.' ELSE '' END
						END
					WHEN 97 THEN  '- Respiradores con máscara facial con filtro de partículas (máscara antipolvo desechable)'	+ CHAR(13) + CHAR(10)
								+ '- Respiradores purificadores de aire motorizados (PAPR)'	+ CHAR(13) + CHAR(10)
								+ '- Respiradores elastoméricos de media cara'				+ CHAR(13) + CHAR(10)
								+ '- Respiradores de aire suministrado'						+ CHAR(13) + CHAR(10)
								+ '- Respiradores elastoméricos de cara completa'			+ CHAR(13) + CHAR(10)
								+ '- Equipo de respiración autónomo (SCBA)'
					WHEN 98 THEN  '- Respiradores con máscara facial con filtro de partículas (máscara antipolvo desechable)'	+ CHAR(13) + CHAR(10)
								+ '- Respiradores purificadores de aire motorizados (PAPR)'	+ CHAR(13) + CHAR(10)
								+ '- Respiradores elastoméricos de media cara'				+ CHAR(13) + CHAR(10)
								+ '- Respiradores de aire suministrado'						+ CHAR(13) + CHAR(10)
								+ '- Respiradores elastoméricos de cara completa'
					WHEN 99 THEN  '- Respiradores con máscara facial con filtro de partículas (máscara antipolvo desechable)'	+ CHAR(13) + CHAR(10)
								+ '- Respiradores purificadores de aire motorizados (PAPR)'	+ CHAR(13) + CHAR(10)
								+ '- Respiradores elastoméricos de media cara'
					WHEN 100 THEN   '- Respiradores con máscara facial con filtro de partículas (máscara antipolvo desechable)'	+ CHAR(13) + CHAR(10)
								+ '- Respiradores purificadores de aire motorizados (PAPR)'
					WHEN 101 THEN 
						CASE WHEN @PARM_USAGE = 'EMPLOYEE' THEN 'Se requiere más evaluación médica personal antes de que se puede dar una autorización médica para usar cualquier tipo de respirador.'
								+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) 
							-- FAIRMOUNT SANTROL (110595) does not want their employees call Examinetics Review Nurse - 9/8/2014
								+ CASE WHEN @PARM_CLIENTID <> '110595' THEN 'Comuníquese con una enfermera de revisión médica de Examinetics al ' + @PARM_PHONE_NUMBER + ', M-F, 7a-5p hora central.' ELSE '' END
							ELSE 'Requiere una evaluación médica más personal antes de que se puede dar una autorización médica para usar cualquier tipo de respirador.'
								+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) 
							-- FAIRMOUNT SANTROL (110595) does not want their employees call Examinetics Review Nurse - 9/8/2014
								+ CASE WHEN @PARM_CLIENTID <> '110595' THEN 'Su empleado debe comunicarse con una enfermera de revisión médica de Examinetics al ' + @PARM_PHONE_NUMBER + 'M-F, 7a-5p hora central.' ELSE '' END
						END
					ELSE 
						CASE WHEN @PARM_USAGE = 'EMPLOYEE' THEN 'Se requiere más evaluación historial médico personal antes de que se puede dar una autorización médica para usar cualquier tipo de respirador.'
								+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) 
							-- FAIRMOUNT SANTROL (110595) does not want their employees call Examinetics Review Nurse - 9/8/2014
								+ CASE WHEN @PARM_CLIENTID <> '110595' THEN 'Comuníquese con una enfermera de revisión médica de Examinetics al ' + @PARM_PHONE_NUMBER + 'M-F, 7a-5p hora central.' ELSE '' END
							ELSE 'Requiere una evaluación médica más personal antes de que se puede dar una autorización médica para usar cualquier tipo de respirador.'
								+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) 
							-- FAIRMOUNT SANTROL (110595) does not want their employees call Examinetics Review Nurse - 9/8/2014
								+ CASE WHEN @PARM_CLIENTID <> '110595' THEN 'Tenga su contacto de los empleados a una enfermera de Examinetics Revisión Médica en ' + @PARM_PHONE_NUMBER + '.' ELSE '' END
						END
					END
		END
		ELSE
		IF @PARM_CLIENTID = '102457' -- Custom BNSF text
		BEGIN
			SET @VAR_p3 = 
				CASE WHEN @PARM_ClearanceLevel IN (4,5,97,98,99)
					THEN '> Respirador de media cara de presión negativa' + CHAR(13) + CHAR(10)
						 + '> Respirador de presión negativa de cara completa'
					ELSE 'Usted no está actualmente alta médica para usar un respirador tal.'
				END
		END
	END

-- ====================================================================================================================================================
-- Paragraph 4, LIST of restrictions
	IF @PARM_LANGUAGE = 'eng'
	BEGIN
		IF @PARM_CLIENTID <> '102457'	-- Exclude BSNF
		BEGIN
			SET @VAR_p4 = 
				CASE @PARM_ClearanceLevel
						WHEN 4 THEN 'The following restrictions apply: None'
						WHEN 5 THEN 'The following restrictions apply: Not approved for SCBA'
						WHEN 6 THEN 'The following restrictions apply: Not approved for half face elastomeric respirators, supplied air respirators, full face elastomeric respirators, or self contained breathing apparatus (SCBA)'
						WHEN 97 THEN 'The following restrictions apply: None'
						WHEN 98 THEN 'The following restrictions apply: Not approved for SCBA'
						WHEN 99 THEN 'The following restrictions apply: Not approved for SCBA'
						WHEN 100 THEN 'The following restrictions apply: Not approved for half face elastomeric respirators, supplied air respirators, full face elastomeric respirators, or self contained breathing apparatus (SCBA)'
						ELSE ''
					END
		END
	END
	-------------------------------------------------------------------------------------------------------------------------------------------------------
	IF @PARM_LANGUAGE = 'spa'
	BEGIN
		IF @PARM_CLIENTID <> '102457'	-- Exclude BSNF
		BEGIN
			SET @VAR_p4 = 
				CASE @PARM_ClearanceLevel
						WHEN 4 THEN 'Aplican las siguientes restricciones: Ninguno'
						WHEN 5 THEN 'Aplican las siguientes restricciones: No aprobado para SCBA'
						WHEN 6 THEN 'Aplican las siguientes restricciones: No aprobado para respiradores elastoméricos de media cara, respiradores de aire suministrado, respiradores elastoméricos de cara completa o equipos de respiración autónomos (SCBA)'
						WHEN 97 THEN 'Aplican las siguientes restricciones: Ninguno'
						WHEN 98 THEN 'Aplican las siguientes restricciones: No aprobado para SCBA'
						WHEN 99 THEN 'Aplican las siguientes restricciones: No aprobado para SCBA'
						WHEN 100 THEN 'Aplican las siguientes restricciones: No aprobado para respiradores elastoméricos de media cara, respiradores de aire suministrado, respiradores elastoméricos de cara completa o equipos de respiración autónomos (SCBA)'
						ELSE ''
					END
		END
	END

-- ====================================================================================================================================================
-- Paragraph 5, LIST of reasons for restrictions  
	DECLARE @PARM_reason		VARCHAR(MAX)
	DECLARE	@PARM_reasoncount	INT

	IF @PARM_USAGE = 'EMPLOYEE'
	BEGIN
		IF @PARM_ClearanceLevel > @PARM_Highest_Category_Precedence AND @PARM_CLIENTID <> '102457'	-- Exclude BSNF
		BEGIN
			SET @VAR_p5 = ''
				DECLARE CURS_REASONS CURSOR FOR
					SELECT	DISTINCT CASE @PARM_USAGE WHEN 'EMPLOYEE' THEN COALESCE(CR.Rule_Text, CR.Title) ELSE CR.Rule_Text END AS REASON_TEXT
					FROM	dbo.EXM_MedicalReviewIssues MRI 
							INNER JOIN dbo.EXM_ClearanceRules CR ON CR.Rule_ID = MRI.Type_ID
					WHERE	MRI.Employee_ID = @PAM_INTERNALID
							AND MRI.Test_Date + Test_Time = @PARM_TESTDATETIME
							AND MRI.Review_Category_ID = 2
							AND MRI.Clearance_Effective_Level_Flag = 1
				OPEN CURS_REASONS
				WHILE (@@FETCH_STATUS <> -1) OR (@PARM_reason IS NULL)
				BEGIN
					SET @PARM_reasoncount = COALESCE(@PARM_reasoncount, 0)
					FETCH NEXT
					FROM CURS_REASONS
					INTO @PARM_reason
					SET @PARM_reason = COALESCE(@PARM_reason, '')
					IF (@@FETCH_STATUS <> -1) AND (@PARM_reason <> '')
					BEGIN
						SET @VAR_p5 = @VAR_p5 + '   - ' + @PARM_reason + CHAR(13) + CHAR(10)
						SET @PARM_reasoncount = @PARM_reasoncount + 1
					END
				END
				CLOSE CURS_REASONS
				DEALLOCATE CURS_REASONS
			
				IF @PARM_LANGUAGE = 'eng'
				BEGIN
					IF (LEN(@VAR_p5) > 2)
						SET @VAR_p5 = LEFT(@VAR_p5, LEN(@VAR_p5) -2)
						SET @VAR_p5 = CASE WHEN @PARM_reasoncount > 1 THEN 'These restrictions resulted from:' ELSE 'This restriction resulted from:' END + CHAR(13) + CHAR(10) + @VAR_p5
				END
		-------------------------------------------------------------------------------------------------------------------------------------------------------
				IF @PARM_LANGUAGE = 'spa'
				BEGIN
					IF (LEN(@VAR_p5) > 2)
						SET @VAR_p5 = LEFT(@VAR_p5, LEN(@VAR_p5) -2)
						SET @VAR_p5 = CASE WHEN @PARM_reasoncount > 1 THEN 'Estas restricciones el resultado de:' ELSE 'Esta restricción el resultado de:' END + CHAR(13) + CHAR(10) + @VAR_p5
				END
		END
	END
	ELSE
	BEGIN
		IF @PARM_LANGUAGE = 'eng'
		BEGIN
			SET @VAR_p5 = 'These restrictions resulted from the review of the questionnaire that was submitted along with any other available data.'
		END
		IF @PARM_LANGUAGE = 'spa'
		BEGIN
			SET @VAR_p5 = 'Estas restricciones resultaron de la revisión del cuestionario que se presentó junto con otros datos disponibles.'
		END
	END

-- ====================================================================================================================================================
-- Paragraph 6, Contact Us for Improved Clearance
	DECLARE	@PARM_notreached	INT

	IF COALESCE(@PARM_notreached, 0) > 0 AND @PARM_CLIENTID <> '102457'	-- Exclude BSNF
	BEGIN
		SET @PARM_notreached =	(	SELECT	TOP (1)	Clearance_Not_Reached
									FROM dbo.EXM_MedicalReviewFindings
									WHERE Employee_ID = @PAM_INTERNALID
										AND Test_Date + Test_Time = @PARM_TESTDATETIME
										AND Review_Category_ID = 2
										AND Reviewer_Role = 2)
		IF @PARM_LANGUAGE = 'eng'
		BEGIN
			IF @PARM_USAGE = 'EMPLOYEE'
				SET @VAR_p6 = 'We have made several attempts to contact you to discuss the reasons for these restriction(s).  We may be able to remove/reduce these restriction(s) if you contact us.  we can be reached at ' + @PARM_PHONE_NUMBER + '.'
			ELSE -- EMPLOYER
				SET @VAR_p6 = 'The restriction(s) might be modified upon speaking with our nurse, or by having the employee review his/her findings with an appropriate physician or other licensed health care professional.'
		END
	-------------------------------------------------------------------------------------------------------------------------------------------------------
		IF @PARM_LANGUAGE = 'spa'
		BEGIN
			IF @PARM_USAGE = 'EMPLOYEE'
				SET @VAR_p6 = 'Hemos hecho varios intentos para ponerse en contacto con usted para discutir las razones de estas restricciones(s).  Podemos ser capaces de eliminar / reducir estas restricciones (s) si se comunica con nosotros. Podemos ser alcanzados en ' + @PARM_PHONE_NUMBER + '.'
			ELSE -- EMPLOYER
				SET @VAR_p6 = 'Las restricciones se pueden modificar después de hablar con nuestra enfermera o si el empleado revisa sus hallazgos con un médico apropiado u otro profesional de la salud autorizado.'
		END
	END

-- ====================================================================================================================================================
-- Paragraph 7 & 8, Reminders about Re-evaluation
	IF @PARM_LANGUAGE = 'eng'
	BEGIN
		IF @PARM_CLIENTID <> '102457'	-- Exclude BSNF
		BEGIN
			IF @PARM_USAGE = 'EMPLOYEE'
			BEGIN
				SET @VAR_p7 =	''
				SET @VAR_p8 =	'Immediate re-evaluation of your ability to wear a respirator must occur if:' 
				SET @VAR_p8a =	  '- You report any signs or symptoms that might affect your ability to wear a respirator.' + CHAR(13) + CHAR(10) 
								+ '- A change in workplace conditions resulting in a substantial increase in physical demands.' + CHAR(13) + CHAR(10) 
								+ '- The respiratory protection program, including fit testing & program evaluation, indicates a need.' + CHAR(13) + CHAR(10) 
								+ '- Your supervisor or the respirator program administrator recommends re-evaluation.'
			END
			ELSE
			BEGIN -- EMPLOYER
				IF @PARM_ClearanceLevel IN (5, 6,98,99,100)
				BEGIN
					SET @VAR_p7 = 'Your employee has been advised that if they need a higher level of clearance than what has been provided, '
								+ 'they should call our Medical Review Nurses at ' + @PARM_PHONE_NUMBER + ', M-F, 7a-5p Central Time, to answer a few more'
								+ ' questions to be considered for an upgrade'
								+ CHAR(10) + CHAR(10)
				END
				ELSE
				BEGIN
					SET @VAR_p7 = ''
				END
				SET @VAR_p7 =  @VAR_p7
							+ 'Should your employee need a higher level of clearance than what has been provided by questionnaire alone, '
							+ 'OSHA gives the employer the option of sending this employee for a respirator physical exam performed by a qualified licensed healthcare provider. '
							+ 'Should you so desire, we would be happy to facilitate this for you. Simply reach out to clearance.exams@examinetics.com for assistance.'
				IF @PARM_ClearanceLevel IN (4,97)
					SET @VAR_p7a = 'We recommend annual renewal of medical clearance to use an SCBA.'
				ELSE
				BEGIN
				IF @PARM_ClearanceLevel IN (5,98,99)
					SET @VAR_p7a = 'We recommend renewal of medical clearance to wear any respirator, except SCBA, at least every three years.'
				END
				SET @VAR_p8 = 'Additionally, this individual must immediately be re-evaluated if:'
				SET @VAR_p8a = '- They report any signs or symptoms that might affect his/her ability to wear a respirator.' + CHAR(13) + CHAR(10) 
								+ '- A change occurs in the workplace conditions that may result in a substantial increase in the physiological' + CHAR(13) + CHAR(10) 
								+ '  burden placed upon him/her.' + CHAR(13) + CHAR(10) 
								+ '- Information from the respiratory protection program, including fit testing and program evaluation,' + CHAR(13) + CHAR(10) 
								+ '  indicates a need for re-evaluation.' + CHAR(13) + CHAR(10) 
								+ '- Their supervisor or the respirator program administrator recommends reevaluation.'
			END
		END
		ELSE
		IF @PARM_CLIENTID = '102457'	-- Custom BNSF text
		BEGIN
			IF @PARM_ClearanceLevel IN (4,5,97,98,99)
			BEGIN
				SET @VAR_p7 =	'Please note that the other part of the respirator-use medical clearance process is a fit test to determine if you can physically wear a respirator.  Such fit testing is performed at on site testing vans or in designated evaluation sites.'
				SET @VAR_p8 =	'The specific brand(s)/model(s) of respirator(s) to be worn will be determined by BNSF.  BNSF Engineering Department has been informed of this clearance status.  If you have any questions as to what to do next, please contact your Supervisor.'
			END
			ELSE
			BEGIN
				SET @VAR_p7 = NULL
				SET @VAR_p8 = NULL
			END
		END
	END
	-------------------------------------------------------------------------------------------------------------------------------------------------------
	IF @PARM_LANGUAGE = 'spa'
	BEGIN
		IF @PARM_CLIENTID <> '102457'	-- Exclude BSNF
		BEGIN
			IF @PARM_USAGE = 'EMPLOYEE'
			BEGIN
				SET @VAR_p7 = ''
				SET @VAR_p8 = 'Debe producirse una inmediata re-evaluación de su capacidad de usar un respirador si:'
				SET @VAR_p8a =    '- Usted informa cualquier signo o síntoma que pueda afectar su capacidad para usar un respirador.' + CHAR(13) + CHAR(10) 
								+ '- Un cambio en las condiciones del lugar de trabajo que resulta en un aumento sustancial de las' + CHAR(13) + CHAR(10) 
								+ '   exigencias físicas.' + CHAR(13) + CHAR(10) 
								+ '- El programa de protección respiratoria, incluidas las pruebas de ajuste y la evaluación del programa,' + CHAR(13) + CHAR(10) 
								+ '   indica una necesidad.' + CHAR(13) + CHAR(10) 
								+ '- Su supervisor o el administrador del programa de respirador recomienda una reevaluación.'
			END
			ELSE
			BEGIN -- EMPLOYER
				IF @PARM_ClearanceLevel IN (5,6,98,99,100)
				BEGIN
					SET @VAR_p7 = 'Se le ha informado a su empleado que si necesita un nivel de autorización más alto que el que se le ha proporcionado, '
								+ 'Deberían llamar a nuestras enfermeras de revisión médica al ' + @PARM_PHONE_NUMBER + ', M-F, 7a-5p Hora Central, para responder algunas preguntas más'
								+ ' preguntas a tener en cuenta para una actualización'
								+ CHAR(10) + CHAR(10)
				END
				ELSE
				BEGIN
					SET @VAR_p7 = ''
				END
				SET @VAR_p7 =  @VAR_p7
							+ '¿Su empleado necesita un nivel de autorización más alto que el proporcionado únicamente mediante el cuestionario, '
							+ 'OSHA le da al empleador la opción de enviar a este empleado a un examen físico de respirador realizado por un proveedor de atención médica autorizado y calificado.'
							+ 'Si lo desea, con gusto le facilitaremos esta tarea. Simplemente escriba a clearing.exams@examinetics.com para obtener ayuda.'
				IF @PARM_ClearanceLevel IN (4,97)
					SET @VAR_p7a = 'Recomendamos la renovación anual de la autorización médica para utilizar un equipo de respiración autónomo..'
				ELSE
				BEGIN
				IF @PARM_ClearanceLevel IN (5,98,99)
					SET @VAR_p7a = 'Recomendamos renovar la autorización médica para usar cualquier respirador, excepto SCBA, al menos cada tres años.'
				END
				SET @VAR_p8 = 'Además, este individuo debe re-evaluarse inmediatamente si:'
				SET @VAR_p8a = '- Informan sobre cualquier signo o síntoma que pueda afectar su capacidad para usar un respirador.' + CHAR(13) + CHAR(10) 
								+ '- Se produce un cambio en las condiciones del lugar de trabajo que puede dar lugar a un aumento' + CHAR(13) + CHAR(10) 
								+ '   sustancial de la carga fisiológica que recae sobre él/ella.' + CHAR(13) + CHAR(10) 
								+ '- La información del programa de protección respiratoria, incluidas las pruebas de ajuste y la evaluación' + CHAR(13) + CHAR(10) 
								+ '   del programa, indica la necesidad de una reevaluación.' + CHAR(13) + CHAR(10) 
								+ '- Su supervisor o el administrador del programa de respirador recomienda una reevaluación.'
			END
		END
		ELSE
		IF @PARM_CLIENTID = '102457'	-- Custom BNSF text
		BEGIN
			IF @PARM_ClearanceLevel IN (4,5,97,98,99)
			BEGIN
				SET @VAR_p7 =	'Tenga en cuenta que la otra parte del proceso de autorización médica respirador de uso es una prueba de ajuste para determinar si se puede usar físicamente a un respirador. Dicha prueba de ajuste se realiza en el laboratorio de ensayo o camionetas en sitios de evaluación designados.'
				SET @VAR_p8 =	'La marca específica (s) / modelo (s) de respirador (s) para ser usados ​​serán determinados por BNSF. BNSF Departamento de Ingeniería ha sido informado de esta situación de liquidación. Si usted tiene alguna pregunta en cuanto a qué hacer a continuación, póngase en contacto con su supervisor.'
			END
			ELSE
			BEGIN
				SET @VAR_p7 = NULL
				SET @VAR_p8 = NULL
			END
		END
	END
-- ====================================================================================================================================================
-- Paragraph 9, Final Information Provided and How to Contact Us for Follow Up
	DECLARE @PARM_MSK1040 VARCHAR(1000)
	SET @PARM_MSK1040 = (	SELECT	DISTINCT QA.ANSWER
							FROM	dbo.QUESTIONNAIRE Q
								INNER JOIN dbo.QUESASK QA ON QA.QUESTIONNAIRE_ID = Q.QUESTIONNAIRE_ID 
														AND QA.EMPLOYEE_ID = Q.EMPLOYEE_ID 
														AND QA.APPLY_DATE = Q.APPLY_DATE 
														AND QA.APPLY_TIME = Q.APPLY_TIME
								INNER JOIN dbo.BATCH B ON B.BATCH_ID = Q.BATCH_ID
							WHERE	Q.EMPLOYEE_ID = @PARM_INTERNALID
								AND COALESCE(B.WO_No, 'B' + Q.BATCH_ID) = @PARM_EVENTID
								AND QA.QUESTION_ID = 'MSK_1040'
								AND QA.ANSWER = 'T')

	IF @PARM_LANGUAGE = 'eng'
	BEGIN
		IF @PARM_CLIENTID <> '102457'	-- Exclude BSNF
		BEGIN
			IF @PARM_USAGE = 'EMPLOYEE'
			BEGIN
				IF @PARM_ClearanceLevel IN (4,5,6,97,98,99,100)
				BEGIN
					SET @VAR_p9 = 'A copy of your clearance status for respirator use has been provided to your employer.  The specific brand(s)/model(s) of respirator(s) to be worn will be determined by your employer'
						+ CASE WHEN @PARM_CLIENTID IN ('110840') THEN ' after you are fit tested.  ' ELSE '.  ' END
					IF @PARM_ClearanceLevel IN (4,97)
						SET @VAR_p10 = 'Although you have received medical clearance to wear a respirator, ' + CASE WHEN @PARM_Country = 'CAN' THEN 'CSA Z94.4-11' ELSE 'OSHA' END
									+ ' training and a fit test on the respirator to be used must be completed before using any respirator.  We recommend annual renewal of medical clearance to use an SCBA.'
					ELSE
					BEGIN
					IF @PARM_ClearanceLevel IN (5,6,98,99,100)
						SET @VAR_p10 = 'Although you have received medical clearance to wear a respirator, OSHA training and a fit test on the respirator to be used must be completed before using any respirator.  We recommend renewal of medical clearance to wear any respirator, except SCBA, at least every three years.' 
					END
					SET @VAR_p11 = 'If you have any questions about what to do next, please contact your supervisor.  If you have any questions about your clearance results, call the Medical Review Nurse at ' + @PARM_PHONE_NUMBER + ', M-F, 7a-5p Central Time.'

					IF @PARM_MSK1040 = 'T'
						SET @VAR_p11 = @VAR_p11 
							+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) 
							+ 'In your history questionnaire, you indicated you wanted to speak with a health care professional.  If you still would like to speak with someone, '
							+ CASE	WHEN @PARM_CLIENTID = '100500' 
									THEN 'please call the Health Services Department at 1-800-877-0517.' 
									ELSE 'you can reach us at ' + @PARM_PHONE_NUMBER + '.' END
					ELSE
						SET @VAR_p11 = @VAR_p11 
							+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) 
							-- FAIRMOUNT SANTROL (110595) does not want their employees call Examinetics Review Nurse - 9/8/2014
							+ CASE	WHEN @PARM_CLIENTID <> '110595'
									THEN 'IF YOU WEAR A RESPIRATOR OTHER THAN THE ONES THAT WERE APPROVED ABOVE, CALL EXAMINETICS MEDICAL REVIEW NURSE AT THE NUMBER/HOURS NOTED ABOVE.' 
									ELSE '' END
							+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) 
							+ 'Thank you for participating in the Medical Evaluation for Respirator Use Program.'
				END
				ELSE
				BEGIN
					SET @VAR_p9 = 'Thank you for participating in the Medical Evaluation for Respirator Use Program.'
				END
			END
			ELSE
			--IF @PARM_USAGE = 'EMPLOYER'
			BEGIN
				IF @PARM_ClearanceLevel IN (4,5,6,97,98,99,100)
				BEGIN
					SET @VAR_p9 = 'This recommendation has been mailed to the above individual, along with an explanation that the specific brand(s)/model(s) of respirators(s) to be worn are determined by the employer.'
				END
				ELSE
				BEGIN
				SET @VAR_p9 = 'The restriction(s) might be modified upon speaking with our nurse, or by having the employee review his/her findings with an appropriate physician or other licensed health care professional.'
								+ CHAR(13) + CHAR(10)
								+ 'This recommendation has been mailed to the above individual, along with an explanation that the specific brand(s)/model(s) of respirator(s) to be worn are determined by the employer.'
								--+ 'We recommend renewal of medical clearance to wear any respirator, except SCBA, at least every three years.'
				END
			END
		END
		IF @PARM_CLIENTID = '102457'	-- Custom BNSF text
		BEGIN
			IF @PARM_ClearanceLevel IN (4,5,97,98,99)
				SET @VAR_p9 =	'Should your health status change or should you be observed having problems using the respirator approved for you, re-evaluation of your ability to wear a respirator may be needed.'
								+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +
								'If you have any questions about your respirator-use clearance, please call the Medical Clearance Review Nurse at ' + @PARM_PHONE_NUMBER + '.'
			ELSE
				SET @VAR_p9 =	'Should you have any questions about this decision, please call the Examinetics’ Medical Clearance Review Nurse at ' + @PARM_PHONE_NUMBER + '.'
								+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +
								'BNSF Engineering Department has been informed of this status.'
								+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +
								'Since you are not cleared to wear the standard issue negative pressure type respirator, you may not be able to perform your job duties.  This is an employer decision.  However, an accommodation may be available for you.  A Powered Air Purifying Respirator (PAPR) may afford you the same protection.'
								+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +
								'You will be contacted by the BNSF Medical and Environmental Health Department regarding the possibility of such an accommodation.'
		END
	END
	-------------------------------------------------------------------------------------------------------------------------------------------------------
	IF @PARM_LANGUAGE = 'spa'
	BEGIN
		IF @PARM_CLIENTID <> '102457'	-- Exclude BSNF
		BEGIN
			IF @PARM_USAGE = 'EMPLOYEE'
			BEGIN
				IF @PARM_ClearanceLevel IN (4,5,6,97,98,99,100)
				BEGIN
					SET @VAR_p9 = 'Se ha proporcionado a su empleador una copia de su autorización para el uso del respirador. Su empleador determinará la(s) marca(s) y el(los) modelo(s) específico(s) del(los) respirador(es) que deberá(n) usar'
						+ CASE WHEN @PARM_CLIENTID IN ('110840') THEN ' después de que le realicen una prueba de ajuste.  ' ELSE '.  ' END
					IF @PARM_ClearanceLevel IN (4, 97)
						SET @VAR_p10 = 'Aunque haya recibido autorización médica para usar un respirador, ' + CASE WHEN @PARM_Country = 'CAN' THEN 'CSA Z94.4-11' ELSE 'OSHA' END
										+ ' Se debe completar la capacitación y una prueba de ajuste del respirador antes de usar cualquier respirador. Recomendamos renovar anualmente la autorización médica para usar un equipo de respiración autónoma (ERA).'
					ELSE
					BEGIN
					IF @PARM_ClearanceLevel IN (5,6,98,99,100)
						SET @VAR_p10 = 'Aunque haya recibido autorización médica para usar un respirador, debe completar la capacitación de OSHA y una prueba de ajuste del respirador que va a usar antes de usarlo. Recomendamos renovar la autorización médica para usar cualquier respirador, excepto el equipo de respiración autónoma (ERA), al menos cada tres años.'
					END
					SET @VAR_p11 = 'Si tiene alguna pregunta sobre qué hacer a continuación, comuníquese con su supervisor. Si tiene alguna pregunta sobre los resultados de su autorización, llame a la enfermera de revisión médica al ' + @PARM_PHONE_NUMBER + ', M-F, 7a-5p hora central.'

					IF @PARM_MSK1040 = 'T'
						SET @VAR_p11 = @VAR_p11 
							+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) 
							+ 'En su cuestionario de antecedentes, indicó que deseaba hablar con un profesional de la salud. Si aún desea hablar con alguien, '
							+ CASE	WHEN @PARM_CLIENTID = '100500' 
									THEN 'Por favor llame al Departamento de Servicios de Salud al 1-800-877-0517.' 
									ELSE 'Puedes contactar con nosotros en ' + @PARM_PHONE_NUMBER + '.' END
					ELSE
						SET @VAR_p11 = @VAR_p11 
							+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) 
							-- FAIRMOUNT SANTROL (110595) does not want their employees call Examinetics Review Nurse - 9/8/2014
							+ CASE	WHEN @PARM_CLIENTID <> '110595'
									THEN 'SI USA UN RESPIRADOR DISTINTO DE LOS APROBADOS ANTERIORMENTE, LLAME A LA ENFERMERA DE REVISIÓN MÉDICA DE EXAMINETICS AL NÚMERO/HORAS INDICADAS ANTERIORMENTE.' 
									ELSE '' END
							+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) 
							+ 'Gracias por participar en el Programa de Evaluación Médica para el Uso de Respiradores.'
				END
				ELSE
				BEGIN
					SET @VAR_p9 = 'Gracias por participar en el Programa de Evaluación Médica para el Uso de Respiradores.'
				END
			END
			ELSE
			--IF @PARM_USAGE = 'EMPLOYER'
			BEGIN
				IF @PARM_ClearanceLevel IN (4,5,6,97,98,99,100)
				BEGIN
					SET @VAR_p9 = 'Esta recomendación se ha enviado por correo a la persona mencionada anteriormente, junto con una explicación de que las marcas y modelos específicos de respiradores que se deben usar son determinados por el empleador.'
				END
				ELSE
				BEGIN
					SET @VAR_p9 = 'Las restricciones se pueden modificar después de hablar con nuestra enfermera o si el empleado revisa sus hallazgos con un médico apropiado u otro profesional de la salud autorizado.'
						+ CHAR(13) + CHAR(10)
						+ 'Esta recomendación ha sido enviada por correo a la persona anterior, junto con una explicación de que la marca específica (s) / modelo (s) de respirador (s) para ser usados ​​están determinados por el empleador.'
				END
			END
		END
		IF @PARM_CLIENTID = '102457'	-- Custom BNSF text
		BEGIN
			IF @PARM_ClearanceLevel IN (4,5,97,98,99)
				SET @VAR_p9 =	'Si el cambio del estado de salud o en caso de que será observado a tener problemas con el respirador aprobado por usted, puede ser necesaria una nueva evaluación de su capacidad para usar un respirador.'
								+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) 
								+ 'Si usted tiene alguna pregunta acerca de su separación del respirador de uso, por favor llame a la enfermera de Liquidación de Revisión Médica en ' + @PARM_PHONE_NUMBER + '.'
			ELSE
				SET @VAR_p9 =	'Si usted tiene alguna pregunta acerca de esta decisión, por favor llame a la enfermera de Autorización Médica de Revisión del Examinetics en ' + @PARM_PHONE_NUMBER + '.'
								+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10)
								+ 'BNSF Departamento de Ingeniería ha sido informado de esta situación.'
								+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10)
								+ 'Puesto que no se borran de llevar el tema respirador tipo presion negativa estándar, usted no puede ser capaz de realizar sus funciones de trabajo. Esta es una decisión empleador. Sin embargo, el alojamiento puede estar disponible para usted. Un respirador purificador de aire (PAPR) se dará la misma protección.'
								+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10)
								+ 'Usted será contactado por el BNSF Departamento Médico y Salud Ambiental relativa a la posibilidad de este tipo de alojamiento.'
		END
	END
END
-- ====================================================================================================================================================
-- FINISH - Report results
	SELECT	C.EMPLOYEE_ID
			, CASE WHEN O2.USE_ID = 'EID' THEN 'Employee ID' ELSE O2.USE_ID END USE_ID
			, CASE	O2.USE_ID
					WHEN 'EID' THEN P.SECOND_ID
					WHEN 'GID' THEN P.SOCIAL_ID	
					WHEN 'NONE' THEN ''
					ELSE P.EMPLOYEE_ID END AS USE_ID_VALUE
			, P.LAST_NAME + COALESCE(' ' + P.NICKNAME, '') + ', ' + P.FIRST_NAME AS LNF_NAME
			, P.FIRST_NAME + ' ' + P.LAST_NAME + COALESCE(' ' + P.NICKNAME, '') AS FNL_NAME
			, C.ORG2_ID AS CLIENT_ID
			, O2.ORG_NAME AS CLIENT_NAME
			, C.ORG9_ID AS FACILITY_ID
			, CASE WHEN C.ORG2_ID = '163397' THEN 'PG&E Wildfire Smoke Exposure Program' ELSE O9.ORG_NAME END AS FACILITY_NAME
			, COALESCE(B.WO_No, 'B' + B.BATCH_ID) AS EVENT_ID
			, C.BATCH_ID
			, WOH.Source	AS COBRAND
			, I.ImageData	AS COBRAND_Image
			, @PARM_Country AS Country
			, CONVERT(DATETIME, CONVERT(DATE, @PARM_TESTDATETIME)) AS PARM_TESTDATETIME
			, CASE @PARM_LANGUAGE
				WHEN 'eng' THEN DATENAME(WEEKDAY, @PARM_TESTDATETIME) + ', ' + CONVERT(VARCHAR(20), @PARM_TESTDATETIME, 107) 
				WHEN 'spa' THEN 
					CASE DATEPART(dw, @PARM_TESTDATETIME) 
						WHEN 1 THEN 'Domingo'
						WHEN 2 THEN 'Lunes'
						WHEN 3 THEN 'Martes'
						WHEN 4 THEN 'Miércoles'
						WHEN 5 THEN 'Jueves'
						WHEN 6 THEN 'Viernes'
						WHEN 7 THEN 'Sábado' END
				+ ', '
				+ CASE MONTH(@PARM_TESTDATETIME)
					WHEN 1 THEN 'Enero' 
					WHEN 2 THEN 'Febrero' 
					WHEN 3 THEN 'Marzo' 
					WHEN 4 THEN 'Abril' 
					WHEN 5 THEN 'Mayo' 
					WHEN 6 THEN 'Junio' 
					WHEN 7 THEN 'Julio' 
					WHEN 8 THEN 'Agosto' 
					WHEN 9 THEN 'Septiembre' 
					WHEN 10 THEN 'Octubre' 
					WHEN 11 THEN 'Noviembre'  
					WHEN 12 THEN 'Diciembre' END
				+ ' ' + CONVERT(VARCHAR(2), DAY(@PARM_TESTDATETIME))
				+ ', ' + CONVERT(VARCHAR(4), YEAR(@PARM_TESTDATETIME))  END AS TEST_DATETIME
			, C.LEVEL_ID AS CLEARLEVEL
			, CS.MODIFIED_STATUS AS CLEARANCE_LEVEL
			, @PARM_Regagency AS REGAGENCY
			, CASE @PARM_LANGUAGE
				WHEN 'eng' THEN
					CASE B.SOURCE_TYPE
						WHEN '3RD_PARTY'	THEN 'Source: 3rd Party'
						WHEN 'CLIENT'		THEN 'Source: Client'
						WHEN 'CLINIC'		THEN 'Source: Clinic'
						WHEN 'LAB' 			THEN 'Source: Internal'
						WHEN 'OTHER'		THEN 'Source: Internal'
						WHEN 'UNIT'			THEN 'Source: Internal'
						WHEN 'ONLINE'		THEN 'Source: On-line'
						WHEN 'INFORM'		THEN 'Source: On-line'
						ELSE 'Source: N/A' END 
				WHEN 'spa' THEN 
					CASE B.SOURCE_TYPE
						WHEN '3RD_PARTY'	THEN 'Fuente: 3er partido'
						WHEN 'CLIENT'		THEN 'Fuente: Cliente'
						WHEN 'CLINIC'		THEN 'Fuente: Clínica'
						WHEN 'LAB'			THEN 'Fuente: Interno'
						WHEN 'OTHER'		THEN 'Fuente: Interno'
						WHEN 'UNIT'			THEN 'Fuente: Interno'
						WHEN 'ONLINE'		THEN 'Source: Enlínea'
						WHEN 'INFORM'		THEN 'Source: Enlínea'
						ELSE 'Fuente: N/A' END END AS SOURCE_NAME
			, B.SOURCE_TYPE
			, CASE WHEN @PARM_LANGUAGE = 'eng' THEN 
				CASE WHEN @PARM_Special_Processing_Code IN (1, 2) AND @PARM_Medical_Review_Completed = 0 THEN 'FIT TEST CLEARANCE TO ' + @PARM_USAGE
					WHEN @PARM_CLIENTID <> '102457' THEN 'RESPIRATOR CLEARANCE NOTIFICATION TO ' + @PARM_USAGE
					WHEN @PARM_CLIENTID = '102457' AND C.LEVEL_ID IN (4,5) THEN 'RESPIRATOR USE CLEARANCE NOTIFICATION TO BNSF EMPLOYEE'
					ELSE 'NON CLEARANCE NOTIFICATION TO BNSF EMPLOYEE' END 
				WHEN @PARM_LANGUAGE = 'spa' THEN 
				CASE WHEN @PARM_Special_Processing_Code IN (1, 2) AND @PARM_Medical_Review_Completed = 0 THEN 'AJUSTE DE PRUEBA FIT A ' + CASE WHEN @PARM_USAGE = 'EMPLOYEE' THEN 'EMPLEADO' ELSE 'EMPLEADOR' END
					WHEN @PARM_CLIENTID <> '102457' THEN 'NOTIFICACIÓN DE AUTORIZACIÓN DEL RESPIRADOR A ' + CASE WHEN @PARM_USAGE = 'EMPLOYEE' THEN 'EMPLEADO' ELSE 'EMPLEADOR' END
					WHEN @PARM_CLIENTID = '102457' AND C.LEVEL_ID IN (4,5) THEN 'Usar una mascarilla LIQUIDACIÓN BNSF NOTIFICACIÓN A LOS EMPLEADOS'
					ELSE 'SIN NOTIFICACIÓN LIQUIDACIÓN DE BNSF EMPLEADO' END END AS CLEARHEADER
			, @VAR_p1 AS P1
			, @VAR_p1a AS P1A
			, @VAR_p2 AS P2
			, @VAR_p3 AS P3
			, @VAR_p4 AS P4
			, @VAR_p5 AS P5
			, @VAR_p6 AS P6
			, @VAR_p7 AS P7
			, @VAR_p7a AS P7A
			, @VAR_p8 AS P8
			, @VAR_p8a AS P8A
			, @VAR_p9 AS P9
			, @VAR_p10 AS P10
			, @VAR_p11 AS P11
			, @VAR_p12 AS P12
			, @DrDate	AS DrDate
	FROM dbo.EXM_Clearance C
		INNER JOIN dbo.vw_EXM_ClearanceStatus CS ON CS.Employee_ID = C.Employee_ID
												AND CS.Test_Date = C.Test_Date
												AND CS.Test_Time = C.Test_Time
												AND CS.Review_Category_ID = C.Review_Category_ID
		INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = C.EMPLOYEE_ID
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.BATCH_ID
		LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = B.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = C.ORG2_ID
		LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = C.ORG9_ID
		LEFT OUTER JOIN dbo.EXM_IMAGE I ON I.Source = WOH.Source COLLATE SQL_Latin1_General_CP1_CI_AS
	WHERE C.EMPLOYEE_ID = @PAM_INTERNALID
		AND C.TEST_DATE + C.TEST_TIME = @PARM_TESTDATETIME
		AND C.REVIEW_CATEGORY_ID = 2
END