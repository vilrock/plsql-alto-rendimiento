SET SERVEROUTPUT ON

DECLARE
  CURSOR c_nuevos IS
    SELECT * FROM PRECIO_NUEVO;
  l_precios PRECIOS.t_precios;
  l_inicio PLS_INTEGER := DBMS_UTILITY.GET_TIME;
  l_llamadas PLS_INTEGER := 0;
BEGIN
  OPEN c_nuevos;
  LOOP
    FETCH c_nuevos BULK COLLECT INTO l_precios LIMIT 10000;
    EXIT WHEN l_precios.COUNT = 0;
    PRECIOS.GUARDAR_LOTE_MERGE_POR_FILA(l_precios);
    l_llamadas := l_llamadas + 1;
  END LOOP;
  CLOSE c_nuevos;
  COMMIT;
  DBMS_OUTPUT.PUT_LINE('C FORALL con MERGE por fila: ' || l_llamadas || ' llamadas en ' || (DBMS_UTILITY.GET_TIME - l_inicio) / 100 || ' s');
END;
/
