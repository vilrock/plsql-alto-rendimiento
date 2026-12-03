SET SERVEROUTPUT ON

DECLARE
  l_inicio PLS_INTEGER;
BEGIN
  l_inicio := DBMS_UTILITY.GET_TIME;
  FOR i IN 1 .. 10000 LOOP
    REGISTRO.INFO_EN_LA_MISMA_TRANSACCION('COSTO', 'Mensaje ' || i, i);
  END LOOP;
  COMMIT;
  DBMS_OUTPUT.PUT_LINE('10.000 registros en la misma transaccion: ' || (DBMS_UTILITY.GET_TIME - l_inicio) / 100 || ' s');

  l_inicio := DBMS_UTILITY.GET_TIME;
  FOR i IN 1 .. 10000 LOOP
    REGISTRO.INFO('COSTO', 'Mensaje ' || i, i);
  END LOOP;
  DBMS_OUTPUT.PUT_LINE('10.000 registros autonomos: ' || (DBMS_UTILITY.GET_TIME - l_inicio) / 100 || ' s');
END;
/
