@EndUserText.label: 'Custom Role Analyzer - Role Value Help'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define view entity ZI_DRJ_CRA_RoleVH
  as select from ZI_DRJ_RoleType as Role

    left outer join agr_texts as RoleText
      on  RoleText.agr_name = Role.RoleName
      and RoleText.spras    = $session.system_language
      and RoleText.line     = '00000'

{
  key Role.RoleName,
      RoleText.text as RoleDescription,
      Role.RoleType
}
