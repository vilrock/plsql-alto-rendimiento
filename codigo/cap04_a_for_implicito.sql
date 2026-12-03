SET SERVEROUTPUT ON

DECLARE
  l_inicio PLS_INTEGER := DBMS_UTILITY.GET_TIME;
  l_total NUMBER := 0;
  l_filas PLS_INTEGER := 0;
BEGIN
  FOR r IN (SELECT ROWID AS rid, ID_PRODUCTO, CANTIDAD, PRECIO_UNITARIO, IMPORTE FROM VENTA_DETALLE) LOOP
    l_total := l_total + r.IMPORTE;
    l_filas := l_filas + 1;
  END LOOP;
  DBMS_OUTPUT.PUT_LINE('FOR implicito: ' || l_filas || ' filas, total ' || l_total || ', ' || (DBMS_UTILITY.GET_TIME - l_inicio) / 100 || ' s');
END;
/
