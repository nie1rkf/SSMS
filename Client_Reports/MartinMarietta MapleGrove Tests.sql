select EMPLOYEE_ID, SECOND_ID, LAST_NAME, FIRST_NAME, BIRTH_DATE, ORG9_ID
from dbo.PERSONNEL
where ORG2_ID = '100813'
and ((last_name = 'ABEL' and first_name = 'CHAD' and birth_date = '03/24/1979')
 or (last_name = 'ARMSTRONG' and first_name = 'KEEGAN' and birth_date = '11/04/1988')
 or (last_name = 'ARNDT' and first_name = 'JEFFREY' and birth_date = '10/24/1983')
 or (last_name = 'ATKINSON' and first_name = 'TRAVIS' and birth_date = '07/04/1974')
 or (last_name = 'BACHMAN' and first_name = 'BRON' and birth_date = '03/04/1976')
 or (last_name = 'BALFE' and first_name = 'GARY' and birth_date = '12/29/1964')
 or (last_name = 'BAUMANN' and first_name = 'KYLE' and birth_date = '08/08/1974')
 or (last_name = 'BAZINET' and first_name = 'ROBERT' and birth_date = '11/15/1972')
 or (last_name = 'BEIER' and first_name = 'DOUGLAS' and birth_date = '05/29/1971')
 or (last_name = 'BISHOP' and first_name = 'JEFFERSON' and birth_date = '11/17/1955')
 or (last_name = 'BJORSTROM' and first_name = 'ROBERT' and birth_date = '11/22/1962')
 or (last_name = 'BJORSTROM' and first_name = 'RYAN' and birth_date = '10/13/1986')
 or (last_name = 'BRANTLEY' and first_name = 'JAY' and birth_date = '10/02/1971')
 or (last_name = 'BROOKS' and first_name = 'MURIEL' and birth_date = '09/12/1980')
 or (last_name = 'BUELOW' and first_name = 'MARC' and birth_date = '03/15/1971')
 or (last_name = 'BURKHART' and first_name = 'RODNEY' and birth_date = '06/21/1968')
 or (last_name = 'BURNER' and first_name = 'JASON' and birth_date = '11/06/1977')
 or (last_name = 'BURNS' and first_name = 'JOSEPH' and birth_date = '09/11/1985')
 or (last_name = 'BURTON' and first_name = 'MONTY' and birth_date = '05/12/1960')
 or (last_name = 'BURY' and first_name = 'CHRISTOPHER' and birth_date = '04/27/1977')
 or (last_name = 'CHAFFEE' and first_name = 'MATTHEW' and birth_date = '09/17/1986')
 or (last_name = 'CHARMOLI' and first_name = 'CASEY' and birth_date = '08/15/1990')
 or (last_name = 'CLOTHIER' and first_name = 'JAMES' and birth_date = '09/22/1966')
 or (last_name = 'CURTIS' and first_name = 'BRANDON' and birth_date = '08/28/1985')
 or (last_name = 'CYSIEWSKI' and first_name = 'LANE' and birth_date = '10/24/1960')
 or (last_name = 'DEBAERE' and first_name = 'PATRICK' and birth_date = '11/07/1990')
 or (last_name = 'DUMONCEAUX' and first_name = 'BRYAN' and birth_date = '06/07/1970')
 or (last_name = 'DURNIN' and first_name = 'TODD' and birth_date = '03/10/1992')
 or (last_name = 'EASLER' and first_name = 'JAMES' and birth_date = '02/09/1986')
 or (last_name = 'EHLENZ' and first_name = 'MICHAEL' and birth_date = '08/25/1980')
 or (last_name = 'EICH' and first_name = 'TODD' and birth_date = '08/11/1967')
 or (last_name = 'ELBERT' and first_name = 'TERRY' and birth_date = '07/17/1978')
 or (last_name = 'FIEDLER' and first_name = 'LEON' and birth_date = '05/11/1980')
 or (last_name = 'FISK' and first_name = 'CHRISTOPHER' and birth_date = '09/09/1973')
 or (last_name = 'GALL' and first_name = 'ANTHONY' and birth_date = '06/30/1989')
 or (last_name = 'GARCIA' and first_name = 'ISRAEL' and birth_date = '04/07/1973')
 or (last_name = 'GARCIA' and first_name = 'SERGIO' and birth_date = '06/27/1995')
 or (last_name = 'GEERS' and first_name = 'GREGORY' and birth_date = '10/10/1973')
 or (last_name = 'GEROLD' and first_name = 'JOSEPH' and birth_date = '08/19/1984')
 or (last_name = 'GILLESPIE' and first_name = 'GENE' and birth_date = '12/11/1959')
 or (last_name = 'GULLY' and first_name = 'JUSTIN' and birth_date = '07/22/1987')
 or (last_name = 'HANGEN' and first_name = 'KURT' and birth_date = '05/10/1961')
 or (last_name = 'HARRELSON' and first_name = 'RUSSELL' and birth_date = '07/03/1970')
 or (last_name = 'HAYES' and first_name = 'WILLIE' and birth_date = '07/19/1978')
 or (last_name = 'HEESCH' and first_name = 'KYLE' and birth_date = '01/26/1996')
 or (last_name = 'HEHR' and first_name = 'ERIC' and birth_date = '06/09/1975')
 or (last_name = 'HENDRICKSON' and first_name = 'MATTHEW' and birth_date = '12/26/1980')
 or (last_name = 'HERMAN-BURKHART' and first_name = 'HEATHER' and birth_date = '08/28/1972')
 or (last_name = 'HERMANS' and first_name = 'THOMAS' and birth_date = '01/29/1991')
 or (last_name = 'HILDEBRAND' and first_name = 'MARK' and birth_date = '11/21/1960')
 or (last_name = 'HINES' and first_name = 'RYAN' and birth_date = '06/27/1980')
 or (last_name = 'HIRSCH' and first_name = 'DODD' and birth_date = '06/16/1962')
 or (last_name = 'HITTLE' and first_name = 'DALE' and birth_date = '02/25/1981')
 or (last_name = 'HOFFMEISTER' and first_name = 'JESSE' and birth_date = '05/11/1983')
 or (last_name = 'HOOKER' and first_name = 'BRUCE' and birth_date = '10/04/1960')
 or (last_name = 'HORTON' and first_name = 'TYLER' and birth_date = '05/13/1988')
 or (last_name = 'HOUSER' and first_name = 'MICHAEL' and birth_date = '10/05/1982')
 or (last_name = 'HULTGREN' and first_name = 'BARRETT' and birth_date = '10/30/1994')
 or (last_name = 'JAGER' and first_name = 'RYAN' and birth_date = '09/26/1974')
 or (last_name = 'JAGOW' and first_name = 'KYLE' and birth_date = '07/02/1989')
 or (last_name = 'JANOVSKY' and first_name = 'JASON' and birth_date = '02/07/1986')
 or (last_name = 'JANOVSKY' and first_name = 'TIMOTHY' and birth_date = '03/04/1965')
 or (last_name = 'JERDE' and first_name = 'KENNETH' and birth_date = '01/15/1969')
 or (last_name = 'JERDE' and first_name = 'NICHOLAS' and birth_date = '02/21/1999')
 or (last_name = 'JOHNSON' and first_name = 'ADAM' and birth_date = '10/10/1973')
 or (last_name = 'JOHNSON' and first_name = 'BRANDON' and birth_date = '07/13/1972')
 or (last_name = 'JOHNSON' and first_name = 'SEAN' and birth_date = '10/17/1967')
 or (last_name = 'JUDGE' and first_name = 'THOMAS' and birth_date = '03/02/1971')
 or (last_name = 'KADEN' and first_name = 'MICHAEL' and birth_date = '07/02/1982')
 or (last_name = 'KAHLER' and first_name = 'JASON' and birth_date = '11/10/1971')
 or (last_name = 'KALINA' and first_name = 'MICHAEL' and birth_date = '03/20/1980')
 or (last_name = 'KILPATRICK' and first_name = 'KELLY' and birth_date = '08/19/1977')
 or (last_name = 'KUEHBORN' and first_name = 'ROBERT' and birth_date = '08/22/1965')
 or (last_name = 'KUNTZ' and first_name = 'GREGORY' and birth_date = '07/31/1974')
 or (last_name = 'LAAGE' and first_name = 'TRAVIS' and birth_date = '09/12/1984')
 or (last_name = 'LANDWEHR' and first_name = 'ERIC' and birth_date = '06/14/1984')
 or (last_name = 'LANGER' and first_name = 'TODD' and birth_date = '12/27/1963')
 or (last_name = 'LATHAM' and first_name = 'FORREST' and birth_date = '09/29/1977')
 or (last_name = 'LAUBIS' and first_name = 'TODD' and birth_date = '12/06/1954')
 or (last_name = 'LINDBERG' and first_name = 'DAVID' and birth_date = '01/07/1979')
 or (last_name = 'LINDGREN' and first_name = 'STEVEN' and birth_date = '05/01/1991')
 or (last_name = 'LOMMEL' and first_name = 'KEVIN' and birth_date = '07/13/1974')
 or (last_name = 'LOMMEL' and first_name = 'MICHAEL' and birth_date = '11/25/1969')
 or (last_name = 'LUNDY' and first_name = 'DUANE' and birth_date = '06/02/1974')
 or (last_name = 'LYSDAL' and first_name = 'TONY' and birth_date = '08/04/1980')
 or (last_name = 'MACDONALD' and first_name = 'BRENT' and birth_date = '09/08/1994')
 or (last_name = 'MAREK' and first_name = 'KEEGAN' and birth_date = '03/13/1991')
 or (last_name = 'MARSHIK' and first_name = 'NATHAN' and birth_date = '12/07/1995')
 or (last_name = 'MARTIN' and first_name = 'JAMES' and birth_date = '10/09/1965')
 or (last_name = 'MCCARTHY' and first_name = 'ROBERT' and birth_date = '11/09/1976')
 or (last_name = 'MCFADDEN' and first_name = 'MATTHEW' and birth_date = '04/29/1985')
 or (last_name = 'MEYER' and first_name = 'DEREK' and birth_date = '12/11/1983')
 or (last_name = 'MITCHELL' and first_name = 'JAMES' and birth_date = '11/23/1982')
 or (last_name = 'MORRISON' and first_name = 'CHRISTINA' and birth_date = '10/27/1982')
 or (last_name = 'MUELLER' and first_name = 'TIMOTHY' and birth_date = '10/17/1969')
 or (last_name = 'NEGUS' and first_name = 'JAMIE' and birth_date = '12/27/1968')
 or (last_name = 'NEITZEL' and first_name = 'RICHARD' and birth_date = '05/13/1964')
 or (last_name = 'NELSON' and first_name = 'RYAN' and birth_date = '02/15/1971')
 or (last_name = 'NIEDERKORN' and first_name = 'JEFFREY' and birth_date = '02/15/1979')
 or (last_name = 'NORDMANN' and first_name = 'JESSE' and birth_date = '02/17/1992')
 or (last_name = 'NUTTER' and first_name = 'JEREMY' and birth_date = '05/30/1974')
 or (last_name = 'OLMSCHEID' and first_name = 'STEVEN' and birth_date = '08/10/1960')
 or (last_name = 'OLSON' and first_name = 'JEREMY' and birth_date = '03/26/1976')
 or (last_name = 'OLSON' and first_name = 'PETER' and birth_date = '09/04/1968')
 or (last_name = 'PAUL' and first_name = 'BRADLEY' and birth_date = '12/31/1965')
 or (last_name = 'PETTY' and first_name = 'DONALD' and birth_date = '09/04/1969')
 or (last_name = 'PETTY' and first_name = 'SAMUEL' and birth_date = '09/24/1998')
 or (last_name = 'PLOUB' and first_name = 'DYLAN' and birth_date = '07/04/1992')
 or (last_name = 'POPP' and first_name = 'RYAN' and birth_date = '11/22/1985')
 or (last_name = 'POTVIN' and first_name = 'GUY' and birth_date = '04/25/1972')
 or (last_name = 'POWERS' and first_name = 'NICOLE' and birth_date = '09/28/1984')
 or (last_name = 'RADEMACHER' and first_name = 'GERALD' and birth_date = '02/03/1969')
 or (last_name = 'RADKE' and first_name = 'TED' and birth_date = '09/01/1972')
 or (last_name = 'RAND' and first_name = 'DEREK' and birth_date = '03/17/1987')
 or (last_name = 'RAND' and first_name = 'SHON' and birth_date = '07/28/1964')
 or (last_name = 'ROWAN' and first_name = 'RANDY' and birth_date = '08/17/1965')
 or (last_name = 'ROWE' and first_name = 'ROBERT' and birth_date = '04/24/1997')
 or (last_name = 'RUDNICKI' and first_name = 'LOUIS' and birth_date = '07/12/1966')
 or (last_name = 'RUECKER' and first_name = 'PAUL' and birth_date = '02/20/1959')
 or (last_name = 'SAGER' and first_name = 'DUANE' and birth_date = '05/20/1971')
 or (last_name = 'SAGER' and first_name = 'GERALD' and birth_date = '10/27/1979')
 or (last_name = 'SAGER' and first_name = 'TODD' and birth_date = '09/04/1970')
 or (last_name = 'SAUER' and first_name = 'STEVEN' and birth_date = '12/21/1968')
 or (last_name = 'SAUTER' and first_name = 'RICKEY' and birth_date = '12/30/1960')
 or (last_name = 'SCHENKEY' and first_name = 'ANDREW' and birth_date = '04/14/1979')
 or (last_name = 'SCHLUETER' and first_name = 'BRENT' and birth_date = '10/21/1963')
 or (last_name = 'SCHMIEG' and first_name = 'CHAD' and birth_date = '01/08/1979')
 or (last_name = 'SCHULTZ' and first_name = 'PAUL' and birth_date = '12/30/1969')
 or (last_name = 'SHALEEN' and first_name = 'JEFFREY' and birth_date = '03/14/1963')
 or (last_name = 'SKAGGS' and first_name = 'THOMAS' and birth_date = '07/14/1967')
 or (last_name = 'SKWAREK' and first_name = 'ANTHONY' and birth_date = '12/04/1984')
 or (last_name = 'SMITH' and first_name = 'PETER' and birth_date = '01/26/1986')
 or (last_name = 'STANKEY' and first_name = 'GREGORY' and birth_date = '11/19/1985')
 or (last_name = 'STRECK' and first_name = 'STACIE' and birth_date = '10/08/1993')
 or (last_name = 'SWANSON' and first_name = 'BRIAN' and birth_date = '12/05/1964')
 or (last_name = 'TAIT' and first_name = 'AARON' and birth_date = '04/04/1968')
 or (last_name = 'TESSIER' and first_name = 'JOSEPH' and birth_date = '12/09/1984')
 or (last_name = 'TOMCZAK' and first_name = 'LAURA' and birth_date = '11/02/1986')
 or (last_name = 'TVEIT' and first_name = 'TODD' and birth_date = '10/03/1964')
 or (last_name = 'UMLAND' and first_name = 'JACOB' and birth_date = '01/19/1982')
 or (last_name = 'VEVEA' and first_name = 'JOHNATHAN' and birth_date = '07/14/1981')
 or (last_name = 'VINCENT' and first_name = 'STUART' and birth_date = '05/04/1965')
 or (last_name = 'WALTERS' and first_name = 'BRETT' and birth_date = '04/09/1961')
 or (last_name = 'WALTERS' and first_name = 'NICKOLAS' and birth_date = '11/30/1991')
 or (last_name = 'WAYTASHEK' and first_name = 'JAYME' and birth_date = '10/22/1959')
 or (last_name = 'WENDT' and first_name = 'JEFFREY' and birth_date = '10/07/1964')
 or (last_name = 'WILSON' and first_name = 'JUSTIN' and birth_date = '07/27/1976')
 or (last_name = 'WIRTH' /*and first_name = 'MATT'*/ and birth_date = '06/07/1974'))


