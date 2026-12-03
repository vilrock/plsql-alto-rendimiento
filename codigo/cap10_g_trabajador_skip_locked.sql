SET SERVEROUTPUT ON
SET VERIFY OFF

DECLARE
  CURSOR c_pendientes IS
    SELECT ID_TRABAJO
    FROM COLA_TRABAJO
    WHERE ESTADO = 'P'
    FOR UPDATE SKIP LOCKED;
  TYPE t_ids IS TABLE OF COLA_TRABAJO.ID_TRABAJO%TYPE;
  l_ids t_ids;
  l_trabajador PLS_INTEGER := &1;
  l_total PLS_INTEGER := 0;
BEGIN
  LOOP
    OPEN c_pendientes;
    FETCH c_pendientes BULK COLLECT INTO l_ids LIMIT 50;
    CLOSE c_pendientes;
    EXIT WHEN l_ids.COUNT = 0;

    DBMS_SESSION.SLEEP(0.05);

    FORALL i IN 1 .. l_ids.COUNT
      UPDATE COLA_TRABAJO SET ESTADO = 'T' WHERE ID_TRABAJO = l_ids(i);
    FORALL i IN 1 .. l_ids.COUNT
      INSERT INTO COLA_PROCESADO (ID_TRABAJO, TRABAJADOR) VALUES (l_ids(i), l_trabajador);
    COMMIT;
    l_total := l_total + l_ids.COUNT;
  END LOOP;
  DBMS_OUTPUT.PUT_LINE('Trabajador ' || l_trabajador || ' con SKIP LOCKED proceso ' || l_total || ' trabajos');
END;
/
