SET SERVEROUTPUT ON

DECLARE
  CURSOR c_ventas IS
    SELECT * FROM VENTA_DETALLE;
  TYPE t_ventas IS TABLE OF VENTA_DETALLE%ROWTYPE;
  l_ventas t_ventas;
  l_inicio PLS_INTEGER := DBMS_UTILITY.GET_TIME;
  l_filas PLS_INTEGER := 0;
BEGIN
  OPEN c_ventas;
  LOOP
    FETCH c_ventas BULK COLLECT INTO l_ventas LIMIT 10000;
    EXIT WHEN l_ventas.COUNT = 0;

    FORALL i IN 1 .. l_ventas.COUNT
      INSERT INTO VENTA_COPIA VALUES l_ventas(i);

    l_filas := l_filas + l_ventas.COUNT;
  END LOOP;
  CLOSE c_ventas;
  COMMIT;
  DBMS_OUTPUT.PUT_LINE('INSERT con FORALL: ' || l_filas || ' filas en ' || (DBMS_UTILITY.GET_TIME - l_inicio) / 100 || ' s');
END;
/
