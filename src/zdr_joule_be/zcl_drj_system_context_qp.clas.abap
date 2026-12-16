CLASS zcl_drj_system_context_qp DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_rap_query_provider.

  PROTECTED SECTION.
  PRIVATE SECTION.

ENDCLASS.


CLASS zcl_drj_system_context_qp IMPLEMENTATION.

  METHOD if_rap_query_provider~select.

    DATA lt_data     TYPE STANDARD TABLE OF zce_drj_systemcontext
                     WITH EMPTY KEY.

    DATA lt_filtered TYPE STANDARD TABLE OF zce_drj_systemcontext
                     WITH EMPTY KEY.

    " Refresh system date and time
    GET TIME.

    " Populate system context
    lt_data = VALUE #(
      ( systemid             = sy-sysid
        client               = sy-mandt
        saprelease           = sy-saprl
        applicationserver    = sy-host
        databasesystem       = sy-dbsys
        operatingsystem      = sy-opsys
        username             = sy-uname
        language             = sy-langu
        usertimezone         = sy-zonlo
        userlocaldate        = sy-datlo
        userlocaltime        = sy-timlo
        systemdate           = sy-datum
        systemtime           = sy-uzeit
        systemtimezoneoffset = sy-tzone
        daylightsavingtime   = sy-dayst )
    ).

    " Handle filters
    DATA(lv_filter) = io_request->get_filter( )->get_as_sql_string( ).

    IF lv_filter IS NOT INITIAL.

      SELECT *
        FROM @lt_data AS context
        WHERE (lv_filter)
        INTO TABLE @lt_filtered.

      lt_data = lt_filtered.

    ENDIF.

    " Return total record count
    IF io_request->is_total_numb_of_rec_requested( ).

      io_response->set_total_number_of_records(
        lines( lt_data )
      ).

    ENDIF.

    " Return requested data
    IF io_request->is_data_requested( ).

      DATA(lv_offset) = io_request->get_paging( )->get_offset( ).
      DATA(lv_page_size) = io_request->get_paging( )->get_page_size( ).

      IF lv_offset > 0 OR lv_page_size = 0.
        CLEAR lt_data.
      ENDIF.

      io_response->set_data( lt_data ).

    ENDIF.

  ENDMETHOD.

ENDCLASS.
