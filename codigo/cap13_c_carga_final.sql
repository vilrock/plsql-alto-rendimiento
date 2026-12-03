SET SERVEROUTPUT ON

DECLARE
  l_inicio PLS_INTEGER := DBMS_UTILITY.GET_TIME;
  l_cargadas NUMBER;
  l_rechazadas NUMBER;
BEGIN
  CARGA_VENTAS.PROCESAR(1, l_cargadas, l_rechazadas);
  DBMS_OUTPUT.PUT_LINE('Carga final: ' || l_cargadas || ' ventas cargadas y ' || l_rechazadas || ' rechazadas en ' || (DBMS_UTILITY.GET_TIME - l_inicio) / 100 || ' s');
END;
/
