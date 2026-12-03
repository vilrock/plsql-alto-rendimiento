SET SERVEROUTPUT ON

DECLARE
  l_inicio PLS_INTEGER := DBMS_UTILITY.GET_TIME;
  l_filas PLS_INTEGER := 0;
BEGIN
  FOR r IN (SELECT * FROM VENTA_DETALLE) LOOP
    INSERT INTO VENTA_COPIA VALUES r;
    l_filas := l_filas + 1;
  END LOOP;
  COMMIT;
  DBMS_OUTPUT.PUT_LINE('INSERT fila por fila: ' || l_filas || ' filas en ' || (DBMS_UTILITY.GET_TIME - l_inicio) / 100 || ' s');
END;
/
