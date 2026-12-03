cd /tmp/codigo
c="LIBRO/$APP_USER_PASSWORD@//localhost/FREEPDB1"
pga() {
  printf "SET SERVEROUTPUT ON\nSET HEADING OFF FEEDBACK OFF\n%s\n@cap04_pga.sql\nEXIT\n" "$2" | sqlplus -s "$c" | tr -s ' \t' ' ' | grep -E "[0-9]" | tail -1 | sed "s/^/$1 PGA MB:/"
}
for n in 1 2; do
  pga base ""
  pga A "@cap04_a_for_implicito.sql"
  pga B "@cap04_b_fetch_fila.sql"
  pga C "@cap04_c_bulk_sin_limit.sql"
  for l in 10 100 1000 10000 100000; do pga "D_$l" "@cap04_d_bulk_limit.sql $l"; done
done
