SET SERVEROUTPUT ON

DECLARE
  l_inicio PLS_INTEGER := DBMS_UTILITY.GET_TIME;
  l_unidades RESUMEN_PRODUCTO.UNIDADES%TYPE;
  l_importe RESUMEN_PRODUCTO.IMPORTE%TYPE;
  l_rotacion RESUMEN_PRODUCTO.ROTACION%TYPE;
  l_filas PLS_INTEGER := 0;
BEGIN
  FOR p IN (SELECT ID_PRODUCTO FROM PRODUCTO) LOOP
    SELECT NVL(SUM(CANTIDAD), 0), NVL(SUM(IMPORTE), 0)
    INTO l_unidades, l_importe
    FROM VENTA_DETALLE
    WHERE ID_PRODUCTO = p.ID_PRODUCTO;

    IF l_importe >= 155000 THEN
      l_rotacion := 'ALTA';
    ELSIF l_importe >= 125000 THEN
      l_rotacion := 'MEDIA';
    ELSE
      l_rotacion := 'BAJA';
    END IF;

    INSERT INTO RESUMEN_PRODUCTO (ID_PRODUCTO, UNIDADES, IMPORTE, ROTACION)
    VALUES (p.ID_PRODUCTO, l_unidades, l_importe, l_rotacion);

    l_filas := l_filas + 1;
  END LOOP;
  COMMIT;
  DBMS_OUTPUT.PUT_LINE('A resumen con bucle: ' || l_filas || ' filas en ' || (DBMS_UTILITY.GET_TIME - l_inicio) / 100 || ' s');
END;
/
