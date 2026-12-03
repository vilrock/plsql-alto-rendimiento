SET SERVEROUTPUT ON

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
  l_inicio PLS_INTEGER := DBMS_UTILITY.GET_TIME;
  l_espera_inicial NUMBER := ESPERA_COMMIT_CS;
  l_undo_mb NUMBER;
BEGIN
  OPEN c_ventas;
  LOOP
    FETCH c_ventas BULK COLLECT INTO l_rowids, l_importes LIMIT 10000;
    EXIT WHEN l_rowids.COUNT = 0;

    FORALL i IN 1 .. l_rowids.COUNT
      UPDATE VENTA_DETALLE
      SET IMPORTE = l_importes(i)
      WHERE ROWID = l_rowids(i);
  END LOOP;
  CLOSE c_ventas;
  l_undo_mb := UNDO_TRANSACCION_MB;
  COMMIT;
  DBMS_OUTPUT.PUT_LINE('A COMMIT al final: ' || (DBMS_UTILITY.GET_TIME - l_inicio) / 100 || ' s, undo antes del COMMIT ' || l_undo_mb || ' MB, espera log file sync ' || (ESPERA_COMMIT_CS - l_espera_inicial) / 100 || ' s');
END;
/
