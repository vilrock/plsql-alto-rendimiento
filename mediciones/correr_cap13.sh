cd /tmp/codigo
c="LIBRO/$APP_USER_PASSWORD@//localhost/FREEPDB1"

medir() {
  echo exit | sqlplus -s "$c" @cap13_0_reiniciar.sql > /dev/null
  printf "SET SERVEROUTPUT ON\nEXEC MEDIR.INICIAR\n%s\nEXEC MEDIR.MOSTRAR('%s')\n@cap13_verificar.sql\nEXIT\n" "$2" "$1" | sqlplus -s "$c" | grep -vE "^$|successfully completed|parse count|^-+"
}

echo "######## preparar"
printf "@cap13_0_preparar.sql\n@cap13_b_paquete_carga.sql\nSHOW ERRORS PACKAGE BODY CARGA_VENTAS\nEXIT\n" | sqlplus -s "$c" | grep -vE "^$"

for n in 1 2; do
  echo "######## corrida $n"
  medir ORIGINAL "@cap13_a_carga_original.sql"
  medir FINAL "@cap13_c_carga_final.sql"
done

echo "######## registro de la ultima carga final"
printf "SET LINESIZE 200\nCOLUMN mensaje FORMAT A35\nSELECT TO_CHAR(FECHA, 'HH24:MI:SS.FF2') AS hora, MENSAJE, FILAS FROM PROCESO_LOG WHERE PROCESO = 'CARGA_VENTAS' ORDER BY ID_LOG;\nEXIT\n" | sqlplus -s "$c" | grep -vE "^$"
echo "######## fin"
