cd /tmp/codigo
c="LIBRO/$APP_USER_PASSWORD@//localhost/FREEPDB1"

medir() {
  echo exit | sqlplus -s "$c" @$2 > /dev/null
  printf "SET SERVEROUTPUT ON\nEXEC MEDIR.INICIAR\n@%s.sql\nEXEC MEDIR.MOSTRAR('%s')\n@cap02_6_espera_por_redo.sql\nSET HEADING ON FEEDBACK OFF\n@cap13_d_esperas_de_la_sesion.sql\nEXIT\n" "$3" "$1" | sqlplus -s "$c" | grep -E "^== |tiempo|cpu|redo size|physical reads|espera por|ORA-|log file|direct path|db file|buffer|free"
}

if [ "$1" = "solo_e" ]; then
  for n in 1 2; do
    echo "######## corrida $n"
    medir E cap01_0_reiniciar.sql cap01_e_merge
    medir F cap01_0_reiniciar.sql cap01_f_update_sobre_join
  done
else
  for n in 1 2; do
    echo "######## corrida $n"
    medir A cap01_0_reiniciar.sql cap01_a_fila_por_fila
    medir B cap01_0_reiniciar.sql cap01_b_fila_por_fila_con_join
    medir C cap01_0_reiniciar.sql cap01_c_por_lotes
    medir D cap01_0_reiniciar.sql cap01_d_una_sentencia
    medir E cap01_0_reiniciar.sql cap01_e_merge
    medir F cap01_0_reiniciar.sql cap01_f_update_sobre_join
    medir G cap01_0_reiniciar.sql cap01_g_merge_por_producto
    medir CARGA_ORIGINAL cap13_0_reiniciar.sql cap13_a_carga_original
    medir CARGA_FINAL cap13_0_reiniciar.sql cap13_c_carga_final
  done
fi
echo "######## fin"
