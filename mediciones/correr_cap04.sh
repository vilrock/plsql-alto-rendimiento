cd /tmp/codigo
c="LIBRO/$APP_USER_PASSWORD@//localhost/FREEPDB1"

medir() {
  printf "SET SERVEROUTPUT ON\n%s\nEXEC MEDIR.INICIAR\n%s\nEXEC MEDIR.MOSTRAR('%s')\n@cap04_pga.sql\nEXIT\n" "$2" "$3" "$1" | sqlplus -s "$c" | grep -E "filas|== |tiempo|cpu|execute count|logical reads|^ *[0-9.]+$|ORA-|PLS-"
}

for n in 1 2; do
  echo "######## corrida $n"
  medir base "" ""
  medir A "" "@cap04_a_for_implicito.sql"
  medir A_nivel1 "ALTER SESSION SET PLSQL_OPTIMIZE_LEVEL = 1;" "@cap04_a_for_implicito.sql"
  medir B "" "@cap04_b_fetch_fila.sql"
  medir C "" "@cap04_c_bulk_sin_limit.sql"
  for l in 10 100 1000 10000 100000; do
    medir "D_$l" "" "@cap04_d_bulk_limit.sql $l"
  done
done

echo "######## salida con NOTFOUND y con COUNT"
printf "@cap04_e_error_notfound.sql\n@cap04_f_salida_correcta.sql\nEXIT\n" | sqlplus -s "$c" | grep -E "filas|ORA-"
echo "######## fin"
