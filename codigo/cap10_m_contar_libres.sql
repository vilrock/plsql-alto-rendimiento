SET SERVEROUTPUT ON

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
  FETCH c_pendientes BULK COLLECT INTO l_ids;
  CLOSE c_pendientes;
  DBMS_OUTPUT.PUT_LINE('Sesion 2: pude bloquear ' || l_ids.COUNT || ' de los 1000 trabajos');
  ROLLBACK;
END;
/
