SET SERVEROUTPUT ON

DECLARE
  CURSOR c_ventas IS
    SELECT ROWID AS rid, ID_PRODUCTO, CANTIDAD, PRECIO_UNITARIO, IMPORTE FROM VENTA_DETALLE;
  TYPE t_ventas IS TABLE OF c_ventas%ROWTYPE;
  l_ventas t_ventas;
  l_filas PLS_INTEGER := 0;
BEGIN
  OPEN c_ventas;
  LOOP
    FETCH c_ventas BULK COLLECT INTO l_ventas LIMIT 3000;
    EXIT WHEN c_ventas%NOTFOUND;
    l_filas := l_filas + l_ventas.COUNT;
  END LOOP;
  CLOSE c_ventas;
  DBMS_OUTPUT.PUT_LINE('Con EXIT WHEN %NOTFOUND: ' || l_filas || ' filas procesadas');
END;
/
