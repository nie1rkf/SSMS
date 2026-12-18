USE [eCapture_persistent]
GO

/****** Object:  Table [dbo].[HEARING_REVIEW_ISSUE_TEXT]    Script Date: 5/28/2021 8:39:22 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[HEARING_REVIEW_ISSUE_TEXT](
	[Type_ID] [int] NULL,
	[Reg_Agency] [varchar](10) NULL,
	[Report_Sort] [int] NULL,
	[Review_Issue_Name] [varchar](100) NULL,
	[Review_Issue_Text] [varchar](max) NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO

INSERT INTO [dbo].[HEARING_REVIEW_ISSUE_TEXT]
VALUES  (0, 'ALL', 1, 'No Problems', 'Your hearing test results require no follow-up at this time.'  + CHAR(10) + 'Remember - Your hearing is valuable. It is what allows you to connect with those around you and enjoy life more fully. Please do everything in your power to protect your hearing every day.  You won''t regret it.')
, (1, 'MSHA', 3, 'Medical Evaluation', 'Your current test results indicate you should see a clinical audiologist for a complete audiological evaluation. Scheduling of and payment for this follow-up is your responsibility.')
, (1, 'OSHA', 2, 'Medical Evaluation', 'Your hearing test results indicate a pattern of hearing loss that may need further evaluation.  It is recommended that you follow-up with an ear specialist to evaluate this loss.  Scheduling of and payment for this follow-up is your responsibility.')
, (2, 'MSHA', 3, 'Asymmetrical Loss New', 'Your current test results indicate you should see a clinical audiologist for a complete audiological evaluation. Scheduling of and payment for this follow-up is your responsibility.')
, (2, 'OSHA', 2, 'Asymmetrical Loss New', 'Your hearing test results indicate a pattern of hearing loss that may need further evaluation.  It is recommended that you follow-up with an ear specialist to evaluate this loss.  Scheduling of and payment for this follow-up is your responsibility.')
, (6, 'ALL', 5, 'Noise Notch', 'Your current test result shows a pattern often associated with unprotected noise exposure. Please be diligent in wearing hearing protection.')
, (8, 'ALL', 4, 'High Frequency Loss', 'Your current test results indicate a pattern of hearing loss that may cause difficulty hearing some speech or other signals, especially when in noise or while wearing hearing protection. If you experience difficulty hearing in noise, especially when wearing hearing protection, please consult your employer about the possibility of using different hearing protection.')
, (9, 'ALL', 1, 'Otoscopic Problem', 'A potential medical issue was seen in the (left/right/both) outer ear or ear canal when we inspected your ears with an earlight before the hearing test.  You should follow-up with your physician to have this issue evaluated.  Until you receive clearance from your physician, you should use earmuffs instead of earplugs')
, (10, 'ALL', 1, 'Otoscopic Blockage', 'A potential medical issue was seen in the (left/right/both) outer ear or ear canal when we inspected your ears with an earlight before the hearing test.  You should follow-up with your physician to have this issue evaluated.  Until you receive clearance from your physician, you should use earmuffs instead of earplugs')
, (13, 'ALL', 1, 'Standard Threshold Shift', 'Your test results indicate that you had a standard threshold shift (STS).  This is an indication that there has been a greater than expected change in your hearing since your baseline test.'  + CHAR(10) + 'There can be many reasons for changes in hearing.  In order to verify whether your hearing has really changed, Examinetics recommends that you be retested after being away from any significant noise for at least 14 hours.  Please follow-up with your supervisor regarding having your hearing retested.')
, (14, 'ALL', 4, 'Change at 2000Hz', 'Your current test results indicate a pattern of hearing loss that may cause difficulty hearing some speech or other signals, especially when in noise or while wearing hearing protection. If you experience difficulty hearing in noise, especially when wearing hearing protection, please consult your employer about the possibility of using different hearing protection.')
, (17, 'ALL', 5, 'Progressive Noise Notch', 'Your current test result shows a pattern often associated with unprotected noise exposure. Please be diligent in wearing hearing protection.')
, (27, 'MSHA', 3, 'Audiology Referral', 'Your current test results indicate you should see a clinical audiologist for a complete audiological evaluation. Scheduling of and payment for this follow-up is your responsibility.')
, (36, 'MSHA', 3, 'Asymmetrical Loss Longstanding', 'Your current test results indicate you should see a clinical audiologist for a complete audiological evaluation. Scheduling of and payment for this follow-up is your responsibility.')
, (36, 'OSHA', 2, 'Asymmetrical Loss Longstanding', 'Your hearing test results indicate a pattern of hearing loss that may need further evaluation.  It is recommended that you follow-up with an ear specialist to evaluate this loss.  Scheduling of and payment for this follow-up is your responsibility.')


