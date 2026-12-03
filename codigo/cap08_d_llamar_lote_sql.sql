SET SERVEROUTPUT ON

DECLARE
  CURSOR c_nuevos IS
    SELECT TY_PRECIO(ID_PRODUCTO, NOMBRE, ID_CATEGORIA, PRECIO_LISTA) FROM PRECIO_NUEVO;
  l_precios TY_PRECIO_TAB;
  l_inicio PLS_INTEGER := DBMS_UTILITY.GET_TIME;
  l_llamadas PLS_INTEGER := 0;
BEGIN
  OPEN c_nuevos;
  LOOP
    FETCH c_nuevos BULK COLLECT INTO l_precios LIMIT 10000;
    EXIT WHEN l_precios.COUNT = 0;
    PRECIOS.GUARDAR_LOTE_SQL(l_precios);
    l_llamadas := l_llamadas + 1;
  END LOOP;
  CLOSE c_nuevos;
  COMMIT;
  DBMS_OUTPUT.PUT_LINE('D MERGE con TABLE(coleccion): ' || l_llamadas || ' llamadas en ' || (DBMS_UTILITY.GET_TIME - l_inicio) / 100 || ' s');
END;
/
