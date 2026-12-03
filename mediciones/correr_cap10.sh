cd /tmp/codigo
c="LIBRO/$APP_USER_PASSWORD@//localhost/FREEPDB1"

sql() {
  printf "SET SERVEROUTPUT ON\n%s\nEXIT\n" "$1" | sqlplus -s "$c" | grep -vE "^$|successfully completed|old |new "
}

echo "######## preparar"
echo exit | sqlplus -s "$c" @cap10_0_preparar.sql | grep -E "ORA-|created"
sql "TRUNCATE TABLE VENTA_NUEVA;
TRUNCATE TABLE ERR\$_VENTA_NUEVA;
@cap06_d_log_errors.sql"
echo exit | sqlplus -s "$c" @cap10_0_reiniciar.sql > /dev/null

echo "######## 1. una sesion espera a otra"
sql "@cap10_a_sesion_bloquea.sql 8" &
sleep 1
sql "@cap10_b_sesion_espera.sql"
wait

echo "######## 1b. NOWAIT y WAIT 2"
sql "@cap10_a_sesion_bloquea.sql 6" &
sleep 1
sql "@cap10_c_nowait.sql"
wait

for indice in sin con; do
  echo "######## 2. clave foranea $indice indice"
  if [ "$indice" = "con" ]; then
    sql "CREATE INDEX IX_VENTA_NUEVA_PRODUCTO ON VENTA_NUEVA (ID_PRODUCTO);"
  fi
  for n in 1 2; do
    sql "@cap10_d_borrar_productos.sql 2000"
  done
  sql "@cap10_e_inserta_hijo_y_espera.sql 8" &
  sleep 1
  sql "@cap10_f_borra_padre.sql"
  wait
done
sql "DROP INDEX IX_VENTA_NUEVA_PRODUCTO;"

echo "######## 3. cola sin bloqueo"
echo exit | sqlplus -s "$c" @cap10_0_reiniciar.sql > /dev/null
sql "@cap10_h_trabajador_sin_bloqueo.sql 1" &
sql "@cap10_h_trabajador_sin_bloqueo.sql 2" &
wait
sql "SELECT COUNT(*) AS procesados, COUNT(DISTINCT ID_TRABAJO) AS distintos, COUNT(*) - COUNT(DISTINCT ID_TRABAJO) AS repetidos FROM COLA_PROCESADO;"

echo "######## 3b. cola con SKIP LOCKED"
echo exit | sqlplus -s "$c" @cap10_0_reiniciar.sql > /dev/null
sql "@cap10_g_trabajador_skip_locked.sql 1" &
sql "@cap10_g_trabajador_skip_locked.sql 2" &
wait
sql "SELECT COUNT(*) AS procesados, COUNT(DISTINCT ID_TRABAJO) AS distintos, COUNT(*) - COUNT(DISTINCT ID_TRABAJO) AS repetidos FROM COLA_PROCESADO;"

echo "######## 4. tomar un pedido: leer y despues actualizar"
echo exit | sqlplus -s "$c" @cap10_0_reiniciar.sql > /dev/null
sql "@cap10_i_tomar_leer_y_actualizar.sql 1" &
sql "@cap10_i_tomar_leer_y_actualizar.sql 2" &
wait
sql "SELECT ESTADO, TOMADO_POR FROM PEDIDO;"

echo "######## 4b. tomar un pedido: UPDATE condicionado"
echo exit | sqlplus -s "$c" @cap10_0_reiniciar.sql > /dev/null
sql "@cap10_j_tomar_condicionado.sql 1" &
sql "@cap10_j_tomar_condicionado.sql 2" &
wait
sql "SELECT ESTADO, TOMADO_POR FROM PEDIDO;"

echo "######## 5. orden opuesto"
sql "@cap10_k_deadlock.sql 1 2" &
sleep 0.5
sql "@cap10_k_deadlock.sql 2 1" &
wait

echo "######## 5b. mismo orden"
sql "@cap10_k_deadlock.sql 1 2" &
sleep 0.5
sql "@cap10_k_deadlock.sql 1 2" &
wait
echo "######## fin"
