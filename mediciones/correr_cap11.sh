cd /tmp/codigo
c="LIBRO/$APP_USER_PASSWORD@//localhost/FREEPDB1"

sql() {
  printf "SET SERVEROUTPUT ON\n%s\nEXIT\n" "$1" | sqlplus -s "$c" | grep -vE "^$|successfully completed"
}

printf "ALTER SESSION SET CONTAINER = FREEPDB1;\nGRANT SELECT ON SYS.V_\$SESSION_LONGOPS TO LIBRO;\nEXIT\n" | sqlplus -s / as sysdba | grep -E "ORA-|Grant"
echo "######## preparar"
printf "@cap11_0_preparar.sql\nSHOW ERRORS PACKAGE BODY REGISTRO\nEXIT\n" | sqlplus -s "$c" | grep -vE "^$"

echo "######## A. registro en la misma transaccion"
sql "@cap11_a_registro_que_se_pierde.sql"

echo "######## B. registro autonomo"
sql "@cap11_b_registro_autonomo.sql"

echo "######## C. costo"
for n in 1 2; do
  sql "@cap11_c_costo_registro.sql"
done

echo "######## D. avance visible desde otra sesion"
echo exit | sqlplus -s "$c" @cap01_0_reiniciar.sql > /dev/null
sql "@cap11_d_avance_visible.sql" &
sleep 12
sql "@cap11_e_mirar_avance.sql"
wait
sql "SELECT TO_CHAR(FECHA, 'HH24:MI:SS') AS hora, MENSAJE, FILAS FROM PROCESO_LOG WHERE PROCESO = 'RECALCULO_IMPORTE' ORDER BY ID_LOG;"

echo "######## F. transaccion autonoma contra si misma"
sql "@cap11_f_autonoma_contra_si_misma.sql"
echo "######## fin"
