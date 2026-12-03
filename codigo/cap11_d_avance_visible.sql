SET SERVEROUTPUT ON

DECLARE
  CURSOR c_ventas IS
    SELECT v.ROWID, ROUND(v.CANTIDAD * v.PRECIO_UNITARIO * (1 - c.PORC_DESCUENTO / 100), 2)
    FROM VENTA_DETALLE v
    JOIN PRODUCTO p ON p.ID_PRODUCTO = v.ID_PRODUCTO
    JOIN CATEGORIA c ON c.ID_CATEGORIA = p.ID_CATEGORIA;

  TYPE t_rowids IS TABLE OF ROWID;
  TYPE t_importes IS TABLE OF VENTA_DETALLE.IMPORTE%TYPE;

  c_total CONSTANT NUMBER := 2000000;
  l_rowids t_rowids;
  l_importes t_importes;
  l_filas NUMBER := 0;
  l_lote PLS_INTEGER := 0;
  l_rindex BINARY_INTEGER := DBMS_APPLICATION_INFO.SET_SESSION_LONGOPS_NOHINT;
  l_slno BINARY_INTEGER;
BEGIN
  DBMS_APPLICATION_INFO.SET_MODULE('RECALCULO_IMPORTE', 'Inicio');
  REGISTRO.INFO('RECALCULO_IMPORTE', 'Inicio');

  OPEN c_ventas;
  LOOP
    FETCH c_ventas BULK COLLECT INTO l_rowids, l_importes LIMIT 10000;
    EXIT WHEN l_rowids.COUNT = 0;
    l_lote := l_lote + 1;

    FORALL i IN 1 .. l_rowids.COUNT
      UPDATE VENTA_DETALLE
      SET IMPORTE = l_importes(i)
      WHERE ROWID = l_rowids(i);
    COMMIT;

    l_filas := l_filas + l_rowids.COUNT;
    DBMS_APPLICATION_INFO.SET_ACTION('Lote ' || l_lote || ' de 200');
    DBMS_APPLICATION_INFO.SET_SESSION_LONGOPS(
      rindex => l_rindex,
      slno => l_slno,
      op_name => 'Recalculo de importes',
      sofar => l_filas,
      totalwork => c_total,
      units => 'filas');
    IF MOD(l_lote, 50) = 0 THEN
      REGISTRO.INFO('RECALCULO_IMPORTE', 'Avance', l_filas);
    END IF;
  END LOOP;
  CLOSE c_ventas;

  REGISTRO.INFO('RECALCULO_IMPORTE', 'Fin', l_filas);
  DBMS_APPLICATION_INFO.SET_MODULE(NULL, NULL);
  DBMS_OUTPUT.PUT_LINE('Proceso terminado: ' || l_filas || ' filas');
END;
/
