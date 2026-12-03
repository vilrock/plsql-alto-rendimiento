SET SERVEROUTPUT ON

DECLARE
  l_inicio PLS_INTEGER := DBMS_UTILITY.GET_TIME;
  l_filas PLS_INTEGER := 0;
BEGIN
  FOR r IN (
    SELECT v.ROWID AS rid, ROUND(v.CANTIDAD * v.PRECIO_UNITARIO * (1 - c.PORC_DESCUENTO / 100), 2) AS importe
    FROM VENTA_DETALLE v
    JOIN PRODUCTO p ON p.ID_PRODUCTO = v.ID_PRODUCTO
    JOIN CATEGORIA c ON c.ID_CATEGORIA = p.ID_CATEGORIA
  ) LOOP
    UPDATE VENTA_DETALLE
    SET IMPORTE = r.importe
    WHERE ROWID = r.rid;

    l_filas := l_filas + 1;
  END LOOP;
  COMMIT;
  DBMS_OUTPUT.PUT_LINE('B fila por fila con join: ' || l_filas || ' filas en ' || (DBMS_UTILITY.GET_TIME - l_inicio) / 100 || ' s');
END;
/
