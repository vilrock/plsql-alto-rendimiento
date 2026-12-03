cd /tmp/codigo
c="LIBRO/$APP_USER_PASSWORD@//localhost/FREEPDB1"
for v in cap01_a_fila_por_fila cap01_b_fila_por_fila_con_join cap01_c_por_lotes cap01_d_una_sentencia cap01_e_merge cap01_f_update_sobre_join; do
  echo "== $v $(date '+%H:%M:%S')"
  echo exit | sqlplus -s "$c" @cap01_0_reiniciar.sql > /dev/null
  echo exit | sqlplus -s "$c" @$v.sql
  echo exit | sqlplus -s "$c" @cap01_verificar.sql
done
echo "== fin $(date '+%H:%M:%S')"
