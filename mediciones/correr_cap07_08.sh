cd /tmp/codigo
c="LIBRO/$APP_USER_PASSWORD@//localhost/FREEPDB1"

medir() {
  echo exit | sqlplus -s "$c" @cap03_0_reiniciar.sql > /dev/null
  printf "SET SERVEROUTPUT ON\nEXEC MEDIR.INICIAR\n%s\nEXEC MEDIR.MOSTRAR('%s')\nSET HEADING OFF FEEDBACK OFF\nSELECT 'productos ' || COUNT(*) || ' suma ' || SUM(PRECIO_LISTA) FROM PRODUCTO;\nEXIT\n" "$2" "$1" | sqlplus -s "$c" | grep -vE "^$|successfully completed|parse count|physical reads|user commits"
}

echo "######## compilar"
printf "@cap07_0_tipos_y_paquete.sql\nSHOW ERRORS PACKAGE BODY PRECIOS\nEXIT\n" | sqlplus -s "$c" | grep -vE "^$"

echo "######## anchos del tipo contra la tabla"
printf "@cap07_d_anchos_tipo_vs_tabla.sql\nEXIT\n" | sqlplus -s "$c" | grep -vE "^$"

echo "######## NOCOPY"
for n in 1 2; do
  printf "@cap07_c_nocopy.sql\nEXIT\n" | sqlplus -s "$c" | grep -E " s$|ORA-"
done

for n in 1 2; do
  echo "######## corrida $n"
  medir A "@cap07_a_llamar_uno_por_fila.sql"
  medir B "@cap07_b_llamar_lote_forall.sql"
  medir C "@cap08_c_llamar_lote_merge_por_fila.sql"
  medir D "@cap08_d_llamar_lote_sql.sql"
done

echo "######## estimacion de filas de TABLE()"
echo exit | sqlplus -s "$c" @cap03_0_reiniciar.sql > /dev/null
printf "@cap08_e_estimacion_table.sql\nEXIT\n" | sqlplus -s "$c" | grep -vE "^$"
echo exit | sqlplus -s "$c" @cap03_0_reiniciar.sql > /dev/null
echo "######## fin"
