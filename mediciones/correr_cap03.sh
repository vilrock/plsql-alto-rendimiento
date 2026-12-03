cd /tmp/codigo
c="LIBRO/$APP_USER_PASSWORD@//localhost/FREEPDB1"

medir() {
  echo exit | sqlplus -s "$c" @cap03_0_reiniciar.sql > /dev/null
  printf "SET SERVEROUTPUT ON\nEXEC MEDIR.INICIAR\n@%s.sql\nEXEC MEDIR.MOSTRAR('%s')\n@cap03_verificar.sql\nEXIT\n" "$1" "$2" | sqlplus -s "$c" | grep -vE "^$|successfully completed"
}

for n in 1 2; do
  echo "######## corrida $n"
  medir cap03_a_resumen_bucle A
  medir cap03_b_resumen_insert_select B
  medir cap03_c_carga_precios_bucle C
  medir cap03_d_carga_precios_merge D
done

echo exit | sqlplus -s "$c" @cap03_0_reiniciar.sql > /dev/null
for s in cap03_e_error_ora01779 cap03_f_merge_promocion cap03_g_error_ora30926 cap03_h_update_con_clave_unica; do
  echo "######## $s"
  echo exit | sqlplus -s "$c" @$s.sql
done
echo "######## fin"
