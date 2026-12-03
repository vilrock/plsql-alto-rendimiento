CREATE OR REPLACE PACKAGE MEDIR AS
  PROCEDURE INICIAR;
  PROCEDURE MOSTRAR(P_ETIQUETA IN VARCHAR2);
END MEDIR;
/

CREATE OR REPLACE PACKAGE BODY MEDIR AS
  TYPE t_valores IS TABLE OF NUMBER INDEX BY VARCHAR2(64);

  g_inicio t_valores;
  g_tiempo NUMBER;
  g_cpu NUMBER;

  FUNCTION LEER RETURN t_valores IS
    l_valores t_valores;
  BEGIN
    FOR r IN (
      SELECT n.NAME, s.VALUE
      FROM V$MYSTAT s
      JOIN V$STATNAME n ON n.STATISTIC# = s.STATISTIC#
      WHERE n.NAME IN ('session logical reads', 'physical reads', 'redo size', 'execute count', 'parse count (total)', 'user commits')
    ) LOOP
      l_valores(r.NAME) := r.VALUE;
    END LOOP;
    RETURN l_valores;
  END LEER;

  PROCEDURE INICIAR IS
  BEGIN
    g_inicio := LEER;
    g_tiempo := DBMS_UTILITY.GET_TIME;
    g_cpu := DBMS_UTILITY.GET_CPU_TIME;
  END INICIAR;

  PROCEDURE MOSTRAR(P_ETIQUETA IN VARCHAR2) IS
    l_tiempo NUMBER := DBMS_UTILITY.GET_TIME - g_tiempo;
    l_cpu NUMBER := DBMS_UTILITY.GET_CPU_TIME - g_cpu;
    l_fin t_valores := LEER;
    l_nombre VARCHAR2(64);
  BEGIN
    DBMS_OUTPUT.PUT_LINE('== ' || P_ETIQUETA);
    DBMS_OUTPUT.PUT_LINE('tiempo (s): ' || TO_CHAR(l_tiempo / 100, 'FM999990.00'));
    DBMS_OUTPUT.PUT_LINE('cpu (s): ' || TO_CHAR(l_cpu / 100, 'FM999990.00'));
    l_nombre := l_fin.FIRST;
    WHILE l_nombre IS NOT NULL LOOP
      DBMS_OUTPUT.PUT_LINE(l_nombre || ': ' || (l_fin(l_nombre) - g_inicio(l_nombre)));
      l_nombre := l_fin.NEXT(l_nombre);
    END LOOP;
  END MOSTRAR;
END MEDIR;
/
