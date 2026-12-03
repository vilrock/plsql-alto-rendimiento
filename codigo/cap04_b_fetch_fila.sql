SET SERVEROUTPUT ON

DECLARE
  CURSOR c_ventas IS
    SELECT ROWID AS rid, ID_PRODUCTO, CANTIDAD, PRECIO_UNITARIO, IMPORTE FROM VENTA_DETALLE;
  r c_ventas%ROWTYPE;
  l_inicio PLS_INTEGER := DBMS_UTILITY.GET_TIME;
  l_total NUMBER := 0;
  l_filas PLS_INTEGER := 0;
BEGIN
  OPEN c_ventas;
  LOOP
    FETCH c_ventas INTO r;
    EXIT WHEN c_ventas%NOTFOUND;
    l_total := l_total + r.IMPORTE;
    l_filas := l_filas + 1;
  END LOOP;
  CLOSE c_ventas;
  DBMS_OUTPUT.PUT_LINE('FETCH fila por fila: ' || l_filas || ' filas, total ' || l_total || ', ' || (DBMS_UTILITY.GET_TIME - l_inicio) / 100 || ' s');
END;
/
