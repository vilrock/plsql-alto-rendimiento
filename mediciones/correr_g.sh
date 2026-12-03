cd /tmp/codigo
c="LIBRO/$APP_USER_PASSWORD@//localhost/FREEPDB1"
for n in 1 2; do
  echo "== cap01_g_merge_por_producto corrida $n $(date '+%H:%M:%S')"
  echo exit | sqlplus -s "$c" @cap01_0_reiniciar.sql > /dev/null
  echo exit | sqlplus -s "$c" @cap01_g_merge_por_producto.sql
  echo exit | sqlplus -s "$c" @cap01_verificar.sql
done
printf "SET LINESIZE 200 PAGESIZE 200\nEXPLAIN PLAN SET STATEMENT_ID = 'G' FOR MERGE INTO VENTA_DETALLE v USING (SELECT p.ID_PRODUCTO, c.PORC_DESCUENTO FROM PRODUCTO p JOIN CATEGORIA c ON c.ID_CATEGORIA = p.ID_CATEGORIA) s ON (v.ID_PRODUCTO = s.ID_PRODUCTO) WHEN MATCHED THEN UPDATE SET v.IMPORTE = ROUND(v.CANTIDAD * v.PRECIO_UNITARIO * (1 - s.PORC_DESCUENTO / 100), 2);\nSELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'G', 'BASIC +ROWS +COST'));\nEXIT\n" > /tmp/plan_g.sql
sqlplus -s "$c" @/tmp/plan_g.sql
