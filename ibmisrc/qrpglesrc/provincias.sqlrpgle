**free
ctl-opt dftactgrp(*no) actgrp(*caller) option(*srcstmt: *nodebugio) debug(*yes);
ctl-opt main(PROVINCIAS);

/INCLUDE ../qrpgleref/provincias.rpgleinc

// ------------------------------------------------------------------------
// PROVINCIAS
// ------------------------------------------------------------------------
dcl-proc PROVINCIAS;
  dcl-pi *n;
    jsonInput varchar(5000);
    jsonOutput varchar(5000);
  end-pi;

  dcl-ds Ds_InputJson likeds(DsTemplate_InputProvincias);
  dcl-ds Ds_OutputJson likeds(DsTemplate_OutputProvincias);

  cargarAmbiente();

  Ds_InputJson = getDsFromJson(jsonInput);

  select;
    when (Ds_InputJson.operacion = 'post');
      addProvincia(Ds_InputJson);
    when (Ds_InputJson.operacion = 'get');
      getProvincia(Ds_InputJson);
    when (Ds_InputJson.operacion = 'put');
      updateProvincia(Ds_InputJson);
    when (Ds_InputJson.operacion = 'delete');
      deleteProvincia(Ds_InputJson);
  endsl;

  Ds_OutputJson = getResult(Ds_InputJson);
  jsonOutput = getJsonFromDs(Ds_OutputJson);

  on-exit error;
    if error;
      comando = 'DSPJOBLOG OUTPUT(*PRINT)';
      QCMDEXC(comando: %len(comando));
    endIf;
end-proc;

// ------------------------------------------------------------------------
// Eliminar provincia
// ------------------------------------------------------------------------
dcl-proc deleteProvincia;
  dcl-pi *n ;
    Ds_Input likeds(DsTemplate_InputProvincias) value;
  end-pi;

  exec sql
    DELETE FROM PROVINCIAS
    WHERE CODIGO_PROVINCIA = :Ds_Input.id_provincia;
end-proc;

// ------------------------------------------------------------------------
// Actualizar provincia
// ------------------------------------------------------------------------
dcl-proc updateProvincia;
  dcl-pi *n;
    Ds_Input likeds(DsTemplate_InputProvincias) value;
  end-pi;

  exec sql
    UPDATE PROVINCIAS
    SET NOMBRE_PROVINCIA = :Ds_Input.nombre_provincia
    WHERE CODIGO_PROVINCIA = :Ds_Input.id_provincia;
end-proc;

// ------------------------------------------------------------------------
// Obtener provincia
// ------------------------------------------------------------------------
dcl-proc getProvincia;
  dcl-pi *n ;
    Ds_Input likeds(DsTemplate_InputProvincias);
  end-pi;

  exec sql
    SELECT NOMBRE_PROVINCIA
    INTO :Ds_Input.nombre_provincia
    FROM PROVINCIAS
    WHERE CODIGO_PROVINCIA = :Ds_Input.id_provincia
    LIMIT 1;
end-proc;

// ------------------------------------------------------------------------
// Agregar provincia
// ------------------------------------------------------------------------
dcl-proc addProvincia;
  dcl-pi *n;
    Ds_Input likeds(DsTemplate_InputProvincias) value;
  end-pi;

  exec sql
    insert into PROVINCIAS (CODIGO_PROVINCIA, NOMBRE_PROVINCIA)
    values (:Ds_Input.id_provincia, :Ds_Input.nombre_provincia);

end-proc;

// ------------------------------------------------------------------------
// Obtener el resultado de la operación
// ------------------------------------------------------------------------
dcl-proc getResult;
  dcl-pi *n likeds(DsTemplate_OutputProvincias);
    Ds_Input likeds(DsTemplate_InputProvincias) value;
  end-pi;

  dcl-ds Ds_result likeds(DsTemplate_OutputProvincias) inz;

  eval-corr Ds_result = Ds_Input;
  exec sql
    GET DIAGNOSTICS Condition 1
        :Ds_result.status = RETURNED_SQLSTATE,
        :Ds_result.mensaje = MESSAGE_TEXT;

  return Ds_result;
end-proc;

// ------------------------------------------------------------------------
// Obtener el DS desde el JSON
// ------------------------------------------------------------------------
dcl-proc getDsFromJson;
  dcl-pi *n likeds(DsTemplate_InputProvincias);
    jsonInput varchar(5000) value;
  end-pi;

  dcl-ds Ds_result likeds(DsTemplate_InputProvincias) inz;

  monitor;
    data-into Ds_result
      %data(jsonInput)
      %PARSER('YAJL/YAJLINTO');
  on-error;
    comando = 'DSPJOBLOG OUTPUT(*PRINT)';
    QCMDEXC(comando: %len(comando));
    dump;
  endmon;

  return Ds_result;
end-proc;

// ------------------------------------------------------------------------
// Obtener el JSON desde el DS
// ------------------------------------------------------------------------
dcl-proc getJsonFromDs;
  dcl-pi *n varchar(5000);
    Ds_Output likeds(DsTemplate_OutputProvincias) value;
  end-pi;

  dcl-s jsonResult varchar(5000) inz;

  monitor;
    data-gen Ds_Output
      %data(jsonResult)
      %gen('YAJL/YAJLDTAGEN');
  on-error;
    comando = 'DSPJOBLOG OUTPUT(*PRINT)';
    QCMDEXC(comando: %len(comando));
    dump;
  endmon;

  return jsonResult;
end-proc;

// ------------------------------------------------------------------------
// Cargar el ambiente de trabajo
// ------------------------------------------------------------------------
dcl-proc cargarAmbiente;
  addLible('BCOINFRGL1');
  addLible('YAJL');
end-proc;


// ------------------------------------------------------------------------
// Agregar libreria al ambiente de trabajo
// ------------------------------------------------------------------------
dcl-proc addLible;
  dcl-pi *n ind;
    lib char(10) const;
  end-pi;

  dcl-s comando char(100);

  monitor;
    comando = 'ADDLIBLE LIB(' + lib + ') POSITION(*LAST)';
    QCMDEXC(comando: %len(comando));
    return *on;
  on-excp 'CPF2103';
    return *on;
  on-error;
    return *off;
  endmon;

end-proc;

