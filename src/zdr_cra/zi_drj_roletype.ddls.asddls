@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PFCG Role Type'
define view entity ZI_DRJ_RoleType
  as select distinct from agr_define as RoleDef

    // Identify composite roles independently of their membership
    left outer join agr_flags as CompositeFlag
      on  CompositeFlag.agr_name   = RoleDef.agr_name
      and CompositeFlag.flag_type  = 'COLL_AGR'
      and CompositeFlag.flag_value = 'X'

    // Identify master roles referenced by derived roles
    left outer join agr_define as DerivedRole
      on DerivedRole.parent_agr = RoleDef.agr_name

{
  key RoleDef.agr_name as RoleName,

      // Language-independent role type codes:
      // C = Composite Role
      // D = Derived Role
      // M = Master Role
      // S = Single Role (without an inheritance relationship)

      cast(
        case
          when CompositeFlag.agr_name is not null
            then 'C'

          when RoleDef.parent_agr <> ''
            then 'D'

          when DerivedRole.agr_name is not null
            then 'M'

          else 'S'
        end as abap.char(1)
      ) as RoleType
}
