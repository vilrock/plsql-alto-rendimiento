cd /tmp/codigo
c="LIBRO/$APP_USER_PASSWORD@//localhost/FREEPDB1"

reiniciar() {
  echo exit | sqlplus -s "$c" @cap01_0_reiniciar.sql > /dev/null
}

medir() {
  printf "SET SERVEROUTPUT ON\nEXEC MEDIR.INICIAR\n@%s.sql\nEXEC MEDIR.MOSTRAR('%s')\n%s\nEXIT\n" "$1" "$2" "$3" | sqlplus -s "$c" | grep -vE "^$|successfully completed"
}

reiniciar
printf "ALTER SESSION SET CONTAINER = FREEPDB1;\nALTER SYSTEM FLUSH SHARED_POOL;\nEXIT\n" | sqlplus -s / as sysdba > /dev/null
medir cap01_a_fila_por_fila A "@cap02_2_sql_del_proceso.sql"

for v in "cap01_b_fila_por_fila_con_join B" "cap01_c_por_lotes C" "cap01_d_una_sentencia D" "cap01_e_merge E" "cap01_f_update_sobre_join F" "cap01_g_merge_por_producto G"; do
  set -- $v
  reiniciar
  medir "$1" "$2" ""
done

echo "== plan real D"
reiniciar
echo exit | sqlplus -s "$c" @cap02_3_plan_real_d.sql
echo "== plan real F"
reiniciar
echo exit | sqlplus -s "$c" @cap02_4_plan_real_f.sql
echo "== fin $(date '+%H:%M:%S')"
