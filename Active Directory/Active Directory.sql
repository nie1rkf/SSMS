use Net_Info
select 
folder
, employeeID
, displayname
, pwdLastSetDateLocal
, mail
, department
, givenname
, manager
, LastLogonDate
, LastLogonTimeStampDate
, Enabled 
, [createtimestamp]
,
case when useraccountcontrol & 1          = 1               then '[ADS_UF_SCRIPT]'                                            else '' end +
case when useraccountcontrol & 2          = 2               then '[ADS_UF_ACCOUNTDISABLE]'                                    else '' end +
case when useraccountcontrol & 8          = 8               then '[ADS_UF_HOMEDIR_REQUIRED]'                                    else '' end +
case when useraccountcontrol & 16         = 16        then '[ADS_UF_LOCKOUT]'                                           else '' end +
case when useraccountcontrol & 32         = 32        then '[ADS_UF_PASSWD_NOTREQD]'                                    else '' end +
case when useraccountcontrol & 64         = 64        then '[ADS_UF_PASSWD_CANT_CHANGE]'                          else '' end +
case when useraccountcontrol & 128        = 128       then '[ADS_UF_ENCRYPTED_TEXT_PASSWORD_ALLOWED]'            else '' end +
case when useraccountcontrol & 256        = 256       then '[ADS_UF_TEMP_DUPLICATE_ACCOUNT]'                        else '' end +
case when useraccountcontrol & 512        = 512       then '[ADS_UF_NORMAL_ACCOUNT]'                                    else '' end +
case when useraccountcontrol & 2048       = 2048            then '[ADS_UF_INTERDOMAIN_TRUST_ACCOUNT]'                        else '' end +
case when useraccountcontrol & 4096       = 4096            then '[ADS_UF_WORKSTATION_TRUST_ACCOUNT]'                        else '' end +
case when useraccountcontrol & 8192       = 8192            then '[ADS_UF_SERVER_TRUST_ACCOUNT]'                             else '' end +
case when useraccountcontrol & 16384      = 16384           then '[N/A]'                                                                  else '' end +
case when useraccountcontrol & 32768      = 32768           then '[N/A]'                                                                  else '' end +
case when useraccountcontrol & 65536      = 65536           then '[ADS_UF_DONT_EXPIRE_PASSWD]'                         else '' end +
case when useraccountcontrol & 131072     = 131072    then '[ADS_UF_MNS_LOGON_ACCOUNT]'                                 else '' end +
case when useraccountcontrol & 262144     = 262144    then '[ADS_UF_SMARTCARD_REQUIRED]'                          else '' end +
case when useraccountcontrol & 524288     = 524288    then '[ADS_UF_TRUSTED_FOR_DELEGATION]'                        else '' end +
case when useraccountcontrol & 1048576    = 1048576   then '[ADS_UF_NOT_DELEGATED]'                                     else '' end +
case when useraccountcontrol & 2097152    = 2097152   then '[ADS_UF_USE_DES_KEY_ONLY]'                                  else '' end +
case when useraccountcontrol & 4194304    = 4194304   then '[ADS_UF_DONT_REQUIRE_PREAUTH]'                              else '' end +
case when useraccountcontrol & 8388608    = 8388608   then '[ADS_UF_PASSWORD_EXPIRED]'                                  else '' end +
case when useraccountcontrol & 16777216   = 16777216  then '[ADS_UF_TRUSTED_TO_AUTHENTICATE_FOR_DELEGATION]' else '' end 
-- select * 
from EXM_AD_UserObject_Distinct 
where 
--folder = 'field techs' and 
enabled = 1 

and pwdLastSetdatelocal > 0
order by displayname desc

