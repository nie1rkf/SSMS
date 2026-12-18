USE [DataPipe_Deleted]

CREATE TABLE [dbo].[EXMPGM_Exam_Cycle](
	[ID] [int] NULL,
	[Definition_Type] [int] NULL,
	[Org2_ID] [varchar](12) NULL,
	[Org9_ID] [varchar](12) NULL,
	[Group_ID] [int] NULL,
	[EMPLOYEE_ID] [varchar](25) NULL,
	[TEST_ID] [int] NULL,
	[Years] [int] NULL,
	[Months] [int] NULL,
	[Days] [int] NULL,
	[DefaultScheduleWindowDays] [int] NULL,
	[Start_Date] [datetime] NULL,
	[End_Date] [datetime] NULL,
	[Date_Created] [datetime] NULL,
	[Created_By] [varchar](20) NULL,
	[Deleted] [int] NULL,
	[Deleted_Date] [datetime] NULL,
	[MOD_USR_NAME] [varchar](20) NULL,
	[MOD_DATE_TIME] [datetime] NULL,
	[RECORD_DELETED_BY] [varchar](20) NOT NULL,
	[RECORD_DELETED_DATE] [datetime] NOT NULL,
	[RECORD_DELETED_HOST_NAME] [varchar](50) NOT NULL
)
-----------------------------------------------------------------------------------------------
CREATE TABLE [dbo].[EXMPGM_PANEL](
	[ID] [int] NULL,
	[Name] [varchar](75) NOT NULL,
	[Description] [varchar](150) NOT NULL,
	[NAV_PANEL_NO] [varchar](20) NULL,
	[Note] [varchar](1000) NULL,
	[Start_Date] [datetime] NOT NULL,
	[End_Date] [datetime] NOT NULL,
	[Date_Created] [datetime] NOT NULL,
	[Created_By] [varchar](20) NOT NULL,
	[Deleted] [int] NOT NULL,
	[Deleted_Date] [datetime] NULL,
	[Deleted_By] [varchar](20) NULL,
	[MOD_USR_NAME] [varchar](20) NOT NULL,
	[MOD_DATE_TIME] [datetime] NOT NULL,
	[RECORD_DELETED_BY] [varchar](20) NOT NULL,
	[RECORD_DELETED_DATE] [datetime] NOT NULL,
	[RECORD_DELETED_HOST_NAME] [varchar](50) NOT NULL
)
-----------------------------------------------------------------------------------------------
CREATE TABLE [dbo].[EXMPGM_PANEL_TEST](
	[ID] [int] NULL,
	[PANEL_ID] [int] NOT NULL,
	[TEST_ID] [int] NOT NULL,
	[Start_Date] [datetime] NOT NULL,
	[End_Date] [datetime] NOT NULL,
	[Date_Created] [datetime] NOT NULL,
	[Created_By] [varchar](20) NOT NULL,
	[Deleted] [int] NOT NULL,
	[Deleted_Date] [datetime] NULL,
	[Deleted_By] [varchar](20) NULL,
	[MOD_USR_NAME] [varchar](20) NOT NULL,
	[MOD_DATE_TIME] [datetime] NOT NULL,
	[RECORD_DELETED_BY] [varchar](20) NOT NULL,
	[RECORD_DELETED_DATE] [datetime] NOT NULL,
	[RECORD_DELETED_HOST_NAME] [varchar](50) NOT NULL
)
-----------------------------------------------------------------------------------------------
CREATE TABLE [dbo].[EXMPGM_Pers_PersonnelGroup](
	[ID] [int] NULL,
	[EMPLOYEE_ID] [varchar](25) NULL,
	[GROUP_ID] [int] NULL,
	[Start_Date] [datetime] NULL,
	[End_Date] [datetime] NULL,
	[Date_Created] [datetime] NULL,
	[Created_By] [varchar](20) NULL,
	[Deleted] [int] NULL,
	[Deleted_Date] [datetime] NULL,
	[MOD_USR_NAME] [varchar](20) NULL,
	[MOD_DATE_TIME] [datetime] NULL,
	[RECORD_DELETED_BY] [varchar](20) NOT NULL,
	[RECORD_DELETED_DATE] [datetime] NOT NULL,
	[RECORD_DELETED_HOST_NAME] [varchar](50) NOT NULL
) 
-----------------------------------------------------------------------------------------------
CREATE TABLE [dbo].[EXMPGM_PersonnelGroup](
	[ID] [int] NULL,
	[Org2_ID] [varchar](12) NULL,
	[Org9_ID] [varchar](12) NULL,
	[Type_ID] [int] NULL,
	[Name] [varchar](20) NULL,
	[Description] [varchar](150) NULL,
	[Start_Date] [datetime] NULL,
	[End_Date] [datetime] NULL,
	[Date_Created] [datetime] NULL,
	[Created_By] [varchar](20) NULL,
	[Deleted] [int] NULL,
	[Deleted_Date] [datetime] NULL,
	[MOD_USR_NAME] [varchar](20) NULL,
	[MOD_DATE_TIME] [datetime] NULL,
	[RECORD_DELETED_BY] [varchar](20) NOT NULL,
	[RECORD_DELETED_DATE] [datetime] NOT NULL,
	[RECORD_DELETED_HOST_NAME] [varchar](50) NOT NULL
)
-----------------------------------------------------------------------------------------------
CREATE TABLE [dbo].[EXMPGM_PersonnelGroupType](
	[ID] [int] NULL,
	[Org2_ID] [varchar](12) NULL,
	[Org9_ID] [varchar](12) NULL,
	[Name] [varchar](20) NULL,
	[Description] [varchar](150) NULL,
	[Start_Date] [datetime] NULL,
	[End_Date] [datetime] NULL,
	[Date_Created] [datetime] NULL,
	[Created_By] [varchar](20) NULL,
	[Deleted] [int] NULL,
	[Deleted_Date] [datetime] NULL,
	[MOD_USR_NAME] [varchar](20) NULL,
	[MOD_DATE_TIME] [datetime] NULL,
	[RECORD_DELETED_BY] [varchar](20) NOT NULL,
	[RECORD_DELETED_DATE] [datetime] NOT NULL,
	[RECORD_DELETED_HOST_NAME] [varchar](50) NOT NULL
)
-----------------------------------------------------------------------------------------------
CREATE TABLE [dbo].[EXMPGM_Required_Exam](
	[ID] [int] NULL,
	[Definition_Type] [int] NOT NULL,
	[org2_id] [varchar](12) NULL,
	[org9_id] [varchar](12) NULL,
	[GROUP_ID] [int] NULL,
	[EMPLOYEE_ID] [varchar](25) NULL,
	[Requirement_Type] [int] NOT NULL,
	[Requirement_ID] [int] NOT NULL,
	[Exclusive] [int] NOT NULL,
	[Start_Date] [datetime] NOT NULL,
	[End_Date] [datetime] NOT NULL,
	[Date_Created] [datetime] NOT NULL,
	[Created_By] [varchar](20) NOT NULL,
	[Deleted] [int] NOT NULL,
	[Deleted_Date] [datetime] NULL,
	[MOD_USR_NAME] [varchar](20) NOT NULL,
	[MOD_DATE_TIME] [datetime] NOT NULL,
	[RECORD_DELETED_BY] [varchar](20) NOT NULL,
	[RECORD_DELETED_DATE] [datetime] NOT NULL,
	[RECORD_DELETED_HOST_NAME] [varchar](50) NOT NULL
) 
-----------------------------------------------------------------------------------------------
CREATE TABLE [dbo].[EXMPGM_TEST](
	[ID] [int] NULL,
	[Name] [varchar](75) NOT NULL,
	[Description] [varchar](150) NOT NULL,
	[DP_TABLE_REF] [varchar](128) NULL,
	[DP_COLUMN_REF] [varchar](60) NULL,
	[DP_TEST_ID] [int] NULL,
	[REVIEW_CATEGORY_ID] [int] NULL,
	[NAV_TEST_NO] [varchar](20) NULL,
	[Note] [varchar](1000) NULL,
	[Start_Date] [datetime] NOT NULL,
	[End_Date] [datetime] NOT NULL,
	[Date_Created] [datetime] NOT NULL,
	[Created_By] [varchar](20) NOT NULL,
	[Deleted] [int] NOT NULL,
	[Deleted_Date] [datetime] NULL,
	[Deleted_By] [varchar](20) NULL,
	[MOD_USR_NAME] [varchar](20) NOT NULL,
	[MOD_DATE_TIME] [datetime] NOT NULL,
	[RECORD_DELETED_BY] [varchar](20) NOT NULL,
	[RECORD_DELETED_DATE] [datetime] NOT NULL,
	[RECORD_DELETED_HOST_NAME] [varchar](50) NOT NULL
)


