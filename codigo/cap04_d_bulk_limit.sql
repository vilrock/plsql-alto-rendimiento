SET SERVEROUTPUT ON
SET VERIFY OFF

DECLARE
  CURSOR c_ventas IS
    SELECT ROWID AS rid, ID_PRODUCTO, CANTIDAD, PRECIO_UNITARIO, IMPORTE FROM VENTA_DETALLE;
  TYPE t_ventas IS TABLE OF c_ventas%ROWTYPE;
  l_ventas t_ventas;
  l_limite PLS_INTEGER := &1;
  l_inicio PLS_INTEGER := DBMS_UTILITY.GET_TIME;
  l_total NUMBER := 0;
  l_filas PLS_INTEGER := 0;
BEGIN
  OPEN c_ventas;
  LOOP
    FETCH c_ventas BULK COLLECT INTO l_ventas LIMIT l_limite;
    EXIT WHEN l_ventas.COUNT = 0;
    FOR i IN 1 .. l_ventas.COUNT LOOP
      l_total := l_total + l_ventas(i).IMPORTE;
    END LOOP;
    l_filas := l_filas + l_ventas.COUNT;
  END LOOP;
  CLOSE c_ventas;
  DBMS_OUTPUT.PUT_LINE('BULK COLLECT LIMIT ' || l_limite || ': ' || l_filas || ' filas, total ' || l_total || ', ' || (DBMS_UTILITY.GET_TIME - l_inicio) / 100 || ' s');
END;
/
