SET SERVEROUTPUT ON
SET VERIFY OFF

DECLARE
  CURSOR c_ventas IS
    SELECT v.ROWID, ROUND(v.CANTIDAD * v.PRECIO_UNITARIO * (1 - c.PORC_DESCUENTO / 100), 2)
    FROM VENTA_DETALLE v
    JOIN PRODUCTO p ON p.ID_PRODUCTO = v.ID_PRODUCTO
    JOIN CATEGORIA c ON c.ID_CATEGORIA = p.ID_CATEGORIA;

  TYPE t_rowids IS TABLE OF ROWID;
  TYPE t_importes IS TABLE OF VENTA_DETALLE.IMPORTE%TYPE;

  l_rowids t_rowids;
  l_importes t_importes;
  l_limite PLS_INTEGER := &1;
  l_inicio PLS_INTEGER := DBMS_UTILITY.GET_TIME;
  l_filas PLS_INTEGER := 0;
BEGIN
  OPEN c_ventas;
  LOOP
    FETCH c_ventas BULK COLLECT INTO l_rowids, l_importes LIMIT l_limite;
    EXIT WHEN l_rowids.COUNT = 0;

    FORALL i IN 1 .. l_rowids.COUNT
      UPDATE VENTA_DETALLE
      SET IMPORTE = l_importes(i)
      WHERE ROWID = l_rowids(i);

    l_filas := l_filas + l_rowids.COUNT;
  END LOOP;
  CLOSE c_ventas;
  COMMIT;
  DBMS_OUTPUT.PUT_LINE('UPDATE por lotes de ' || l_limite || ': ' || l_filas || ' filas en ' || (DBMS_UTILITY.GET_TIME - l_inicio) / 100 || ' s');
END;
/
