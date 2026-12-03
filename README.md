# PL/SQL de alto rendimiento: código del libro

Scripts y mediciones del libro *PL/SQL de alto rendimiento. De fila por fila a procesos masivos en Oracle*, de Victor Garcia Espino.

Usan una tienda inventada, con datos generados. Todo el código está pensado para Oracle Database 19c o posterior y se probó en Oracle AI Database 26ai Free.

**Úsalos en una base de datos de práctica, nunca en la de tu trabajo**: crean tablas de millones de filas, vacían memorias y provocan bloqueos a propósito.

## Qué hay

- `codigo/`: un script por ejemplo. El nombre empieza por el número del capítulo: `cap06_c_forall_save_exceptions.sql`.
- `codigo/cap12_aplicacion/`: la aplicación en .NET 10 del capítulo 12.
- `mediciones/`: la salida real de cada corrida, que respalda los números del libro, y los scripts con que se hicieron.

## Cómo empezar

1. Monta una base de datos de práctica. Con Docker:

   ```
   docker run -d --name oracle-libro -p 127.0.0.1:1522:1521 -e ORACLE_PASSWORD=<clave> -e APP_USER=LIBRO -e APP_USER_PASSWORD=<clave> gvenzl/oracle-free:slim
   ```

2. Como administrador, en `FREEPDB1`, ejecuta `codigo/00_permisos.sql`.
3. Con el usuario `LIBRO`, ejecuta `codigo/00_crear_esquema.sql`. Tarda unos 10 minutos.
4. Crea el paquete de medición: `codigo/cap02_1_paquete_medir.sql`.
5. Sigue el orden del libro. Cada capítulo dice qué script corresponde a cada ejemplo, y los que tienen un `0` preparan o reinician los datos.

## Avisos

- Después del capítulo 6, ejecuta `cap06_0_reiniciar.sql` antes de volver a usar los scripts de los capítulos 3, 7, 8 o 12. La clave foránea sin índice de `VENTA_NUEVA` hace muy lento el reinicio de productos; el capítulo 10 explica por qué.
- `cap07_0_tipos_y_paquete.sql` solo se puede ejecutar una vez. Para repetirlo, borra antes los tipos.
- La aplicación del capítulo 12 lee la clave de la variable de entorno `ORACLE_LIBRO_PWD`.
- Los `correr_capNN.sh` de `mediciones/` se ejecutan dentro del contenedor, con los scripts copiados en `/tmp/codigo`.
- Para borrar todo, `codigo/99_borrar_esquema.sql`, o simplemente elimina el contenedor.

## Licencia

El código se puede usar y adaptar libremente (licencia MIT, ver `LICENSE`). El texto del libro no está incluido y tiene todos los derechos reservados.

Oracle, Java y MySQL son marcas registradas de Oracle y/o sus filiales. Este proyecto es independiente y no está afiliado a Oracle Corporation.
