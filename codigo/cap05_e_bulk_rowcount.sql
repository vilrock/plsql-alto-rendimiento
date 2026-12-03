SET SERVEROUTPUT ON

DECLARE
  TYPE t_ids IS TABLE OF PRODUCTO.ID_PRODUCTO%TYPE;
  l_ids t_ids := t_ids(1, 2, 99999, 3);
BEGIN
  FORALL i IN 1 .. l_ids.COUNT
    UPDATE VENTA_DETALLE
    SET IMPORTE = IMPORTE
    WHERE ID_PRODUCTO = l_ids(i);

  DBMS_OUTPUT.PUT_LINE('Total de filas: ' || SQL%ROWCOUNT);
  FOR i IN 1 .. l_ids.COUNT LOOP
    DBMS_OUTPUT.PUT_LINE('Producto ' || l_ids(i) || ': ' || SQL%BULK_ROWCOUNT(i) || ' filas');
  END LOOP;
  ROLLBACK;
END;
/
