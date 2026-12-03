SET SERVEROUTPUT ON
SET VERIFY OFF

DECLARE
  TYPE t_ids IS TABLE OF COLA_TRABAJO.ID_TRABAJO%TYPE;
  l_ids t_ids;
  l_trabajador PLS_INTEGER := &1;
  l_total PLS_INTEGER := 0;
BEGIN
  LOOP
    SELECT ID_TRABAJO
    BULK COLLECT INTO l_ids
    FROM COLA_TRABAJO
    WHERE ESTADO = 'P'
    AND ROWNUM <= 50;
    EXIT WHEN l_ids.COUNT = 0;

    DBMS_SESSION.SLEEP(0.05);

    FORALL i IN 1 .. l_ids.COUNT
      UPDATE COLA_TRABAJO SET ESTADO = 'T' WHERE ID_TRABAJO = l_ids(i);
    FORALL i IN 1 .. l_ids.COUNT
      INSERT INTO COLA_PROCESADO (ID_TRABAJO, TRABAJADOR) VALUES (l_ids(i), l_trabajador);
    COMMIT;
    l_total := l_total + l_ids.COUNT;
  END LOOP;
  DBMS_OUTPUT.PUT_LINE('Trabajador ' || l_trabajador || ' sin bloqueo proceso ' || l_total || ' trabajos');
END;
/
