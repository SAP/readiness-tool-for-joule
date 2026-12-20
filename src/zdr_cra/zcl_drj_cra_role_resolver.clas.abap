CLASS zcl_drj_cra_role_resolver DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    TYPES ty_role_type TYPE c LENGTH 9.

    TYPES tt_role_names TYPE SORTED TABLE OF agr_name
      WITH UNIQUE KEY table_line.

    TYPES:
      BEGIN OF ty_role_info,
        role_name TYPE agr_name,
        role_type TYPE ty_role_type,
      END OF ty_role_info,

      tt_role_info TYPE SORTED TABLE OF ty_role_info
        WITH UNIQUE KEY role_name.

    TYPES:
      BEGIN OF ty_role_mapping,
        selected_role TYPE agr_name,
        resolved_role TYPE agr_name,
      END OF ty_role_mapping,

      tt_role_mapping TYPE SORTED TABLE OF ty_role_mapping
        WITH UNIQUE KEY selected_role resolved_role
        WITH NON-UNIQUE SORTED KEY k_resolved
          COMPONENTS resolved_role.

    CLASS-METHODS resolve
      IMPORTING
        it_role_names   TYPE tt_role_names
      EXPORTING
        et_role_info    TYPE tt_role_info
        et_role_mapping TYPE tt_role_mapping.

  PRIVATE SECTION.

ENDCLASS.



CLASS zcl_drj_cra_role_resolver IMPLEMENTATION.

  METHOD resolve.

    CLEAR:
      et_role_info,
      et_role_mapping.

    IF it_role_names IS INITIAL.
      RETURN.
    ENDIF.


    "Identify composite roles independently of their membership.

    DATA lt_composite_roles TYPE tt_role_names.

    SELECT agr_name
      FROM agr_flags
      FOR ALL ENTRIES IN @it_role_names
      WHERE agr_name   = @it_role_names-table_line
        AND flag_type  = 'COLL_AGR'
        AND flag_value = 'X'
      INTO TABLE @lt_composite_roles.


    "Read the constituent roles of the selected composite roles.

    TYPES:
      BEGIN OF ty_member,
        agr_name  TYPE agr_name,
        child_agr TYPE agr_name,
      END OF ty_member.

    DATA lt_members TYPE SORTED TABLE OF ty_member
      WITH UNIQUE KEY agr_name child_agr.

    IF lt_composite_roles IS NOT INITIAL.

      SELECT agr_name,
             child_agr
        FROM agr_agrs
        FOR ALL ENTRIES IN @lt_composite_roles
        WHERE agr_name = @lt_composite_roles-table_line
        INTO TABLE @lt_members.

    ENDIF.


    "Collect all roles whose derivation relationships are required.

    DATA(lt_candidate_roles) = it_role_names.

    LOOP AT lt_members ASSIGNING FIELD-SYMBOL(<ls_member>).

      INSERT <ls_member>-child_agr
        INTO TABLE lt_candidate_roles.

    ENDLOOP.


    "Read role definitions and their master-role relationships.

    TYPES:
      BEGIN OF ty_definition,
        agr_name   TYPE agr_name,
        parent_agr TYPE agr_name,
      END OF ty_definition.

    DATA lt_definitions TYPE SORTED TABLE OF ty_definition
      WITH UNIQUE KEY agr_name.

    SELECT agr_name,
           parent_agr
      FROM agr_define
      FOR ALL ENTRIES IN @lt_candidate_roles
      WHERE agr_name = @lt_candidate_roles-table_line
      INTO TABLE @lt_definitions.


    "Identify selected roles that serve as masters for derived roles.

    DATA lt_master_roles TYPE tt_role_names.

    SELECT parent_agr
      FROM agr_define
      FOR ALL ENTRIES IN @it_role_names
      WHERE parent_agr = @it_role_names-table_line
      INTO TABLE @lt_master_roles.


    "Classify each selected role and resolve its functional content.

    LOOP AT it_role_names INTO DATA(lv_selected_role).

      READ TABLE lt_definitions
        INTO DATA(ls_definition)
        WITH TABLE KEY agr_name = lv_selected_role.

      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.


      DATA(lv_role_type) =
        COND ty_role_type(
          WHEN line_exists(
            lt_composite_roles[
              table_line = lv_selected_role ] )
            THEN 'COMPOSITE'

          WHEN ls_definition-parent_agr IS NOT INITIAL
            THEN 'DERIVED'

          WHEN line_exists(
            lt_master_roles[
              table_line = lv_selected_role ] )
            THEN 'MASTER'

          ELSE 'SINGLE'
        ).


      INSERT VALUE #(
        role_name = lv_selected_role
        role_type = lv_role_type
      ) INTO TABLE et_role_info.


      CASE lv_role_type.

        WHEN 'COMPOSITE'.

          LOOP AT lt_members
            ASSIGNING <ls_member>
            WHERE agr_name = lv_selected_role.

            READ TABLE lt_definitions
              INTO DATA(ls_member_definition)
              WITH TABLE KEY
                agr_name = <ls_member>-child_agr.

            IF sy-subrc <> 0.
              CONTINUE.
            ENDIF.

            INSERT VALUE #(
              selected_role = lv_selected_role
              resolved_role =
                COND #(
                  WHEN ls_member_definition-parent_agr
                       IS NOT INITIAL
                  THEN ls_member_definition-parent_agr
                  ELSE <ls_member>-child_agr
                )
            ) INTO TABLE et_role_mapping.

          ENDLOOP.


        WHEN 'DERIVED'.

          INSERT VALUE #(
            selected_role = lv_selected_role
            resolved_role = ls_definition-parent_agr
          ) INTO TABLE et_role_mapping.


        WHEN OTHERS.

          INSERT VALUE #(
            selected_role = lv_selected_role
            resolved_role = lv_selected_role
          ) INTO TABLE et_role_mapping.

      ENDCASE.

    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
