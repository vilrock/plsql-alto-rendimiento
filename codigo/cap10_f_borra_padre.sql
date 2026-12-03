SET SERVEROUTPUT ON

DECLARE
  l_inicio PLS_INTEGER := DBMS_UTILITY.GET_TIME;
BEGIN
  DELETE FROM PRODUCTO WHERE ID_PRODUCTO = 20001;
  DBMS_OUTPUT.PUT_LINE('Sesion 2: borre el producto 20001, que no tiene ventas, despues de esperar ' || (DBMS_UTILITY.GET_TIME - l_inicio) / 100 || ' s');
  ROLLBACK;
END;
/
