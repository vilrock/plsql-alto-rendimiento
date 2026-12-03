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
BEGIN
  OPEN c_pendientes;
  IF '&1' = 'TRAER' THEN
    FETCH c_pendientes BULK COLLECT INTO l_ids LIMIT 50;
    DBMS_OUTPUT.PUT_LINE('Sesion 1: abri el cursor y traje ' || l_ids.COUNT || ' filas; espero 5 s sin COMMIT');
  ELSE
    DBMS_OUTPUT.PUT_LINE('Sesion 1: abri el cursor sin traer filas; espero 5 s sin COMMIT');
  END IF;
  CLOSE c_pendientes;
  DBMS_SESSION.SLEEP(5);
  ROLLBACK;
END;
/