order by LAST_NAME, FIRST_NAME

select distinct Division, DivisionDescription, District, DistrictDescription, ClientCode, ORG9_NAME, ORG9_Address, ORG9_City, ORG9_State, ORG9_ZipCode
from dbo.EXM_EMPLOYEE_FEED_100813
where LOG_ID = (select max(id) from dbo.EXM_EMPLOYEE_FEED_LOG_100813)
and EMPLOYEE_ID in (
 '19189185'
, '19189188'
, '19189189'
, '19189191'
, '19189192'
, '19262353'
, '19189193'
, '19189194'
, '19189196'
, '19189199'
, '19189200'
, '19189201'
, '19189206'
, '19189207'
, '19189208'
, '19189210'
, '19220570'
, '19189212'
, '19189213'
, '19189214'
, '19189218'
, '19189219'
, '19189261'
, '19189266'
, '19189267'
, '19189269'
, '19189271'
, '19189272'
, '19189273'
, '19189275'
, '19189276'
, '19189277'
, '19189281'
, '19189282'
, '19189285'
, '19189286'
, '19189287'
, '19189288'
, '19189289'
, '19189291'
, '19189296'
, '19189299'
, '19220600'
, '19189303'
, '19189220'
, '19189221'
, '19189222'
, '19189224'
, '19189225'
, '19189228'
, '19189229'
, '19189230'
, '3147792 '
, '19189232'
, '19189233'
, '19189235'
, '19189236'
, '19189238'
, '19189242'
, '19189243'
, '19189244'
, '19189245'
, '19189247'
, '19189248'
, '19189249'
, '19189250'
, '19189253'
, '19189254'
, '19189256'
, '19189257'
, '19189258'
, '19189362'
, '19189366'
, '19189367'
, '19189368'
, '19189370'
, '19189371'
, '19189372'
, '19189373'
, '19189374'
, '19220605'
, '19189375'
, '19189376'
, '19189379'
, '19189380'
, '19189381'
, '19189384'
, '19189385'
, '19189386'
, '19189391'
, '19189392'
, '19189304'
, '19189307'
, '19189308'
, '19189309'
, '19189311'
, '19189312'
, '19189313'
, '19189314'
, '19189315'
, '19189320'
, '19189322'
, '19189324'
, '19189325'
, '19189327'
, '19189331'
, '19189332'
, '19189333'
, '19189334'
, '19189335'
, '19220590'
, '19189339'
, '19189340'
, '19189341'
, '19189342'
, '19189347'
, '19189348'
, '19189349'
, '19189350'
, '19189352'
, '19189353'
, '19189354'
, '19189355'
, '19189356'
, '19189357'
, '19189358'
, '19189359'
, '19189361'
, '19189395'
, '19189396'
, '19189397'
, '19189400'
, '19189402'
, '19189404'
, '19189405'
, '19189406'
, '19189408'
, '19189409'
, '19189412'
, '19189414'
, '19189415'
, '19189416'
, '19189419'
, '19189420'
, '19189421'
, '19189422'
, '19189425'
, '19189426'
)
order by ORG9_NAME

--select * from EXM_NAVISION.dbo.Examinetics$Contact where [Company No_] = '100813' and County like 'MN'