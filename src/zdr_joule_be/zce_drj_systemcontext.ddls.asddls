@EndUserText.label: 'System Context'
@ObjectModel.query.implementedBy:'ABAP:ZCL_DRJ_SYSTEM_CONTEXT_QP'

define root custom entity ZCE_DRJ_SystemContext
{
  key SystemID             : syst_sysid;
  key Client               : abap.char(3);
      SAPRelease           : syst_saprl;
      ApplicationServer    : syst_host;
      DatabaseSystem       : syst_dbsys;
      OperatingSystem      : syst_opsys;
      UserName             : syst_uname;
      Language             : syst_langu;
      UserTimeZone         : syst_zonlo;
      UserLocalDate        : syst_datlo;
      UserLocalTime        : syst_timlo;
      SystemDate           : syst_datum;
      SystemTime           : syst_uzeit;
      SystemTimeZoneOffset : syst_tzone;
      DaylightSavingTime   : syst_dayst;
}
