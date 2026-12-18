use EXM_NAVISION

if exists (select  * from tempdb.dbo.sysobjects o
    where o.xtype in ('U')  
   and o.id = object_id(N'tempdb..#FIELDS'))
DROP TABLE #FIELDS;


select * into #FIELDS From 
(values 

 ('18', 'Customer', '16', 'Global Dimension 1 Code', 'Yes', 'Yes', 'Yes') --	18	Customer	16	Global Dimension 1 Code					Yes	Yes	Yes	
,('18', 'Customer', '17', 'Global Dimension 2 Code', 'Yes', 'Yes', 'Yes') --	18	Customer	17	Global Dimension 2 Code					Yes	Yes	Yes	
,('18', 'Customer', '20', 'Credit Limit ($)', 'Yes', 'Yes', 'Yes') --	18	Customer	20	Credit Limit ($)					Yes	Yes	Yes	
,('18', 'Customer', '21', 'Customer Posting Group', 'Yes', 'Yes', 'Yes') --	18	Customer	21	Customer Posting Group					Yes	Yes	Yes	
,('18', 'Customer', '27', 'Payment Terms Code', 'Yes', 'Yes', 'Yes') --	18	Customer	27	Payment Terms Code					Yes	Yes	Yes	
,('18', 'Customer', '29', 'Salesperson Code', 'Yes', 'Yes', 'Yes') --	18	Customer	29	Salesperson Code					Yes	Yes	Yes	
,('18', 'Customer', '45', 'Bill-to Customer No.', 'Yes', 'Yes', 'Yes') --	18	Customer	45	Bill-to Customer No.					Yes	Yes	Yes	
,('18', 'Customer', '47', 'Payment Method Code', 'Yes', 'Yes', 'Yes') --	18	Customer	47	Payment Method Code					Yes	Yes	Yes	
,('18', 'Customer', '108', 'Tax Area Code', 'Yes', 'Yes', 'Yes') --	18	Customer	108	Tax Area Code					Yes	Yes	Yes	
,('18', 'Customer', '109', 'Tax Liable', 'Yes', 'Yes', 'Yes') --	18	Customer	109	Tax Liable					Yes	Yes	Yes	
,('18', 'Customer', '50150', 'Source', 'Yes', 'Yes', 'Yes') --	18	Customer	50150	Source					Yes	Yes	Yes	
,('18', 'Customer', '50160', 'Inactive', 'Yes', 'Yes', 'Yes') --	18	Customer	50160	Inactive					Yes	Yes	Yes	
,('18', 'Customer', '50191', 'Months to Reschedule', 'Yes', 'Yes', 'Yes') --	18	Customer	50191	Months to Reschedule					Yes	Yes	Yes	
,('18', 'Customer', '50200', 'Site Person No.', 'Yes', 'Yes', 'Yes') --	18	Customer	50200	Site Person No.					Yes	Yes	Yes	
,('18', 'Customer', '50220', 'Billing Person No.', 'Yes', 'Yes', 'Yes') --	18	Customer	50220	Billing Person No.					Yes	Yes	Yes	
,('18', 'Customer', '50240', 'Report-To Person No.', 'Yes', 'Yes', 'Yes') --	18	Customer	50240	Report-To Person No.					Yes	Yes	Yes	
,('18', 'Customer', '50440', 'participant_EID', 'Yes', 'Yes', 'Yes') --	18	Customer	50440	participant_EID					Yes	Yes	Yes	
,('18', 'Customer', '50530', 'Lock Billing', 'Yes', 'Yes', 'Yes') --	18	Customer	50530	Lock Billing					Yes	Yes	Yes	
,('18', 'Customer', '50540', 'Contract Parent', 'Yes', 'Yes', 'Yes') --	18	Customer	50540	Contract Parent					Yes	Yes	Yes	
,('18', 'Customer', '50560', 'Reporting Parent', 'Yes', 'Yes', 'Yes') --	18	Customer	50560	Reporting Parent					Yes	Yes	Yes	
,('18', 'Customer', '50570', 'Blanket PO#', 'Yes', 'Yes', 'Yes') --	18	Customer	50570	Blanket PO#					Yes	Yes	Yes	
,('18', 'Customer', '50610', 'Participant ID Used', 'Yes', 'Yes', 'Yes') --	18	Customer	50610	Participant ID Used					Yes	Yes	Yes	
,('18', 'Customer', '50620', 'credit_hold_reason', 'Yes', 'Yes', 'Yes') --	18	Customer	50620	credit_hold_reason					Yes	Yes	Yes	
--												
--			156	Resource					Some Fields	Some Fields	Some Fields	
--			Field No.	Field Caption								
,('156', 'Resource', '14', 'Resource Group No.', 'Yes', 'Yes', 'Yes') --	156	Resource	14	Resource Group No.					Yes	Yes	Yes	
--												
--			330	Currency Exchange Rate					Some Fields	Some Fields	Some Fields	
--			Field No.	Field Caption								
,('330', 'Currency Exchange Rate', '1', 'Currency Code', 'Yes', 'Yes', 'Yes') --	330	Currency Exchange Rate	1	Currency Code					Yes	Yes	Yes	
,('330', 'Currency Exchange Rate', '2', 'Starting Date', 'Yes', 'Yes', 'Yes') --	330	Currency Exchange Rate	2	Starting Date					Yes	Yes	Yes	
,('330', 'Currency Exchange Rate', '3', 'Exchange Rate Amount', 'Yes', 'Yes', 'Yes') --	330	Currency Exchange Rate	3	Exchange Rate Amount					Yes	Yes	Yes	
,('330', 'Currency Exchange Rate', '4', 'Adjustment Exch. Rate Amount', 'Yes', 'Yes', 'Yes') --	330	Currency Exchange Rate	4	Adjustment Exch. Rate Amount					Yes	Yes	Yes	
,('330', 'Currency Exchange Rate', '5', 'Relational Currency Code', 'Yes', 'Yes', 'Yes') --	330	Currency Exchange Rate	5	Relational Currency Code					Yes	Yes	Yes	
,('330', 'Currency Exchange Rate', '6', 'Relational Exch. Rate Amount', 'Yes', 'Yes', 'Yes') --	330	Currency Exchange Rate	6	Relational Exch. Rate Amount					Yes	Yes	Yes	
,('330', 'Currency Exchange Rate', '7', 'Fix Exchange Rate Amount', 'Yes', 'Yes', 'Yes') --	330	Currency Exchange Rate	7	Fix Exchange Rate Amount					Yes	Yes	Yes	
,('330', 'Currency Exchange Rate', '8', 'Relational Adjmt Exch Rate Amt', 'Yes', 'Yes', 'Yes') --	330	Currency Exchange Rate	8	Relational Adjmt Exch Rate Amt					Yes	Yes	Yes	
--												
--			402	Change Log Setup					Some Fields	Some Fields	Some Fields	
--			Field No.	Field Caption								
,('402', 'Change Log Setup', '1', 'Primary Key', 'Yes', 'Yes', 'Yes') --	402	Change Log Setup	1	Primary Key					Yes	Yes	Yes	
,('402', 'Change Log Setup', '2', 'Change Log Activated', 'Yes', 'Yes', 'Yes') --	402	Change Log Setup	2	Change Log Activated					Yes	Yes	Yes	
--												
--			403	Change Log Setup (Table)					Some Fields	Some Fields	Some Fields	
--			Field No.	Field Caption								
,('403', 'Change Log Setup (Table)', '1', 'Table No.', 'Yes', 'Yes', 'Yes') --	403	Change Log Setup (Table)	1	Table No.					Yes	Yes	Yes	
,('403', 'Change Log Setup (Table)', '3', 'Log Insertion', 'Yes', 'Yes', 'Yes') --	403	Change Log Setup (Table)	3	Log Insertion					Yes	Yes	Yes	
,('403', 'Change Log Setup (Table)', '4', 'Log Modification', 'Yes', 'Yes', 'Yes') --	403	Change Log Setup (Table)	4	Log Modification					Yes	Yes	Yes	
,('403', 'Change Log Setup (Table)', '5', 'Log Deletion', 'Yes', 'Yes', 'Yes') --	403	Change Log Setup (Table)	5	Log Deletion					Yes	Yes	Yes	
--												
--			404	Change Log Setup (Field)					Some Fields	Some Fields	Some Fields	
--			Field No.	Field Caption								
,('404', 'Change Log Setup (Field)', '1', 'Table No.', 'Yes', 'Yes', 'Yes') --	404	Change Log Setup (Field)	1	Table No.					Yes	Yes	Yes	
,('404', 'Change Log Setup (Field)', '2', 'Field No.', 'Yes', 'Yes', 'Yes') --	404	Change Log Setup (Field)	2	Field No.					Yes	Yes	Yes	
,('404', 'Change Log Setup (Field)', '4', 'Log Insertion', 'Yes', 'Yes', 'Yes') --	404	Change Log Setup (Field)	4	Log Insertion					Yes	Yes	Yes	
,('404', 'Change Log Setup (Field)', '5', 'Log Modification', 'Yes', 'Yes', 'Yes') --	404	Change Log Setup (Field)	5	Log Modification					Yes	Yes	Yes	
,('404', 'Change Log Setup (Field)', '6', 'Log Deletion', 'Yes', 'Yes', 'Yes') --	404	Change Log Setup (Field)	6	Log Deletion					Yes	Yes	Yes	
--												
--			5050	Contact					Some Fields	Some Fields	Some Fields	
--			Field No.	Field Caption								
,('5050', 'Contact', '2', 'Name', 'Yes', 'Yes', 'Yes') --	5050	Contact	2	Name					Yes	Yes	Yes	
,('5050', 'Contact', '3', 'Search Name', 'Yes', 'Yes', 'Yes') --	5050	Contact	3	Search Name					Yes	Yes	Yes	
,('5050', 'Contact', '4', 'Name 2', 'Yes', 'Yes', 'Yes') --	5050	Contact	4	Name 2					Yes	Yes	Yes	
,('5050', 'Contact', '5', 'Address', 'Yes', 'Yes', 'Yes') --	5050	Contact	5	Address					Yes	Yes	Yes	
,('5050', 'Contact', '6', 'Address 2', 'Yes', 'Yes', 'Yes') --	5050	Contact	6	Address 2					Yes	Yes	Yes	
,('5050', 'Contact', '7', 'City', 'Yes', 'Yes', 'Yes') --	5050	Contact	7	City					Yes	Yes	Yes	
,('5050', 'Contact', '9', 'Phone No.', 'Yes', 'Yes', 'Yes') --	5050	Contact	9	Phone No.					Yes	Yes	Yes	
,('5050', 'Contact', '22', 'Currency Code', 'Yes', 'Yes', 'Yes') --	5050	Contact	22	Currency Code					Yes	Yes	Yes	
,('5050', 'Contact', '24', 'Language Code', 'Yes', 'Yes', 'Yes') --	5050	Contact	24	Language Code					Yes	Yes	Yes	
,('5050', 'Contact', '29', 'Salesperson Code', 'Yes', 'Yes', 'Yes') --	5050	Contact	29	Salesperson Code					Yes	Yes	Yes	
,('5050', 'Contact', '35', 'Country/Region Code', 'Yes', 'Yes', 'Yes') --	5050	Contact	35	Country/Region Code					Yes	Yes	Yes	
,('5050', 'Contact', '54', 'Last Date Modified', 'Yes', 'Yes', 'Yes') --	5050	Contact	54	Last Date Modified					Yes	Yes	Yes	
,('5050', 'Contact', '84', 'Fax No.', 'Yes', 'Yes', 'No') --	5050	Contact	84	Fax No.					Yes	Yes	No	
,('5050', 'Contact', '86', 'Tax Registration No.', 'Yes', 'Yes', 'Yes') --	5050	Contact	86	Tax Registration No.					Yes	Yes	Yes	
,('5050', 'Contact', '91', 'ZIP Code', 'Yes', 'Yes', 'Yes') --	5050	Contact	91	ZIP Code					Yes	Yes	Yes	
,('5050', 'Contact', '92', 'State', 'Yes', 'Yes', 'Yes') --	5050	Contact	92	State					Yes	Yes	Yes	
,('5050', 'Contact', '102', 'E-Mail', 'Yes', 'Yes', 'Yes') --	5050	Contact	102	E-Mail					Yes	Yes	Yes	
,('5050', 'Contact', '103', 'Home Page', 'Yes', 'Yes', 'Yes') --	5050	Contact	103	Home Page					Yes	Yes	Yes	
,('5050', 'Contact', '5050', 'Type', 'Yes', 'Yes', 'Yes') --	5050	Contact	5050	Type					Yes	Yes	Yes	
,('5050', 'Contact', '5051', 'Company No.', 'Yes', 'Yes', 'Yes') --	5050	Contact	5051	Company No.					Yes	Yes	Yes	
,('5050', 'Contact', '5052', 'Company Name', 'Yes', 'Yes', 'Yes') --	5050	Contact	5052	Company Name					Yes	Yes	Yes	
,('5050', 'Contact', '5054', 'First Name', 'Yes', 'Yes', 'Yes') --	5050	Contact	5054	First Name					Yes	Yes	Yes	
,('5050', 'Contact', '5055', 'Middle Name', 'Yes', 'Yes', 'Yes') --	5050	Contact	5055	Middle Name					Yes	Yes	Yes	
,('5050', 'Contact', '5056', 'Surname', 'Yes', 'Yes', 'Yes') --	5050	Contact	5056	Surname					Yes	Yes	Yes	
,('5050', 'Contact', '5058', 'Job Title', 'Yes', 'Yes', 'Yes') --	5050	Contact	5058	Job Title					Yes	Yes	Yes	
,('5050', 'Contact', '5060', 'Extension No.', 'Yes', 'Yes', 'Yes') --	5050	Contact	5060	Extension No.					Yes	Yes	Yes	
,('5050', 'Contact', '5102', 'Search E-Mail', 'Yes', 'Yes', 'Yes') --	5050	Contact	5102	Search E-Mail					Yes	Yes	Yes	
,('5050', 'Contact', '5104', 'Last Time Modified', 'Yes', 'Yes', 'Yes') --	5050	Contact	5104	Last Time Modified					Yes	Yes	Yes	
,('5050', 'Contact', '5105', 'E-Mail 2', 'Yes', 'Yes', 'Yes') --	5050	Contact	5105	E-Mail 2					Yes	Yes	Yes	
,('5050', 'Contact', '50000', 'Facility No.', 'Yes', 'Yes', 'Yes') --	5050	Contact	50000	Facility No.					Yes	Yes	Yes	
,('5050', 'Contact', '50020', 'Inherit Address', 'Yes', 'Yes', 'Yes') --	5050	Contact	50020	Inherit Address					Yes	Yes	Yes	
,('5050', 'Contact', '50030', 'Region', 'Yes', 'Yes', 'Yes') --	5050	Contact	50030	Region					Yes	Yes	Yes	
,('5050', 'Contact', '50040', 'Previous Name', 'Yes', 'Yes', 'Yes') --	5050	Contact	50040	Previous Name					Yes	Yes	Yes	
,('5050', 'Contact', '50050', 'Set Code', 'Yes', 'Yes', 'Yes') --	5050	Contact	50050	Set Code					Yes	Yes	Yes	
,('5050', 'Contact', '50060', 'XM Client ID', 'Yes', 'Yes', 'Yes') --	5050	Contact	50060	XM Client ID					Yes	Yes	Yes	
,('5050', 'Contact', '50070', 'MDP Client PKey', 'Yes', 'Yes', 'Yes') --	5050	Contact	50070	MDP Client PKey					Yes	Yes	Yes	
,('5050', 'Contact', '50080', 'GP ID', 'Yes', 'Yes', 'Yes') --	5050	Contact	50080	GP ID					Yes	Yes	Yes	
,('5050', 'Contact', '50090', 'Time Zone', 'Yes', 'Yes', 'Yes') --	5050	Contact	50090	Time Zone					Yes	Yes	Yes	
,('5050', 'Contact', '50100', 'Employees', 'Yes', 'Yes', 'Yes') --	5050	Contact	50100	Employees					Yes	Yes	Yes	
,('5050', 'Contact', '50110', 'Testable Employees', 'Yes', 'Yes', 'Yes') --	5050	Contact	50110	Testable Employees					Yes	Yes	Yes	
,('5050', 'Contact', '50120', 'Annual Revenue ($M''s)', 'Yes', 'Yes', 'Yes') --	5050	Contact	50120	Annual Revenue ($M's)					Yes	Yes	Yes	
,('5050', 'Contact', '50130', 'Ticker Symbol', 'Yes', 'Yes', 'Yes') --	5050	Contact	50130	Ticker Symbol					Yes	Yes	Yes	
,('5050', 'Contact', '50140', 'Secondary e-Mail Address', 'Yes', 'Yes', 'Yes') --	5050	Contact	50140	Secondary e-Mail Address					Yes	Yes	Yes	
,('5050', 'Contact', '50150', 'Source', 'Yes', 'Yes', 'Yes') --	5050	Contact	50150	Source					Yes	Yes	Yes	
,('5050', 'Contact', '50160', 'Inactive', 'Yes', 'Yes', 'Yes') --	5050	Contact	50160	Inactive					Yes	Yes	Yes	
,('5050', 'Contact', '50170', 'CDT ICode', 'Yes', 'Yes', 'Yes') --	5050	Contact	50170	CDT ICode					Yes	Yes	Yes	
,('5050', 'Contact', '50260', 'Admin Supervisor', 'Yes', 'Yes', 'Yes') --	5050	Contact	50260	Admin Supervisor					Yes	Yes	Yes	
,('5050', 'Contact', '50270', 'Ops Supervisor', 'Yes', 'Yes', 'Yes') --	5050	Contact	50270	Ops Supervisor					Yes	Yes	Yes	
,('5050', 'Contact', '50280', 'contact_mergedwith', 'Yes', 'Yes', 'Yes') --	5050	Contact	50280	contact_mergedwith					Yes	Yes	Yes	
,('5050', 'Contact', '50290', 'Title / Role', 'Yes', 'Yes', 'Yes') --	5050	Contact	50290	Title / Role					Yes	Yes	Yes	
,('5050', 'Contact', '50300', 'Department', 'Yes', 'Yes', 'Yes') --	5050	Contact	50300	Department					Yes	Yes	Yes	
,('5050', 'Contact', '50320', 'Last Modified By', 'Yes', 'Yes', 'Yes') --	5050	Contact	50320	Last Modified By					Yes	Yes	Yes	
,('5050', 'Contact', '50330', 'Regulatory Agency', 'Yes', 'Yes', 'Yes') --	5050	Contact	50330	Regulatory Agency					Yes	Yes	Yes	
,('5050', 'Contact', '50340', 'NAICS Code', 'Yes', 'Yes', 'Yes') --	5050	Contact	50340	NAICS Code					Yes	Yes	Yes	
,('5050', 'Contact', '50500', 'hierarchy_parent', 'Yes', 'Yes', 'Yes') --	5050	Contact	50500	hierarchy_parent					Yes	Yes	Yes	
,('5050', 'Contact', '50510', 'exploding_company', 'Yes', 'Yes', 'Yes') --	5050	Contact	50510	exploding_company					Yes	Yes	Yes	
,('5050', 'Contact', '50511', 'creation_date', 'Yes', 'Yes', 'Yes') --	5050	Contact	50511	creation_date					Yes	Yes	Yes	
,('5050', 'Contact', '50520', 'consolidated_billing', 'Yes', 'Yes', 'Yes') --	5050	Contact	50520	consolidated_billing					Yes	Yes	Yes	
,('5050', 'Contact', '50540', 'Contract Parent', 'Yes', 'Yes', 'Yes') --	5050	Contact	50540	Contract Parent					Yes	Yes	Yes	
,('5050', 'Contact', '50550', 'Preclearance Rerun', 'Yes', 'Yes', 'Yes') --	5050	Contact	50550	Preclearance Rerun					Yes	Yes	Yes	
,('5050', 'Contact', '50560', 'Reporting Parent', 'Yes', 'Yes', 'Yes') --	5050	Contact	50560	Reporting Parent					Yes	Yes	Yes	
,('5050', 'Contact', '50570', 'company_abbrev', 'Yes', 'Yes', 'Yes') --	5050	Contact	50570	company_abbrev					Yes	Yes	Yes	
,('5050', 'Contact', '50600', 'Spirometery Ref Name', 'Yes', 'Yes', 'Yes') --	5050	Contact	50600	Spirometery Ref Name					Yes	Yes	Yes	
,('5050', 'Contact', '50700', 'DataPipe Convert', 'Yes', 'Yes', 'Yes') --	5050	Contact	50700	DataPipe Convert					Yes	Yes	Yes	
,('5050', 'Contact', '50710', 'Conversion Date', 'Yes', 'Yes', 'Yes') --	5050	Contact	50710	Conversion Date					Yes	Yes	Yes	
,('5050', 'Contact', '50720', 'Conversion Pending', 'Yes', 'Yes', 'Yes') --	5050	Contact	50720	Conversion Pending					Yes	Yes	Yes	
,('5050', 'Contact', '50800', 'Email Opt Out', 'Yes', 'Yes', 'Yes') --	5050	Contact	50800	Email Opt Out					Yes	Yes	Yes	
,('5050', 'Contact', '50900', 'Partner Location', 'Yes', 'Yes', 'Yes') --	5050	Contact	50900	Partner Location					Yes	Yes	Yes	
,('5050', 'Contact', '50910', 'Partner Salesperson', 'Yes', 'Yes', 'Yes') --	5050	Contact	50910	Partner Salesperson					Yes	Yes	Yes	
,('5050', 'Contact', '50920', 'Partner Position', 'Yes', 'Yes', 'Yes') --	5050	Contact	50920	Partner Position					Yes	Yes	Yes	
,('5050', 'Contact', '50921', 'Partner Salesperson Email', 'Yes', 'Yes', 'Yes') --	5050	Contact	50921	Partner Salesperson Email					Yes	Yes	Yes	
,('5050', 'Contact', '50922', 'Partner GM', 'Yes', 'Yes', 'Yes') --	5050	Contact	50922	Partner GM					Yes	Yes	Yes	
,('5050', 'Contact', '50923', 'Partner GM Email', 'Yes', 'Yes', 'Yes') --	5050	Contact	50923	Partner GM Email					Yes	Yes	Yes	
,('5050', 'Contact', '50930', 'Client Code', 'Yes', 'Yes', 'Yes') --	5050	Contact	50930	Client Code					Yes	Yes	Yes	
,('5050', 'Contact', '50931', 'Sales Date', 'Yes', 'Yes', 'Yes') --	5050	Contact	50931	Sales Date					Yes	Yes	Yes	
,('5050', 'Contact', '50940', 'Division', 'Yes', 'Yes', 'Yes') --	5050	Contact	50940	Division					Yes	Yes	Yes	
,('5050', 'Contact', '50950', 'Auto_VanSprint_Download', 'Yes', 'Yes', 'Yes') --	5050	Contact	50950	Auto_VanSprint_Download					Yes	Yes	Yes	
,('5050', 'Contact', '50960', 'Monthy Billing', 'Yes', 'Yes', 'Yes') --	5050	Contact	50960	Monthy Billing					Yes	Yes	Yes	
,('5050', 'Contact', '50961', 'wre_exception', 'Yes', 'Yes', 'Yes') --	5050	Contact	50961	wre_exception					Yes	Yes	Yes	
,('5050', 'Contact', '50962', 'Portal_Billing', 'Yes', 'Yes', 'Yes') --	5050	Contact	50962	Portal_Billing					Yes	Yes	Yes	
,('5050', 'Contact', '50963', 'Portal', 'Yes', 'Yes', 'Yes') --	5050	Contact	50963	Portal					Yes	Yes	Yes	
--												
--			5345	Currency					Some Fields	Some Fields	Some Fields	
--			Field No.	Field Caption								
,('5345', 'Currency', '1', 'Status Reason', 'Yes', 'Yes', 'Yes') --	5345	Currency	1	Status Reason					Yes	Yes	Yes	
,('5345', 'Currency', '2', 'Modified On', 'Yes', 'Yes', 'Yes') --	5345	Currency	2	Modified On					Yes	Yes	Yes	
,('5345', 'Currency', '3', 'Status', 'Yes', 'Yes', 'Yes') --	5345	Currency	3	Status					Yes	Yes	Yes	
,('5345', 'Currency', '4', 'Version Number', 'Yes', 'Yes', 'Yes') --	5345	Currency	4	Version Number					Yes	Yes	Yes	
,('5345', 'Currency', '5', 'Modified By', 'Yes', 'Yes', 'Yes') --	5345	Currency	5	Modified By					Yes	Yes	Yes	
,('5345', 'Currency', '6', 'Import Sequence Number', 'Yes', 'Yes', 'Yes') --	5345	Currency	6	Import Sequence Number					Yes	Yes	Yes	
,('5345', 'Currency', '7', 'Record Created On', 'Yes', 'Yes', 'Yes') --	5345	Currency	7	Record Created On					Yes	Yes	Yes	
,('5345', 'Currency', '8', 'Created On', 'Yes', 'Yes', 'Yes') --	5345	Currency	8	Created On					Yes	Yes	Yes	
,('5345', 'Currency', '9', 'Transaction Currency', 'Yes', 'Yes', 'Yes') --	5345	Currency	9	Transaction Currency					Yes	Yes	Yes	
,('5345', 'Currency', '10', 'Exchange Rate', 'Yes', 'Yes', 'Yes') --	5345	Currency	10	Exchange Rate					Yes	Yes	Yes	
,('5345', 'Currency', '11', 'Currency Symbol', 'Yes', 'Yes', 'Yes') --	5345	Currency	11	Currency Symbol					Yes	Yes	Yes	
,('5345', 'Currency', '12', 'Currency Name', 'Yes', 'Yes', 'Yes') --	5345	Currency	12	Currency Name					Yes	Yes	Yes	
,('5345', 'Currency', '13', 'Created By', 'Yes', 'Yes', 'Yes') --	5345	Currency	13	Created By					Yes	Yes	Yes	
,('5345', 'Currency', '14', 'Currency Code', 'Yes', 'Yes', 'Yes') --	5345	Currency	14	Currency Code					Yes	Yes	Yes	
,('5345', 'Currency', '15', 'Organization', 'Yes', 'Yes', 'Yes') --	5345	Currency	15	Organization					Yes	Yes	Yes	
,('5345', 'Currency', '18', 'Currency Precision', 'Yes', 'Yes', 'Yes') --	5345	Currency	18	Currency Precision					Yes	Yes	Yes	
--												
--			50004	Resource Schedule Entry					Some Fields	Some Fields	Some Fields	
--			Field No.	Field Caption								
,('50004', 'Resource Schedule Entry', '50', 'Class', 'Yes', 'Yes', 'Yes') --	50004	Resource Schedule Entry	50	Class					Yes	Yes	Yes	
,('50004', 'Resource Schedule Entry', '60', 'No.', 'Yes', 'Yes', 'Yes') --	50004	Resource Schedule Entry	60	No.					Yes	Yes	Yes	
,('50004', 'Resource Schedule Entry', '70', 'Description', 'Yes', 'Yes', 'Yes') --	50004	Resource Schedule Entry	70	Description					Yes	Yes	Yes	
,('50004', 'Resource Schedule Entry', '80', 'Date', 'Yes', 'Yes', 'Yes') --	50004	Resource Schedule Entry	80	Date					Yes	Yes	Yes	
,('50004', 'Resource Schedule Entry', '90', 'Start Time', 'Yes', 'Yes', 'Yes') --	50004	Resource Schedule Entry	90	Start Time					Yes	Yes	Yes	
,('50004', 'Resource Schedule Entry', '100', 'Stop Time', 'Yes', 'Yes', 'Yes') --	50004	Resource Schedule Entry	100	Stop Time					Yes	Yes	Yes	
,('50004', 'Resource Schedule Entry', '110', 'Duration', 'Yes', 'Yes', 'Yes') --	50004	Resource Schedule Entry	110	Duration					Yes	Yes	Yes	
,('50004', 'Resource Schedule Entry', '120', 'Start Actual', 'Yes', 'Yes', 'Yes') --	50004	Resource Schedule Entry	120	Start Actual					Yes	Yes	Yes	
,('50004', 'Resource Schedule Entry', '125', 'Stop Actual', 'Yes', 'Yes', 'Yes') --	50004	Resource Schedule Entry	125	Stop Actual					Yes	Yes	Yes	
,('50004', 'Resource Schedule Entry', '160', 'Status', 'Yes', 'Yes', 'Yes') --	50004	Resource Schedule Entry	160	Status					Yes	Yes	Yes	
,('50004', 'Resource Schedule Entry', '230', 'Screening Stop', 'Yes', 'Yes', 'Yes') --	50004	Resource Schedule Entry	230	Screening Stop					Yes	Yes	Yes	
--												
--			50006	Work Order Header					Some Fields	Some Fields	Some Fields	
--			Field No.	Field Caption								
,('50006', 'Work Order Header', '20', 'Creation Date', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	20	Creation Date					Yes	Yes	Yes	
,('50006', 'Work Order Header', '30', 'Status', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	30	Status					Yes	Yes	Yes	
,('50006', 'Work Order Header', '40', 'Open', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	40	Open					Yes	Yes	Yes	
,('50006', 'Work Order Header', '50', 'Requested', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	50	Requested					Yes	Yes	Yes	
,('50006', 'Work Order Header', '60', 'Verbal', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	60	Verbal					Yes	Yes	Yes	
,('50006', 'Work Order Header', '70', 'Booked', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	70	Booked					Yes	Yes	Yes	
,('50006', 'Work Order Header', '80', 'Communicated', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	80	Communicated					Yes	Yes	Yes	
,('50006', 'Work Order Header', '90', 'Serviced', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	90	Serviced					Yes	Yes	Yes	
,('50006', 'Work Order Header', '100', 'Reported', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	100	Reported					Yes	Yes	Yes	
,('50006', 'Work Order Header', '110', 'Invoiced', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	110	Invoiced					Yes	Yes	Yes	
,('50006', 'Work Order Header', '120', 'Collected', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	120	Collected					Yes	Yes	Yes	
,('50006', 'Work Order Header', '130', 'Closed', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	130	Closed					Yes	Yes	Yes	
,('50006', 'Work Order Header', '140', 'Cancelled', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	140	Cancelled					Yes	Yes	Yes	
,('50006', 'Work Order Header', '150', 'Lost', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	150	Lost					Yes	Yes	Yes	
,('50006', 'Work Order Header', '160', 'Account Administrator', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	160	Account Administrator					Yes	Yes	Yes	
,('50006', 'Work Order Header', '170', 'Service Address', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	170	Service Address					Yes	Yes	Yes	
,('50006', 'Work Order Header', '180', 'Service Address 2', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	180	Service Address 2					Yes	Yes	Yes	
,('50006', 'Work Order Header', '190', 'Service City', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	190	Service City					Yes	Yes	Yes	
,('50006', 'Work Order Header', '200', 'Service State', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	200	Service State					Yes	Yes	Yes	
,('50006', 'Work Order Header', '210', 'Service Post Code', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	210	Service Post Code					Yes	Yes	Yes	
,('50006', 'Work Order Header', '220', 'Service Start Date', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	220	Service Start Date					Yes	Yes	Yes	
,('50006', 'Work Order Header', '230', 'Service End Date', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	230	Service End Date					Yes	Yes	Yes	
,('50006', 'Work Order Header', '260', 'Customer No.', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	260	Customer No.					Yes	Yes	Yes	
,('50006', 'Work Order Header', '270', 'Customer Name', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	270	Customer Name					Yes	Yes	Yes	
,('50006', 'Work Order Header', '290', 'Primary Unit No.', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	290	Primary Unit No.					Yes	Yes	Yes	
,('50006', 'Work Order Header', '310', 'Resources Requested', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	310	Resources Requested					Yes	Yes	Yes	
,('50006', 'Work Order Header', '390', 'Reason Code', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	390	Reason Code					Yes	Yes	Yes	
,('50006', 'Work Order Header', '400', 'Time Zone', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	400	Time Zone					Yes	Yes	Yes	
,('50006', 'Work Order Header', '410', 'Unit Schedule Approval ID', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	410	Unit Schedule Approval ID					Yes	Yes	Yes	
,('50006', 'Work Order Header', '420', 'Unit Schedule Approval Date', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	420	Unit Schedule Approval Date					Yes	Yes	Yes	
,('50006', 'Work Order Header', '450', 'Travel Records', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	450	Travel Records					Yes	Yes	Yes	
,('50006', 'Work Order Header', '460', 'Travel Needs Booking', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	460	Travel Needs Booking					Yes	Yes	Yes	
,('50006', 'Work Order Header', '470', 'Months to Reschedule', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	470	Months to Reschedule					Yes	Yes	Yes	
,('50006', 'Work Order Header', '480', 'Communication Sent', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	480	Communication Sent					Yes	Yes	Yes	
,('50006', 'Work Order Header', '490', 'New Customer', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	490	New Customer					Yes	Yes	Yes	
,('50006', 'Work Order Header', '500', 'Potential Revenue', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	500	Potential Revenue					Yes	Yes	Yes	
,('50006', 'Work Order Header', '510', 'Prior Work Order No.', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	510	Prior Work Order No.					Yes	Yes	Yes	
,('50006', 'Work Order Header', '530', 'Review Customer Comments', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	530	Review Customer Comments					Yes	Yes	Yes	
,('50006', 'Work Order Header', '540', 'Final Screening Times TBD', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	540	Final Screening Times TBD					Yes	Yes	Yes	
,('50006', 'Work Order Header', '550', 'Status_Date', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	550	Status_Date					Yes	Yes	Yes	
,('50006', 'Work Order Header', '560', 'Modified_Date', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	560	Modified_Date					Yes	Yes	Yes	
,('50006', 'Work Order Header', '570', 'Modified_By', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	570	Modified_By					Yes	Yes	Yes	
,('50006', 'Work Order Header', '630', 'Requires Spanish', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	630	Requires Spanish					Yes	Yes	Yes	
,('50006', 'Work Order Header', '640', 'Source', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	640	Source					Yes	Yes	Yes	
,('50006', 'Work Order Header', '650', 'opportunity_key', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	650	opportunity_key					Yes	Yes	Yes	
,('50006', 'Work Order Header', '660', 'CDT_done', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	660	CDT_done					Yes	Yes	Yes	
,('50006', 'Work Order Header', '670', 'Service Type', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	670	Service Type					Yes	Yes	Yes	

,('50006', 'Work Order Header', '680', 'Date Started'		, 'Yes', 'Yes', 'Yes')
,('50006', 'Work Order Header', '690', 'Date Requested'		, 'Yes', 'Yes', 'Yes')
,('50006', 'Work Order Header', '700', 'Date Verbal'		, 'Yes', 'Yes', 'Yes')
,('50006', 'Work Order Header', '710', 'Date Written'		, 'Yes', 'Yes', 'Yes')
,('50006', 'Work Order Header', '720', 'Date Booked'		, 'Yes', 'Yes', 'Yes')
,('50006', 'Work Order Header', '730', 'Date Communicated'	, 'Yes', 'Yes', 'Yes')
,('50006', 'Work Order Header', '740', 'Date Serviced'		, 'Yes', 'Yes', 'Yes')
,('50006', 'Work Order Header', '750', 'Date Reported'		, 'Yes', 'Yes', 'Yes')
,('50006', 'Work Order Header', '760', 'Date Invoiced'		, 'Yes', 'Yes', 'Yes')
,('50006', 'Work Order Header', '770', 'Date Collected'		, 'Yes', 'Yes', 'Yes')
,('50006', 'Work Order Header', '780', 'Date Closed'		, 'Yes', 'Yes', 'Yes')
,('50006', 'Work Order Header', '790', 'Date Cancelled'		, 'Yes', 'Yes', 'Yes')
,('50006', 'Work Order Header', '800', 'Date Lost'			, 'Yes', 'Yes', 'Yes')


,('50006', 'Work Order Header', '810', 'NUT Program', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	810	NUT Program					Yes	Yes	Yes	
,('50006', 'Work Order Header', '820', 'min_unit_required', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	820	min_unit_required					Yes	Yes	Yes	
,('50006', 'Work Order Header', '830', 'required_days', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	830	required_days					Yes	Yes	Yes	
,('50006', 'Work Order Header', '840', 'required_techs', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	840	required_techs					Yes	Yes	Yes	
,('50006', 'Work Order Header', '850', 'Prior Provider', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	850	Prior Provider					Yes	Yes	Yes	
,('50006', 'Work Order Header', '860', 'Bound Resource', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	860	Bound Resource					Yes	Yes	Yes	
,('50006', 'Work Order Header', '870', 'Region No.', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	870	Region No.					Yes	Yes	Yes	
,('50006', 'Work Order Header', '880', 'Manager Override', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	880	Manager Override					Yes	Yes	Yes	
,('50006', 'Work Order Header', '1000', 'TEMP_backlogwo', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	1000	TEMP_backlogwo					Yes	Yes	Yes	
,('50006', 'Work Order Header', '1010', 'Department Code', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	1010	Department Code					Yes	Yes	Yes	
,('50006', 'Work Order Header', '1020', 'Salesperson Code', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	1020	Salesperson Code					Yes	Yes	Yes	
,('50006', 'Work Order Header', '1030', 'Invoice Ready', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	1030	Invoice Ready					Yes	Yes	Yes	
,('50006', 'Work Order Header', '1040', 'need_call_confirm', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	1040	need_call_confirm					Yes	Yes	Yes	
,('50006', 'Work Order Header', '1050', 'Finance Override', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	1050	Finance Override					Yes	Yes	Yes	
,('50006', 'Work Order Header', '1060', 'invoiced_manual', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	1060	invoiced_manual					Yes	Yes	Yes	
,('50006', 'Work Order Header', '1070', 'SSER', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	1070	SSER					Yes	Yes	Yes	
,('50006', 'Work Order Header', '1080', 'SSER User ID', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	1080	SSER User ID					Yes	Yes	Yes	
,('50006', 'Work Order Header', '1090', 'SSER Date', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	1090	SSER Date					Yes	Yes	Yes	
,('50006', 'Work Order Header', '1100', 'Check Date', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	1100	Check Date					Yes	Yes	Yes	
,('50006', 'Work Order Header', '1110', 'Check User', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	1110	Check User					Yes	Yes	Yes	
,('50006', 'Work Order Header', '5010', 'Do Not Copy Forward', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	5010	Do Not Copy Forward					Yes	Yes	Yes	
,('50006', 'Work Order Header', '5020', 'Variance', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	5020	Variance					Yes	Yes	Yes	
,('50006', 'Work Order Header', '5030', 'Travel No.', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	5030	Travel No.					Yes	Yes	Yes	
,('50006', 'Work Order Header', '5050', 'Travel Needs Booking', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	5050	Travel Needs Booking					Yes	Yes	Yes	
,('50006', 'Work Order Header', '6000', 'Tech Assignment Override', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	6000	Tech Assignment Override					Yes	Yes	Yes	
,('50006', 'Work Order Header', '6010', 'Tech Assignment Reason Code', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	6010	Tech Assignment Reason Code					Yes	Yes	Yes	
,('50006', 'Work Order Header', '6020', 'tech_assign_mgr_code', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	6020	tech_assign_mgr_code					Yes	Yes	Yes	
,('50006', 'Work Order Header', '6030', 'travel_status', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	6030	travel_status					Yes	Yes	Yes	
,('50006', 'Work Order Header', '6040', 'received_date', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	6040	received_date					Yes	Yes	Yes	
,('50006', 'Work Order Header', '6050', 'plan_approved_by', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	6050	plan_approved_by					Yes	Yes	Yes	
,('50006', 'Work Order Header', '6060', 'plan_approved_date', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	6060	plan_approved_date					Yes	Yes	Yes	
,('50006', 'Work Order Header', '6090', 'Warning', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	6090	Warning					Yes	Yes	Yes	
,('50006', 'Work Order Header', '6091', 'warning_reason', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	6091	warning_reason					Yes	Yes	Yes	
,('50006', 'Work Order Header', '6092', 'warning_chkd_date', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	6092	warning_chkd_date					Yes	Yes	Yes	
,('50006', 'Work Order Header', '6093', 'warning_chkd_by', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	6093	warning_chkd_by					Yes	Yes	Yes	
,('50006', 'Work Order Header', '6094', 'mgr_error_override', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	6094	mgr_error_override					Yes	Yes	Yes	
,('50006', 'Work Order Header', '6095', 'mgr_error_user', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	6095	mgr_error_user					Yes	Yes	Yes	
,('50006', 'Work Order Header', '6096', 'mgr_error_date', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	6096	mgr_error_date					Yes	Yes	Yes	
,('50006', 'Work Order Header', '7000', 'Date Shipped', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	7000	Date Shipped					Yes	Yes	Yes	
,('50006', 'Work Order Header', '7001', 'Date Returned', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	7001	Date Returned					Yes	Yes	Yes	
,('50006', 'Work Order Header', '7020', 'Contract No.', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	7020	Contract No.					Yes	Yes	Yes	
,('50006', 'Work Order Header', '7021', 'Contract Set Date', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	7021	Contract Set Date					Yes	Yes	Yes	
,('50006', 'Work Order Header', '7030', 'Retain Prior Device', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	7030	Retain Prior Device					Yes	Yes	Yes	
,('50006', 'Work Order Header', '7031', 'Prior Device Reassigned', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	7031	Prior Device Reassigned					Yes	Yes	Yes	
,('50006', 'Work Order Header', '7032', 'Shipping WO Note', 'Yes', 'Yes', 'Yes') --	50006	Work Order Header	7032	Shipping WO Note					Yes	Yes	Yes	
--												
--			50007	Work Order Customers					Some Fields	Some Fields	Some Fields	
--			Field No.	Field Caption								
,('50007', 'Work Order Customers', '10', 'Work Order No.', 'Yes', 'Yes', 'Yes') --	50007	Work Order Customers	10	Work Order No.					Yes	Yes	Yes	
,('50007', 'Work Order Customers', '30', 'Customer No.', 'Yes', 'Yes', 'Yes') --	50007	Work Order Customers	30	Customer No.					Yes	Yes	Yes	
,('50007', 'Work Order Customers', '40', 'Customer Name', 'Yes', 'Yes', 'Yes') --	50007	Work Order Customers	40	Customer Name					Yes	Yes	Yes	
,('50007', 'Work Order Customers', '50', 'Bill-to Customer No.', 'Yes', 'Yes', 'Yes') --	50007	Work Order Customers	50	Bill-to Customer No.					Yes	Yes	Yes	
,('50007', 'Work Order Customers', '60', 'Bill-to Customer Name', 'Yes', 'Yes', 'Yes') --	50007	Work Order Customers	60	Bill-to Customer Name					Yes	Yes	Yes	
,('50007', 'Work Order Customers', '80', 'Blank Hearing Cards', 'Yes', 'Yes', 'Yes') --	50007	Work Order Customers	80	Blank Hearing Cards					Yes	Yes	Yes	
,('50007', 'Work Order Customers', '90', 'Spanish Preprinted Cards Required', 'Yes', 'Yes', 'Yes') --	50007	Work Order Customers	90	Spanish Preprinted Cards Required					Yes	Yes	Yes	
,('50007', 'Work Order Customers', '100', 'Confirm Sent', 'Yes', 'Yes', 'Yes') --	50007	Work Order Customers	100	Confirm Sent					Yes	Yes	Yes	
,('50007', 'Work Order Customers', '110', 'Prep Sent', 'Yes', 'Yes', 'Yes') --	50007	Work Order Customers	110	Prep Sent					Yes	Yes	Yes	
,('50007', 'Work Order Customers', '130', 'Prep Note', 'Yes', 'Yes', 'Yes') --	50007	Work Order Customers	130	Prep Note					Yes	Yes	Yes	
,('50007', 'Work Order Customers', '140', 'RC Questionnaires', 'Yes', 'Yes', 'Yes') --	50007	Work Order Customers	140	RC Questionnaires					Yes	Yes	Yes	
,('50007', 'Work Order Customers', '150', 'Confirm Letter', 'Yes', 'Yes', 'Yes') --	50007	Work Order Customers	150	Confirm Letter					Yes	Yes	Yes	
,('50007', 'Work Order Customers', '160', 'Communicate To', 'Yes', 'Yes', 'Yes') --	50007	Work Order Customers	160	Communicate To					Yes	Yes	Yes	
,('50007', 'Work Order Customers', '170', 'Sent To AA', 'Yes', 'Yes', 'Yes') --	50007	Work Order Customers	170	Sent To AA					Yes	Yes	Yes	
,('50007', 'Work Order Customers', '180', 'Customer PO', 'Yes', 'Yes', 'Yes') --	50007	Work Order Customers	180	Customer PO					Yes	Yes	Yes	
,('50007', 'Work Order Customers', '190', 'Confirm Call', 'Yes', 'Yes', 'Yes') --	50007	Work Order Customers	190	Confirm Call					Yes	Yes	Yes	
,('50007', 'Work Order Customers', '200', 'Caller ID', 'Yes', 'Yes', 'Yes') --	50007	Work Order Customers	200	Caller ID					Yes	Yes	Yes	
,('50007', 'Work Order Customers', '210', 'Date Call Checked', 'Yes', 'Yes', 'Yes') --	50007	Work Order Customers	210	Date Call Checked					Yes	Yes	Yes	
,('50007', 'Work Order Customers', '220', 'WO Disposition Date', 'Yes', 'Yes', 'Yes') --	50007	Work Order Customers	220	WO Disposition Date					Yes	Yes	Yes	
,('50007', 'Work Order Customers', '230', 'WO Disposition User ID', 'Yes', 'Yes', 'Yes') --	50007	Work Order Customers	230	WO Disposition User ID					Yes	Yes	Yes	
,('50007', 'Work Order Customers', '240', 'General HQ', 'Yes', 'Yes', 'Yes') --	50007	Work Order Customers	240	General HQ					Yes	Yes	Yes	
,('50007', 'Work Order Customers', '250', 'Worker HQ', 'Yes', 'Yes', 'Yes') --	50007	Work Order Customers	250	Worker HQ					Yes	Yes	Yes	
,('50007', 'Work Order Customers', '270', 'Dot Book', 'Yes', 'Yes', 'Yes') --	50007	Work Order Customers	270	Dot Book					Yes	Yes	Yes	
,('50007', 'Work Order Customers', '280', 'Hearing Booklet', 'Yes', 'Yes', 'Yes') --	50007	Work Order Customers	280	Hearing Booklet					Yes	Yes	Yes	
,('50007', 'Work Order Customers', '290', 'OC Med Ques', 'Yes', 'Yes', 'Yes') --	50007	Work Order Customers	290	OC Med Ques					Yes	Yes	Yes	
,('50007', 'Work Order Customers', '300', 'Span Hear Bklt', 'Yes', 'Yes', 'Yes') --	50007	Work Order Customers	300	Span Hear Bklt					Yes	Yes	Yes	
,('50007', 'Work Order Customers', '310', 'Span RC Quest', 'Yes', 'Yes', 'Yes') --	50007	Work Order Customers	310	Span RC Quest					Yes	Yes	Yes	
,('50007', 'Work Order Customers', '330', 'Span OC Quest', 'Yes', 'Yes', 'Yes') --	50007	Work Order Customers	330	Span OC Quest					Yes	Yes	Yes	
,('50007', 'Work Order Customers', '331', 'post_confirm', 'Yes', 'Yes', 'Yes') --	50007	Work Order Customers	331	post_confirm					Yes	Yes	Yes	
,('50007', 'Work Order Customers', '340', 'post_caller', 'Yes', 'Yes', 'Yes') --	50007	Work Order Customers	340	post_caller					Yes	Yes	Yes	
,('50007', 'Work Order Customers', '341', 'post_checked', 'Yes', 'Yes', 'Yes') --	50007	Work Order Customers	341	post_checked					Yes	Yes	Yes	
--												
--			50012	Work Order Line					Some Fields	Some Fields	Some Fields	
--			Field No.	Field Caption								
,('50012', 'Work Order Line', '10', 'Work Order No.', 'Yes', 'Yes', 'Yes') --	50012	Work Order Line	10	Work Order No.					Yes	Yes	Yes	
,('50012', 'Work Order Line', '20', 'Line No.', 'Yes', 'Yes', 'Yes') --	50012	Work Order Line	20	Line No.					Yes	Yes	Yes	
,('50012', 'Work Order Line', '30', 'Type', 'Yes', 'Yes', 'Yes') --	50012	Work Order Line	30	Type					Yes	Yes	Yes	
,('50012', 'Work Order Line', '40', 'No.', 'Yes', 'Yes', 'Yes') --	50012	Work Order Line	40	No.					Yes	Yes	Yes	
,('50012', 'Work Order Line', '60', 'Shift Code', 'Yes', 'Yes', 'Yes') --	50012	Work Order Line	60	Shift Code					Yes	Yes	Yes	
,('50012', 'Work Order Line', '80', 'Quantity', 'Yes', 'Yes', 'Yes') --	50012	Work Order Line	80	Quantity					Yes	Yes	Yes	
,('50012', 'Work Order Line', '90', 'Unit of Measure', 'Yes', 'Yes', 'Yes') --	50012	Work Order Line	90	Unit of Measure					Yes	Yes	Yes	
,('50012', 'Work Order Line', '110', 'Price', 'Yes', 'Yes', 'Yes') --	50012	Work Order Line	110	Price					Yes	Yes	Yes	
,('50012', 'Work Order Line', '120', 'Amount', 'Yes', 'Yes', 'Yes') --	50012	Work Order Line	120	Amount					Yes	Yes	Yes	
,('50012', 'Work Order Line', '130', 'Service Order No.', 'Yes', 'Yes', 'Yes') --	50012	Work Order Line	130	Service Order No.					Yes	Yes	Yes	
,('50012', 'Work Order Line', '140', 'Service Order Line', 'Yes', 'Yes', 'Yes') --	50012	Work Order Line	140	Service Order Line					Yes	Yes	Yes	
,('50012', 'Work Order Line', '150', 'Customer No.', 'Yes', 'Yes', 'Yes') --	50012	Work Order Line	150	Customer No.					Yes	Yes	Yes	
,('50012', 'Work Order Line', '160', 'Customer Name', 'Yes', 'Yes', 'Yes') --	50012	Work Order Line	160	Customer Name					Yes	Yes	Yes	
,('50012', 'Work Order Line', '170', 'No. Sold', 'Yes', 'Yes', 'Yes') --	50012	Work Order Line	170	No. Sold					Yes	Yes	Yes	
,('50012', 'Work Order Line', '180', 'No. Scheduled', 'Yes', 'Yes', 'Yes') --	50012	Work Order Line	180	No. Scheduled					Yes	Yes	Yes	
,('50012', 'Work Order Line', '190', 'No. Serviced', 'Yes', 'Yes', 'Yes') --	50012	Work Order Line	190	No. Serviced					Yes	Yes	Yes	
,('50012', 'Work Order Line', '200', 'Description', 'Yes', 'Yes', 'Yes') --	50012	Work Order Line	200	Description					Yes	Yes	Yes	
,('50012', 'Work Order Line', '210', 'Billing Option', 'Yes', 'Yes', 'Yes') --	50012	Work Order Line	210	Billing Option					Yes	Yes	Yes	
,('50012', 'Work Order Line', '220', 'No. Completed', 'Yes', 'Yes', 'Yes') --	50012	Work Order Line	220	No. Completed					Yes	Yes	Yes	
,('50012', 'Work Order Line', '240', 'Shift Date', 'Yes', 'Yes', 'Yes') --	50012	Work Order Line	240	Shift Date					Yes	Yes	Yes	
,('50012', 'Work Order Line', '260', 'Date Completed', 'Yes', 'Yes', 'Yes') --	50012	Work Order Line	260	Date Completed					Yes	Yes	Yes	
,('50012', 'Work Order Line', '270', 'Invoice No.', 'Yes', 'Yes', 'Yes') --	50012	Work Order Line	270	Invoice No.					Yes	Yes	Yes	
,('50012', 'Work Order Line', '280', 'No. Invoiced', 'Yes', 'Yes', 'Yes') --	50012	Work Order Line	280	No. Invoiced					Yes	Yes	Yes	
,('50012', 'Work Order Line', '310', 'Flow Rate', 'Yes', 'Yes', 'Yes') --	50012	Work Order Line	310	Flow Rate					Yes	Yes	Yes	
,('50012', 'Work Order Line', '320', 'Department Code', 'Yes', 'Yes', 'Yes') --	50012	Work Order Line	320	Department Code					Yes	Yes	Yes	
,('50012', 'Work Order Line', '330', 'G/L Account No.', 'Yes', 'Yes', 'Yes') --	50012	Work Order Line	330	G/L Account No.					Yes	Yes	Yes	
,('50012', 'Work Order Line', '340', 'Division Code', 'Yes', 'Yes', 'Yes') --	50012	Work Order Line	340	Division Code					Yes	Yes	Yes	
,('50012', 'Work Order Line', '350', 'Invoice Description', 'Yes', 'Yes', 'Yes') --	50012	Work Order Line	350	Invoice Description					Yes	Yes	Yes	
,('50012', 'Work Order Line', '370', 'Check Price', 'Yes', 'Yes', 'Yes') --	50012	Work Order Line	370	Check Price					Yes	Yes	Yes	
,('50012', 'Work Order Line', '380', 'Invoice Ready', 'Yes', 'Yes', 'Yes') --	50012	Work Order Line	380	Invoice Ready					Yes	Yes	Yes	
,('50012', 'Work Order Line', '381', 'No. Received', 'Yes', 'Yes', 'Yes') --	50012	Work Order Line	381	No. Received					Yes	Yes	Yes	
,('50012', 'Work Order Line', '382', 'Received Date', 'Yes', 'Yes', 'Yes') --	50012	Work Order Line	382	Received Date					Yes	Yes	Yes	
,('50012', 'Work Order Line', '385', 'dcp_override', 'Yes', 'Yes', 'Yes') --	50012	Work Order Line	385	dcp_override					Yes	Yes	Yes	
,('50012', 'Work Order Line', '386', 'Billable Amount', 'Yes', 'Yes', 'Yes') --	50012	Work Order Line	386	Billable Amount					Yes	Yes	Yes	
,('50012', 'Work Order Line', '387', 'Billable Amount Incl. Tax', 'Yes', 'Yes', 'Yes') --	50012	Work Order Line	387	Billable Amount Incl. Tax					Yes	Yes	Yes	
,('50012', 'Work Order Line', '388', 'Billable VAT Amount', 'Yes', 'Yes', 'Yes') --	50012	Work Order Line	388	Billable VAT Amount					Yes	Yes	Yes	
--												
--			50024	Contract					Some Fields	Some Fields	Some Fields	
--			Field No.	Field Caption								
,('50024', 'Contract', '110', 'Customer No.', 'Yes', 'Yes', 'Yes') --	50024	Contract	110	Customer No.					Yes	Yes	Yes	
,('50024', 'Contract', '120', 'Start Date', 'Yes', 'Yes', 'Yes') --	50024	Contract	120	Start Date					Yes	Yes	Yes	
,('50024', 'Contract', '130', 'End Date', 'Yes', 'Yes', 'Yes') --	50024	Contract	130	End Date					Yes	Yes	Yes	
,('50024', 'Contract', '140', 'Contract Type', 'Yes', 'Yes', 'Yes') --	50024	Contract	140	Contract Type					Yes	Yes	Yes	
,('50024', 'Contract', '160', 'Date Signed', 'Yes', 'Yes', 'Yes') --	50024	Contract	160	Date Signed					Yes	Yes	Yes	
,('50024', 'Contract', '180', 'Price Increase', 'Yes', 'Yes', 'Yes') --	50024	Contract	180	Price Increase					Yes	Yes	Yes	
,('50024', 'Contract', '190', 'Cancellation Clause', 'Yes', 'Yes', 'Yes') --	50024	Contract	190	Cancellation Clause					Yes	Yes	Yes	
,('50024', 'Contract', '200', 'Renewal', 'Yes', 'Yes', 'Yes') --	50024	Contract	200	Renewal					Yes	Yes	Yes	
,('50024', 'Contract', '220', 'Prior Contract No.', 'Yes', 'Yes', 'Yes') --	50024	Contract	220	Prior Contract No.					Yes	Yes	Yes	
,('50024', 'Contract', '230', 'Salesperson', 'Yes', 'Yes', 'Yes') --	50024	Contract	230	Salesperson					Yes	Yes	Yes	
,('50024', 'Contract', '260', 'Current Year', 'Yes', 'Yes', 'Yes') --	50024	Contract	260	Current Year					Yes	Yes	Yes	
,('50024', 'Contract', '270', 'Total Years', 'Yes', 'Yes', 'Yes') --	50024	Contract	270	Total Years					Yes	Yes	Yes	
,('50024', 'Contract', '280', 'Locked', 'Yes', 'Yes', 'Yes') --	50024	Contract	280	Locked					Yes	Yes	Yes	
,('50024', 'Contract', '300', 'Closed', 'Yes', 'Yes', 'Yes') --	50024	Contract	300	Closed					Yes	Yes	Yes	
,('50024', 'Contract', '310', 'Regular Hours', 'Yes', 'Yes', 'Yes') --	50024	Contract	310	Regular Hours					Yes	Yes	Yes	
,('50024', 'Contract', '320', 'Half Day Hours', 'Yes', 'Yes', 'Yes') --	50024	Contract	320	Half Day Hours					Yes	Yes	Yes	
,('50024', 'Contract', '330', 'Increase Percent', 'Yes', 'Yes', 'Yes') --	50024	Contract	330	Increase Percent					Yes	Yes	Yes	
,('50024', 'Contract', '340', 'Global Company PO', 'Yes', 'Yes', 'Yes') --	50024	Contract	340	Global Company PO					Yes	Yes	Yes	
,('50024', 'Contract', '350', 'Facility PO Req.', 'Yes', 'Yes', 'Yes') --	50024	Contract	350	Facility PO Req.					Yes	Yes	Yes	
,('50024', 'Contract', '360', 'Pricing Date', 'Yes', 'Yes', 'Yes') --	50024	Contract	360	Pricing Date					Yes	Yes	Yes	
,('50024', 'Contract', '370', 'Pricing Change Target Date', 'Yes', 'Yes', 'Yes') --	50024	Contract	370	Pricing Change Target Date					Yes	Yes	Yes	
,('50024', 'Contract', '390', 'Hyperlink', 'Yes', 'Yes', 'Yes') --	50024	Contract	390	Hyperlink					Yes	Yes	Yes	
,('50024', 'Contract', '410', 'Contract Scrubbed', 'Yes', 'Yes', 'Yes') --	50024	Contract	410	Contract Scrubbed					Yes	Yes	Yes	
,('50024', 'Contract', '411', 'Company Contract No.', 'Yes', 'Yes', 'Yes') --	50024	Contract	411	Company Contract No.					Yes	Yes	Yes	
,('50024', 'Contract', '420', 'Contract Status', 'Yes', 'Yes', 'Yes') --	50024	Contract	420	Contract Status					Yes	Yes	Yes	
,('50024', 'Contract', '421', 'third_party', 'Yes', 'Yes', 'Yes') --	50024	Contract	421	third_party					Yes	Yes	Yes	
--												
--			50025	Pricing					Some Fields	Some Fields	Some Fields	
--			Field No.	Field Caption								
,('50025', 'Pricing', '100', 'Contract No.', 'Yes', 'Yes', 'Yes') --	50025	Pricing	100	Contract No.					Yes	Yes	Yes	
,('50025', 'Pricing', '110', 'Product Type', 'Yes', 'Yes', 'Yes') --	50025	Pricing	110	Product Type					Yes	Yes	Yes	
,('50025', 'Pricing', '120', 'Product No.', 'Yes', 'Yes', 'Yes') --	50025	Pricing	120	Product No.					Yes	Yes	Yes	
,('50025', 'Pricing', '130', 'Line No.', 'Yes', 'Yes', 'Yes') --	50025	Pricing	130	Line No.					Yes	Yes	Yes	
,('50025', 'Pricing', '140', 'Price', 'Yes', 'Yes', 'Yes') --	50025	Pricing	140	Price					Yes	Yes	Yes	
,('50025', 'Pricing', '150', 'Qty Low', 'Yes', 'Yes', 'Yes') --	50025	Pricing	150	Qty Low					Yes	Yes	Yes	
,('50025', 'Pricing', '160', 'Qty High', 'Yes', 'Yes', 'Yes') --	50025	Pricing	160	Qty High					Yes	Yes	Yes	
,('50025', 'Pricing', '180', 'minimum', 'Yes', 'Yes', 'Yes') --	50025	Pricing	180	minimum					Yes	Yes	Yes	
--												
--			50032	travel					Some Fields	Some Fields	Some Fields	
--			Field No.	Field Caption								
,('50032', 'travel', '100', 'Travel No.', 'Yes', 'Yes', 'Yes') --	50032	travel	100	Travel No.					Yes	Yes	Yes	
,('50032', 'travel', '1500', 'Travel Status', 'Yes', 'Yes', 'Yes') --	50032	travel	1500	Travel Status					Yes	Yes	Yes	
,('50032', 'travel', '2400', 'Approved', 'Yes', 'Yes', 'Yes') --	50032	travel	2400	Approved					Yes	Yes	Yes	
--												
--			50034	Per Diem					Some Fields	Some Fields	Some Fields	
--			Field No.	Field Caption								
,('50034', 'Per Diem', '300', 'Breakfast', 'Yes', 'Yes', 'Yes') --	50034	Per Diem	300	Breakfast					Yes	Yes	Yes	
,('50034', 'Per Diem', '400', 'Lunch', 'Yes', 'Yes', 'Yes') --	50034	Per Diem	400	Lunch					Yes	Yes	Yes	
,('50034', 'Per Diem', '500', 'Dinner', 'Yes', 'Yes', 'Yes') --	50034	Per Diem	500	Dinner					Yes	Yes	Yes	
,('50034', 'Per Diem', '600', 'Lodging', 'Yes', 'Yes', 'Yes') --	50034	Per Diem	600	Lodging					Yes	Yes	Yes	
,('50034', 'Per Diem', '700', 'comment', 'Yes', 'Yes', 'Yes') --	50034	Per Diem	700	comment					Yes	Yes	Yes	
,('50034', 'Per Diem', '800', 'breakfast_actual', 'Yes', 'Yes', 'Yes') --	50034	Per Diem	800	breakfast_actual					Yes	Yes	Yes	
,('50034', 'Per Diem', '900', 'lunch_actual', 'Yes', 'Yes', 'Yes') --	50034	Per Diem	900	lunch_actual					Yes	Yes	Yes	
,('50034', 'Per Diem', '1000', 'dinner_actual', 'Yes', 'Yes', 'Yes') --	50034	Per Diem	1000	dinner_actual					Yes	Yes	Yes	
,('50034', 'Per Diem', '1100', 'lodging_actual', 'Yes', 'Yes', 'Yes') --	50034	Per Diem	1100	lodging_actual					Yes	Yes	Yes	
,('50034', 'Per Diem', '1200', 'reason_code', 'Yes', 'Yes', 'Yes') --	50034	Per Diem	1200	reason_code					Yes	Yes	Yes	
,('50034', 'Per Diem', '1600', 'breakfast_not_paid', 'Yes', 'Yes', 'Yes') --	50034	Per Diem	1600	breakfast_not_paid					Yes	Yes	Yes	
,('50034', 'Per Diem', '1700', 'lunch_not_paid', 'Yes', 'Yes', 'Yes') --	50034	Per Diem	1700	lunch_not_paid					Yes	Yes	Yes	
,('50034', 'Per Diem', '1800', 'dinner_not_paid', 'Yes', 'Yes', 'Yes') --	50034	Per Diem	1800	dinner_not_paid					Yes	Yes	Yes	
--												
--			50048	region_rule					Some Fields	Some Fields	Some Fields	
--			Field No.	Field Caption								
,('50048', 'region_rule', '200', 'Rule', 'Yes', 'Yes', 'Yes') --	50048	region_rule	200	Rule					Yes	Yes	Yes	
,('50048', 'region_rule', '400', 'target_priority', 'Yes', 'Yes', 'Yes') --	50048	region_rule	400	target_priority					Yes	Yes	Yes	
--												
--			50049	region_mgmt					Some Fields	Some Fields	Some Fields	
--			Field No.	Field Caption								
,('50049', 'region_mgmt', '120', 'Name', 'Yes', 'Yes', 'Yes') --	50049	region_mgmt	120	Name					Yes	Yes	Yes	
,('50049', 'region_mgmt', '130', 'Type', 'Yes', 'Yes', 'Yes') --	50049	region_mgmt	130	Type					Yes	Yes	Yes	
,('50049', 'region_mgmt', '150', 'Productivity', 'Yes', 'Yes', 'Yes') --	50049	region_mgmt	150	Productivity					Yes	Yes	Yes	
,('50049', 'region_mgmt', '160', 'Start', 'Yes', 'Yes', 'Yes') --	50049	region_mgmt	160	Start					Yes	Yes	Yes	
,('50049', 'region_mgmt', '170', 'Stop', 'Yes', 'Yes', 'Yes') --	50049	region_mgmt	170	Stop					Yes	Yes	Yes	
,('50049', 'region_mgmt', '200', 'AA', 'Yes', 'Yes', 'Yes') --	50049	region_mgmt	200	AA					Yes	Yes	Yes	
--												
--			50067	EXM_SaluxCustomerProgram					Some Fields	Some Fields	Some Fields	
--			Field No.	Field Caption								
,('50067', 'EXM_SaluxCustomerProgram', '30', 'Customer No', 'Yes', 'Yes', 'Yes') --	50067	EXM_SaluxCustomerProgram	30	Customer No					Yes	Yes	Yes	
,('50067', 'EXM_SaluxCustomerProgram', '40', 'Program Contact No.', 'Yes', 'Yes', 'Yes') --	50067	EXM_SaluxCustomerProgram	40	Program Contact No.					Yes	Yes	Yes	
,('50067', 'EXM_SaluxCustomerProgram', '50', 'Ship-to Contact No.', 'Yes', 'Yes', 'Yes') --	50067	EXM_SaluxCustomerProgram	50	Ship-to Contact No.					Yes	Yes	Yes	
,('50067', 'EXM_SaluxCustomerProgram', '52', 'Address', 'Yes', 'Yes', 'Yes') --	50067	EXM_SaluxCustomerProgram	52	Address					Yes	Yes	Yes	
,('50067', 'EXM_SaluxCustomerProgram', '53', 'Address Line2', 'Yes', 'Yes', 'Yes') --	50067	EXM_SaluxCustomerProgram	53	Address Line2					Yes	Yes	Yes	
,('50067', 'EXM_SaluxCustomerProgram', '54', 'City', 'Yes', 'Yes', 'Yes') --	50067	EXM_SaluxCustomerProgram	54	City					Yes	Yes	Yes	
,('50067', 'EXM_SaluxCustomerProgram', '55', 'Country', 'Yes', 'Yes', 'Yes') --	50067	EXM_SaluxCustomerProgram	55	Country					Yes	Yes	Yes	
,('50067', 'EXM_SaluxCustomerProgram', '56', 'Post Code', 'Yes', 'Yes', 'Yes') --	50067	EXM_SaluxCustomerProgram	56	Post Code					Yes	Yes	Yes	
,('50067', 'EXM_SaluxCustomerProgram', '57', 'State', 'Yes', 'Yes', 'Yes') --	50067	EXM_SaluxCustomerProgram	57	State					Yes	Yes	Yes	
,('50067', 'EXM_SaluxCustomerProgram', '58', 'Ship To Alternate Address', 'Yes', 'Yes', 'Yes') --	50067	EXM_SaluxCustomerProgram	58	Ship To Alternate Address					Yes	Yes	Yes	
,('50067', 'EXM_SaluxCustomerProgram', '60', 'Tele Tech Enabled', 'Yes', 'Yes', 'Yes') --	50067	EXM_SaluxCustomerProgram	60	Tele Tech Enabled					Yes	Yes	Yes	
,('50067', 'EXM_SaluxCustomerProgram', '70', 'Tier Level', 'Yes', 'Yes', 'Yes') --	50067	EXM_SaluxCustomerProgram	70	Tier Level					Yes	Yes	Yes	
,('50067', 'EXM_SaluxCustomerProgram', '75', 'Included Hearing Test Count', 'Yes', 'Yes', 'Yes') --	50067	EXM_SaluxCustomerProgram	75	Included Hearing Test Count					Yes	Yes	Yes	
,('50067', 'EXM_SaluxCustomerProgram', '80', 'Work Order No.', 'Yes', 'Yes', 'Yes') --	50067	EXM_SaluxCustomerProgram	80	Work Order No.					Yes	Yes	Yes	
,('50067', 'EXM_SaluxCustomerProgram', '90', 'Authorized To Proceed', 'Yes', 'Yes', 'Yes') --	50067	EXM_SaluxCustomerProgram	90	Authorized To Proceed					Yes	Yes	Yes	
,('50067', 'EXM_SaluxCustomerProgram', '95', 'Credit Card on File', 'Yes', 'Yes', 'Yes') --	50067	EXM_SaluxCustomerProgram	95	Credit Card on File					Yes	Yes	Yes	
,('50067', 'EXM_SaluxCustomerProgram', '96', 'Signed Contract Rcvd', 'Yes', 'Yes', 'Yes') --	50067	EXM_SaluxCustomerProgram	96	Signed Contract Rcvd					Yes	Yes	Yes	
,('50067', 'EXM_SaluxCustomerProgram', '100', 'Start Date', 'Yes', 'Yes', 'Yes') --	50067	EXM_SaluxCustomerProgram	100	Start Date					Yes	Yes	Yes	
,('50067', 'EXM_SaluxCustomerProgram', '110', 'End Date', 'Yes', 'Yes', 'Yes') --	50067	EXM_SaluxCustomerProgram	110	End Date					Yes	Yes	Yes	
,('50067', 'EXM_SaluxCustomerProgram', '111', 'Months To Reschedule', 'Yes', 'Yes', 'Yes') --	50067	EXM_SaluxCustomerProgram	111	Months To Reschedule					Yes	Yes	Yes	
,('50067', 'EXM_SaluxCustomerProgram', '112', 'Termination Code', 'Yes', 'Yes', 'Yes') --	50067	EXM_SaluxCustomerProgram	112	Termination Code					Yes	Yes	Yes	
,('50067', 'EXM_SaluxCustomerProgram', '113', 'Date Termination Set', 'Yes', 'Yes', 'Yes') --	50067	EXM_SaluxCustomerProgram	113	Date Termination Set					Yes	Yes	Yes	
,('50067', 'EXM_SaluxCustomerProgram', '115', 'Prior Program', 'Yes', 'Yes', 'Yes') --	50067	EXM_SaluxCustomerProgram	115	Prior Program					Yes	Yes	Yes	
,('50067', 'EXM_SaluxCustomerProgram', '200', 'Hold For Hx Data', 'Yes', 'Yes', 'Yes') --	50067	EXM_SaluxCustomerProgram	200	Hold For Hx Data					Yes	Yes	Yes	
,('50067', 'EXM_SaluxCustomerProgram', '201', 'Hold For Hx Data Date', 'Yes', 'Yes', 'Yes') --	50067	EXM_SaluxCustomerProgram	201	Hold For Hx Data Date					Yes	Yes	Yes	
,('50067', 'EXM_SaluxCustomerProgram', '202', 'Hold For Hx Data By', 'Yes', 'Yes', 'Yes') --	50067	EXM_SaluxCustomerProgram	202	Hold For Hx Data By					Yes	Yes	Yes	
,('50067', 'EXM_SaluxCustomerProgram', '210', 'Clear Hx Data Hold', 'Yes', 'Yes', 'Yes') --	50067	EXM_SaluxCustomerProgram	210	Clear Hx Data Hold					Yes	Yes	Yes	
,('50067', 'EXM_SaluxCustomerProgram', '211', 'Clear Hx Data Hold Date', 'Yes', 'Yes', 'Yes') --	50067	EXM_SaluxCustomerProgram	211	Clear Hx Data Hold Date					Yes	Yes	Yes	
,('50067', 'EXM_SaluxCustomerProgram', '212', 'Clear Hx Data Hold By', 'Yes', 'Yes', 'Yes') --	50067	EXM_SaluxCustomerProgram	212	Clear Hx Data Hold By					Yes	Yes	Yes	
,('50067', 'EXM_SaluxCustomerProgram', '300', 'Return For Contract Review', 'Yes', 'Yes', 'Yes') --	50067	EXM_SaluxCustomerProgram	300	Return For Contract Review					Yes	Yes	Yes	
,('50067', 'EXM_SaluxCustomerProgram', '301', 'Return For K Review Date', 'Yes', 'Yes', 'Yes') --	50067	EXM_SaluxCustomerProgram	301	Return For K Review Date					Yes	Yes	Yes	
,('50067', 'EXM_SaluxCustomerProgram', '302', 'Return For K Review By', 'Yes', 'Yes', 'Yes') --	50067	EXM_SaluxCustomerProgram	302	Return For K Review By					Yes	Yes	Yes	
,('50067', 'EXM_SaluxCustomerProgram', '303', 'Contract Review Date', 'Yes', 'Yes', 'Yes') --	50067	EXM_SaluxCustomerProgram	303	Contract Review Date					Yes	Yes	Yes	
,('50067', 'EXM_SaluxCustomerProgram', '304', 'Contract Review By', 'Yes', 'Yes', 'Yes') --	50067	EXM_SaluxCustomerProgram	304	Contract Review By					Yes	Yes	Yes	
) F ([Table No.], [Table Caption], [Field No.], [Field Caption], [Log Insertion], [Log Modification], [Log Deletion])



select	ce.[Entry No_]
		, case 
			when ce.[Type of Change] = 0 then 'INSERT'
			when ce.[Type of Change] = 1 then 'UPDATE'
			when ce.[Type of Change] = 2 then 'DELETE'
			else '' end as ChangeType
		, o.name
		, F.[Field Caption]
		, CE.[Primary Key Field 1 Value] WO_NO 
		, woh.service_type
		--, woh.status
		--, woh.Invoiced, woh.date_invoiced, woh.[Service Start Date], woh.[Service End Date]
		, woh.[Account Administrator]
		, [Primary Key Field 2 Value] WOL_NO
		--,  [Primary Key Field 3 Value] 
		, [Field No_]
		, [Old Value], [New Value]
		, [user id]
		, dateadd(hour, - 5, [Date and Time] ) ChangeDateTime
		, ce.* 

--select CE.[Primary Key Field 1 Value]
From [Examinetics$Change Log Entry] ce
	join (select * From Object where Type = 1) O on o.id = ce.[Table No_]
	left outer join #FIELDS F  on F.[Table No.] = ce.[Table No_] and f.[Field No.] = ce.[Field No_]
	left outer join [Examinetics$Work Order Header] woh on woh.no_ = ce.[Primary Key Field 1 Value]
where (		ce.[Table No_] = '50004' -- RSE 
		or	ce.[Table No_] = '50005' -- SSER REPORT
		or	ce.[Table No_] = '50006' -- WOH
		or	ce.[Table No_] = '50007' -- WOC
		or	ce.[Table No_] = '50012' -- WOL
		)
	and [Primary Key Field 1 Value] = '708543' -- '610550' 
	--and ce.[Field No_] = 6040
	--and woh.service_type in ('audio', 'audio nt') 
--group by  CE.[Primary Key Field 1 Value]
--having count(*) > 1
	--and  F.[Field Caption] is null
	--and [New Value] = 'CANCELLED'
	--and ce.[Table No_] = '50006'
	--AND F.[Field Caption] = 'Price'
	--AND (F.[Field Caption] in ('Customer No.') or F.[Field Caption] in ('Customer Name'))
	--AND F.[Field Caption] = 'Status'
	--AND [Primary Key Field 2 Value]  IN (10000)
	--AND [Primary Key Field 3 Value] IN (50000, 60000, 70000, 80000, 90000)
	--and dateadd(hour, - 5, [Date and Time] ) > '11/8/2022'
order by dateadd(hour, - 5, [Date and Time]) desc, ce.[Field No_]
--order by dateadd(hour, - 5, [Date and Time]) desc


--select top 100 * from [Examinetics$EXM_ChangeLog] where tableNo = 690202  order by changeDateTime desc


--, ('50007',	'Work Order Customers',	'30',	'Customer No.',	'Yes',	'',	'Yes')
--, ('50007',	'Work Order Customers',	'40',	'Customer Name',	'Yes',	'',	'Yes')
--, ('50007',	'Work Order Customers',	'80',	'Blank Hearing Cards',	'Yes',	'',	'Yes')
--, ('50007',	'Work Order Customers',	'90',	'Spanish Preprinted Cards Required',	'Yes',	'',	'Yes')
--, ('50007',	'Work Order Customers',	'140',	'RC Questionnaires',	'Yes',	'',	'Yes')
--, ('50007',	'Work Order Customers',	'160',	'Communicate To',	'Yes',	'',	'Yes')
--, ('50007',	'Work Order Customers',	'240',	'General HQ',	'Yes',	'',	'Yes')
--, ('50007',	'Work Order Customers',	'250',	'Worker HQ',	'Yes',	'',	'Yes')
--, ('50007',	'Work Order Customers',	'270',	'Dot Book',	'Yes',	'',	'Yes')
--, ('50007',	'Work Order Customers',	'280',	'Hearing Booklet',	'Yes',	'',	'Yes')
--, ('50007',	'Work Order Customers',	'290',	'OC Med Ques',	'Yes',	'',	'Yes')
--, ('50007',	'Work Order Customers',	'300',	'Span Hear Bklt',	'Yes',	'',	'Yes')
--, ('50007',	'Work Order Customers',	'310',	'Span RC Quest',	'Yes',	'',	'Yes')
--, ('50007',	'Work Order Customers',	'330',	'Span OC Quest',	'Yes',	'',	'Yes')

--select *
--from dbo.[Examinetics$work order line]
--where [Work Order No_] = '762446'
--order by  [Line No_]
----and [Line No_] = 630000

--select *
--from dbo.[Examinetics$work order header]
--where [No_] = '708124'
--select * from dbo.[Examinetics$panel] where panel_no = '00010'