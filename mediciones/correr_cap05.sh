cd /tmp/codigo
c="LIBRO/$APP_USER_PASSWORD@//localhost/FREEPDB1"

medir() {
  echo exit | sqlplus -s "$c" @$2 > /dev/null
  printf "SET SERVEROUTPUT ON\nEXEC MEDIR.INICIAR\n%s\nEXEC MEDIR.MOSTRAR('%s')\nSET HEADING OFF FEEDBACK OFF\n@cap04_pga.sql\nEXIT\n" "$3" "$1" | sqlplus -s "$c" | grep -E " s$|== |tiempo|cpu|execute count|logical reads|redo size|^ *[0-9.]+ *$|ORA-|PLS-" | sed -E 's/^ *([0-9.]+) *$/pga MB: \1/'
}

echo exit | sqlplus -s "$c" @cap05_0_preparar.sql > /dev/null

for n in 1 2; do
  echo "######## corrida $n"
  for l in 10 100 1000 10000 100000; do
    medir "U_$l" cap01_0_reiniciar.sql "@cap05_a_update_lotes.sql $l"
  done
  medir I_fila cap05_0_reiniciar.sql "@cap05_b_insert_fila.sql"
  medir I_forall cap05_0_reiniciar.sql "@cap05_c_insert_forall.sql"
  medir I_select cap05_0_reiniciar.sql "@cap05_d_insert_select.sql"
done

echo "######## SQL%BULK_ROWCOUNT"
printf "@cap05_e_bulk_rowcount.sql\nEXIT\n" | sqlplus -s "$c" | grep -vE "^$|successfully"
echo "######## coleccion con huecos"
printf "@cap05_f_coleccion_con_huecos.sql\nEXIT\n" | sqlplus -s "$c" | grep -vE "^$|successfully"
echo "######## fin"
