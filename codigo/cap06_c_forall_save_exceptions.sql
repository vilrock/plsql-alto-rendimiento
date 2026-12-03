SET SERVEROUTPUT ON

DECLARE
  CURSOR c_carga IS
    SELECT SECUENCIA, ID_VENTA, NRO_LINEA, ID_PRODUCTO, FECHA_VENTA, CANTIDAD, PRECIO_UNITARIO
    FROM VENTA_CARGA
    ORDER BY SECUENCIA;
  TYPE t_carga IS TABLE OF c_carga%ROWTYPE;
  TYPE t_errores IS TABLE OF CARGA_ERROR%ROWTYPE;

  e_errores_en_lote EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_errores_en_lote, -24381);

  l_carga t_carga;
  l_errores t_errores := t_errores();
  l_indice PLS_INTEGER;
  l_codigo NUMBER;
  l_inicio PLS_INTEGER := DBMS_UTILITY.GET_TIME;
BEGIN
  OPEN c_carga;
  LOOP
    FETCH c_carga BULK COLLECT INTO l_carga LIMIT 10000;
    EXIT WHEN l_carga.COUNT = 0;

    BEGIN
      FORALL i IN 1 .. l_carga.COUNT SAVE EXCEPTIONS
        INSERT INTO VENTA_NUEVA (ID_VENTA, NRO_LINEA, ID_PRODUCTO, FECHA_VENTA, CANTIDAD, PRECIO_UNITARIO)
        VALUES (l_carga(i).ID_VENTA, l_carga(i).NRO_LINEA, l_carga(i).ID_PRODUCTO, l_carga(i).FECHA_VENTA, l_carga(i).CANTIDAD, l_carga(i).PRECIO_UNITARIO);
    EXCEPTION
      WHEN e_errores_en_lote THEN
        l_errores.DELETE;
        FOR j IN 1 .. SQL%BULK_EXCEPTIONS.COUNT LOOP
          l_indice := SQL%BULK_EXCEPTIONS(j).ERROR_INDEX;
          l_codigo := -SQL%BULK_EXCEPTIONS(j).ERROR_CODE;
          l_errores.EXTEND;
          l_errores(l_errores.LAST).SECUENCIA := l_carga(l_indice).SECUENCIA;
          l_errores(l_errores.LAST).CODIGO_ERROR := l_codigo;
          l_errores(l_errores.LAST).MENSAJE := SQLERRM(l_codigo);
        END LOOP;
        FORALL j IN 1 .. l_errores.COUNT
          INSERT INTO CARGA_ERROR VALUES l_errores(j);
    END;
  END LOOP;
  CLOSE c_carga;
  COMMIT;
  DBMS_OUTPUT.PUT_LINE('C FORALL con SAVE EXCEPTIONS: ' || (DBMS_UTILITY.GET_TIME - l_inicio) / 100 || ' s');
END;
/
