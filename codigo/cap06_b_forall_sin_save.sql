SET SERVEROUTPUT ON

DECLARE
  CURSOR c_carga IS
    SELECT ID_VENTA, NRO_LINEA, ID_PRODUCTO, FECHA_VENTA, CANTIDAD, PRECIO_UNITARIO
    FROM VENTA_CARGA
    ORDER BY SECUENCIA;
  TYPE t_carga IS TABLE OF c_carga%ROWTYPE;
  l_carga t_carga;
  l_cargadas NUMBER;
BEGIN
  OPEN c_carga;
  FETCH c_carga BULK COLLECT INTO l_carga LIMIT 10000;
  CLOSE c_carga;

  BEGIN
    FORALL i IN 1 .. l_carga.COUNT
      INSERT INTO VENTA_NUEVA (ID_VENTA, NRO_LINEA, ID_PRODUCTO, FECHA_VENTA, CANTIDAD, PRECIO_UNITARIO)
      VALUES (l_carga(i).ID_VENTA, l_carga(i).NRO_LINEA, l_carga(i).ID_PRODUCTO, l_carga(i).FECHA_VENTA, l_carga(i).CANTIDAD, l_carga(i).PRECIO_UNITARIO);
  EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
  END;

  SELECT COUNT(*) INTO l_cargadas FROM VENTA_NUEVA;
  DBMS_OUTPUT.PUT_LINE('Filas del lote: ' || l_carga.COUNT || ', filas que quedaron insertadas: ' || l_cargadas);
  ROLLBACK;
END;
/
