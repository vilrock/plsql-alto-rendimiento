cd /tmp/codigo
c="LIBRO/$APP_USER_PASSWORD@//localhost/FREEPDB1"

medir() {
  echo exit | sqlplus -s "$c" @cap06_0_reiniciar.sql > /dev/null
  printf "SET SERVEROUTPUT ON\nEXEC MEDIR.INICIAR\n%s\nEXEC MEDIR.MOSTRAR('%s')\n@cap06_verificar.sql\nEXIT\n" "$2" "$1" | sqlplus -s "$c" | grep -vE "^$|successfully completed|parse count|physical reads|user commits|^-+"
}

echo exit | sqlplus -s "$c" @cap06_0_preparar.sql | grep -E "ORA-|rows created"

for n in 1 2; do
  echo "######## corrida $n"
  medir A "@cap06_a_fila_con_excepcion.sql"
  medir C "@cap06_c_forall_save_exceptions.sql"
  medir D "@cap06_d_log_errors.sql"
done

echo "######## FORALL sin SAVE EXCEPTIONS"
echo exit | sqlplus -s "$c" @cap06_0_reiniciar.sql > /dev/null
printf "@cap06_b_forall_sin_save.sql\nEXIT\n" | sqlplus -s "$c" | grep -vE "^$|successfully"

echo "######## mensajes guardados con SAVE EXCEPTIONS"
echo exit | sqlplus -s "$c" @cap06_0_reiniciar.sql > /dev/null
printf "@cap06_c_forall_save_exceptions.sql\n@cap06_e_mensajes.sql\nSELECT SECUENCIA, CODIGO_ERROR FROM CARGA_ERROR WHERE SECUENCIA > 200000 ORDER BY SECUENCIA FETCH FIRST 5 ROWS ONLY;\nEXIT\n" | sqlplus -s "$c" | grep -vE "^$|successfully"

echo "######## mensajes con LOG ERRORS"
echo exit | sqlplus -s "$c" @cap06_0_reiniciar.sql > /dev/null
printf "@cap06_d_log_errors.sql\nSET LINESIZE 200\nCOLUMN ora_err_mesg\$ FORMAT A100\nSELECT ORA_ERR_NUMBER\$, MIN(ORA_ERR_MESG\$) AS ora_err_mesg\$ FROM ERR\$_VENTA_NUEVA GROUP BY ORA_ERR_NUMBER\$;\nEXIT\n" | sqlplus -s "$c" | grep -vE "^$|successfully"
echo "######## fin"
