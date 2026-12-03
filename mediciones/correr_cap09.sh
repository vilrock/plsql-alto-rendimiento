cd /tmp/codigo
c="LIBRO/$APP_USER_PASSWORD@//localhost/FREEPDB1"

medir() {
  echo exit | sqlplus -s "$c" @cap01_0_reiniciar.sql > /dev/null
  printf "SET SERVEROUTPUT ON\nEXEC MEDIR.INICIAR\n%s\nEXEC MEDIR.MOSTRAR('%s')\nEXIT\n" "$2" "$1" | sqlplus -s "$c" | grep -E " s,| s$|== |tiempo|cpu|redo size|user commits|ORA-|PLS-"
}

printf "ALTER SESSION SET CONTAINER = FREEPDB1;\n@cap09_0_permisos.sql\nEXIT\n" | sqlplus -s / as sysdba | grep -E "ORA-|Grant"
printf "@cap09_0_preparar.sql\nSHOW ERRORS FUNCTION UNDO_TRANSACCION_MB\nEXIT\n" | sqlplus -s "$c" | grep -vE "^$"

for n in 1 2; do
  echo "######## corrida $n"
  medir A "@cap09_a_commit_al_final.sql"
  medir B "@cap09_b_commit_por_lote.sql"
done

echo "######## proceso reanudable"
echo exit | sqlplus -s "$c" @cap01_0_reiniciar.sql > /dev/null
echo "-- primera corrida, se corta en el lote 5"
printf "SET SERVEROUTPUT ON\n@cap09_d_proceso_reanudable.sql 5\nSELECT COUNT(IMPORTE) AS con_importe FROM VENTA_DETALLE;\nSELECT ULTIMO_ID_VENTA, FILAS_PROCESADAS FROM PROCESO_AVANCE;\nEXIT\n" | sqlplus -s "$c" | grep -vE "^$|successfully"
echo "-- segunda corrida, sin corte"
printf "SET SERVEROUTPUT ON\n@cap09_d_proceso_reanudable.sql 0\n@cap01_verificar.sql\nEXIT\n" | sqlplus -s "$c" | grep -vE "^$|successfully"

echo "######## COMMIT por fila"
medir C "@cap09_c_commit_por_fila.sql"
echo "######## fin"
