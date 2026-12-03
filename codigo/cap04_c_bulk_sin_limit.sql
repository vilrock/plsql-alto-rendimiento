SET SERVEROUTPUT ON

DECLARE
  CURSOR c_ventas IS
    SELECT ROWID AS rid, ID_PRODUCTO, CANTIDAD, PRECIO_UNITARIO, IMPORTE FROM VENTA_DETALLE;
  TYPE t_ventas IS TABLE OF c_ventas%ROWTYPE;
  l_ventas t_ventas;
  l_inicio PLS_INTEGER := DBMS_UTILITY.GET_TIME;
  l_total NUMBER := 0;
BEGIN
  OPEN c_ventas;
  FETCH c_ventas BULK COLLECT INTO l_ventas;
  CLOSE c_ventas;
  FOR i IN 1 .. l_ventas.COUNT LOOP
    l_total := l_total + l_ventas(i).IMPORTE;
  END LOOP;
  DBMS_OUTPUT.PUT_LINE('BULK COLLECT sin LIMIT: ' || l_ventas.COUNT || ' filas, total ' || l_total || ', ' || (DBMS_UTILITY.GET_TIME - l_inicio) / 100 || ' s');
END;
/
