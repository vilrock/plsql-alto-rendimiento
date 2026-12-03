SET SERVEROUTPUT ON

DECLARE
  TYPE t_numeros IS TABLE OF NUMBER;
  l_numeros t_numeros := t_numeros();
  l_inicio PLS_INTEGER;

  PROCEDURE LEER(P_NUMEROS IN t_numeros) IS
    l_valor NUMBER;
  BEGIN
    l_valor := P_NUMEROS(1);
  END LEER;

  PROCEDURE CAMBIAR(P_NUMEROS IN OUT t_numeros) IS
  BEGIN
    P_NUMEROS(1) := P_NUMEROS(1) + 1;
  END CAMBIAR;

  PROCEDURE CAMBIAR_SIN_COPIA(P_NUMEROS IN OUT NOCOPY t_numeros) IS
  BEGIN
    P_NUMEROS(1) := P_NUMEROS(1) + 1;
  END CAMBIAR_SIN_COPIA;
BEGIN
  l_numeros.EXTEND(1000000);
  FOR i IN 1 .. l_numeros.COUNT LOOP
    l_numeros(i) := i;
  END LOOP;

  l_inicio := DBMS_UTILITY.GET_TIME;
  FOR i IN 1 .. 50 LOOP
    LEER(l_numeros);
  END LOOP;
  DBMS_OUTPUT.PUT_LINE('IN: 50 llamadas en ' || (DBMS_UTILITY.GET_TIME - l_inicio) / 100 || ' s');

  l_inicio := DBMS_UTILITY.GET_TIME;
  FOR i IN 1 .. 50 LOOP
    CAMBIAR(l_numeros);
  END LOOP;
  DBMS_OUTPUT.PUT_LINE('IN OUT: 50 llamadas en ' || (DBMS_UTILITY.GET_TIME - l_inicio) / 100 || ' s');

  l_inicio := DBMS_UTILITY.GET_TIME;
  FOR i IN 1 .. 50 LOOP
    CAMBIAR_SIN_COPIA(l_numeros);
  END LOOP;
  DBMS_OUTPUT.PUT_LINE('IN OUT NOCOPY: 50 llamadas en ' || (DBMS_UTILITY.GET_TIME - l_inicio) / 100 || ' s');
END;
/
