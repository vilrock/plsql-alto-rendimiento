SET SERVEROUTPUT ON

DECLARE
  l_inicio PLS_INTEGER := DBMS_UTILITY.GET_TIME;
  l_existe PLS_INTEGER;
  l_actualizados PLS_INTEGER := 0;
  l_insertados PLS_INTEGER := 0;
BEGIN
  FOR n IN (SELECT ID_PRODUCTO, NOMBRE, ID_CATEGORIA, PRECIO_LISTA FROM PRECIO_NUEVO) LOOP
    SELECT COUNT(*)
    INTO l_existe
    FROM PRODUCTO
    WHERE ID_PRODUCTO = n.ID_PRODUCTO;

    IF l_existe > 0 THEN
      UPDATE PRODUCTO
      SET PRECIO_LISTA = n.PRECIO_LISTA
      WHERE ID_PRODUCTO = n.ID_PRODUCTO;
      l_actualizados := l_actualizados + 1;
    ELSE
      INSERT INTO PRODUCTO (ID_PRODUCTO, NOMBRE, ID_CATEGORIA, PRECIO_LISTA, ESTADO)
      VALUES (n.ID_PRODUCTO, n.NOMBRE, n.ID_CATEGORIA, n.PRECIO_LISTA, 'A');
      l_insertados := l_insertados + 1;
    END IF;
  END LOOP;
  COMMIT;
  DBMS_OUTPUT.PUT_LINE('C carga con bucle: ' || l_actualizados || ' actualizados y ' || l_insertados || ' insertados en ' || (DBMS_UTILITY.GET_TIME - l_inicio) / 100 || ' s');
END;
/
