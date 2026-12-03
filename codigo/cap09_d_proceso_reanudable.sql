SET SERVEROUTPUT ON
SET VERIFY OFF

DECLARE
  c_nombre CONSTANT VARCHAR2(30) := 'RECALCULO_IMPORTE';
  c_lote CONSTANT PLS_INTEGER := 50000;

  TYPE t_rowids IS TABLE OF ROWID;
  TYPE t_importes IS TABLE OF VENTA_DETALLE.IMPORTE%TYPE;
  TYPE t_ids IS TABLE OF VENTA_DETALLE.ID_VENTA%TYPE;

  l_rowids t_rowids;
  l_importes t_importes;
  l_ids t_ids;
  l_desde VENTA_DETALLE.ID_VENTA%TYPE;
  l_filas NUMBER;
  l_lotes PLS_INTEGER := 0;
  l_fallar_en_lote PLS_INTEGER := &1;
BEGIN
  BEGIN
    SELECT ULTIMO_ID_VENTA, FILAS_PROCESADAS
    INTO l_desde, l_filas
    FROM PROCESO_AVANCE
    WHERE NOMBRE_PROCESO = c_nombre;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      l_desde := 0;
      l_filas := 0;
      INSERT INTO PROCESO_AVANCE (NOMBRE_PROCESO, ULTIMO_ID_VENTA, FILAS_PROCESADAS, FECHA_ACTUALIZACION)
      VALUES (c_nombre, 0, 0, SYSDATE);
      COMMIT;
  END;
  DBMS_OUTPUT.PUT_LINE('Empieza despues de ID_VENTA ' || l_desde || ', filas ya procesadas ' || l_filas);

  LOOP
    SELECT v.ROWID, ROUND(v.CANTIDAD * v.PRECIO_UNITARIO * (1 - c.PORC_DESCUENTO / 100), 2), v.ID_VENTA
    BULK COLLECT INTO l_rowids, l_importes, l_ids
    FROM VENTA_DETALLE v
    JOIN PRODUCTO p ON p.ID_PRODUCTO = v.ID_PRODUCTO
    JOIN CATEGORIA c ON c.ID_CATEGORIA = p.ID_CATEGORIA
    WHERE v.ID_VENTA > l_desde
    AND v.ID_VENTA <= l_desde + c_lote / 4;

    EXIT WHEN l_rowids.COUNT = 0;
    l_lotes := l_lotes + 1;

    FORALL i IN 1 .. l_rowids.COUNT
      UPDATE VENTA_DETALLE
      SET IMPORTE = l_importes(i)
      WHERE ROWID = l_rowids(i);

    IF l_lotes = l_fallar_en_lote THEN
      RAISE_APPLICATION_ERROR(-20001, 'Corte simulado en el lote ' || l_lotes);
    END IF;

    l_desde := l_desde + c_lote / 4;
    l_filas := l_filas + l_rowids.COUNT;

    UPDATE PROCESO_AVANCE
    SET ULTIMO_ID_VENTA = l_desde, FILAS_PROCESADAS = l_filas, FECHA_ACTUALIZACION = SYSDATE
    WHERE NOMBRE_PROCESO = c_nombre;

    COMMIT;
  END LOOP;

  DELETE FROM PROCESO_AVANCE WHERE NOMBRE_PROCESO = c_nombre;
  COMMIT;
  DBMS_OUTPUT.PUT_LINE('Termino: ' || l_filas || ' filas en total, ' || l_lotes || ' lotes en esta corrida');
END;
/
