using System.Diagnostics;
using Oracle.ManagedDataAccess.Client;

var clave = Environment.GetEnvironmentVariable("ORACLE_LIBRO_PWD")
    ?? throw new InvalidOperationException("Falta la variable ORACLE_LIBRO_PWD");
var cadena = $"User Id=LIBRO;Password={clave};Data Source=localhost:1522/FREEPDB1";

using var conexion = new OracleConnection(cadena);
conexion.Open();

var precios = LeerPrecios(conexion);
Console.WriteLine($"Precios leidos en memoria: {precios.Count}");

for (var corrida = 1; corrida <= 2; corrida++)
{
    Console.WriteLine($"######## corrida {corrida}");
    Medir(conexion, "A. Una llamada por fila", () => GuardarUnoPorUno(conexion, precios));
    Medir(conexion, "B. Arreglo enlazado de 10.000", () => GuardarConArregloEnlazado(conexion, precios, 10000));
    Medir(conexion, "C. Arreglos asociativos de 10.000", () => GuardarConArreglosAsociativos(conexion, precios, 10000));
}

static List<Precio> LeerPrecios(OracleConnection conexion)
{
    var lista = new List<Precio>();
    using var comando = new OracleCommand("SELECT ID_PRODUCTO, NOMBRE, ID_CATEGORIA, PRECIO_LISTA FROM PRECIO_NUEVO ORDER BY ID_PRODUCTO", conexion);
    using var lector = comando.ExecuteReader();
    while (lector.Read())
    {
        lista.Add(new Precio(lector.GetInt64(0), lector.GetString(1), lector.GetInt32(2), lector.GetDecimal(3)));
    }
    return lista;
}

static void Medir(OracleConnection conexion, string nombre, Action accion)
{
    Reiniciar(conexion);
    var viajesAntes = Estadistica(conexion, "SQL*Net roundtrips to/from client");
    var ejecucionesAntes = Estadistica(conexion, "execute count");
    var reloj = Stopwatch.StartNew();
    accion();
    reloj.Stop();
    var viajes = Estadistica(conexion, "SQL*Net roundtrips to/from client") - viajesAntes - 1;
    var ejecuciones = Estadistica(conexion, "execute count") - ejecucionesAntes - 1;
    var (productos, suma) = Verificar(conexion);
    Console.WriteLine($"{nombre}: {reloj.Elapsed.TotalSeconds:F2} s, {viajes} viajes de red, {ejecuciones} ejecuciones, {productos} productos, suma {suma}");
}

static void GuardarUnoPorUno(OracleConnection conexion, List<Precio> precios)
{
    using var transaccion = conexion.BeginTransaction();
    using var comando = new OracleCommand("BEGIN PRECIOS.GUARDAR_UNO(:id, :nombre, :categoria, :precio); END;", conexion);
    var id = comando.Parameters.Add("id", OracleDbType.Int64);
    var nombre = comando.Parameters.Add("nombre", OracleDbType.Varchar2, 100);
    var categoria = comando.Parameters.Add("categoria", OracleDbType.Int32);
    var precio = comando.Parameters.Add("precio", OracleDbType.Decimal);
    foreach (var p in precios)
    {
        id.Value = p.IdProducto;
        nombre.Value = p.Nombre;
        categoria.Value = p.IdCategoria;
        precio.Value = p.PrecioLista;
        comando.ExecuteNonQuery();
    }
    transaccion.Commit();
}

static void GuardarConArregloEnlazado(OracleConnection conexion, List<Precio> precios, int tamanoLote)
{
    using var transaccion = conexion.BeginTransaction();
    foreach (var lote in precios.Chunk(tamanoLote))
    {
        using var comando = new OracleCommand("BEGIN PRECIOS.GUARDAR_UNO(:id, :nombre, :categoria, :precio); END;", conexion);
        comando.ArrayBindCount = lote.Length;
        comando.Parameters.Add("id", OracleDbType.Int64).Value = lote.Select(p => p.IdProducto).ToArray();
        comando.Parameters.Add("nombre", OracleDbType.Varchar2).Value = lote.Select(p => p.Nombre).ToArray();
        comando.Parameters.Add("categoria", OracleDbType.Int32).Value = lote.Select(p => p.IdCategoria).ToArray();
        comando.Parameters.Add("precio", OracleDbType.Decimal).Value = lote.Select(p => p.PrecioLista).ToArray();
        comando.ExecuteNonQuery();
    }
    transaccion.Commit();
}

static void GuardarConArreglosAsociativos(OracleConnection conexion, List<Precio> precios, int tamanoLote)
{
    using var transaccion = conexion.BeginTransaction();
    foreach (var lote in precios.Chunk(tamanoLote))
    {
        using var comando = new OracleCommand("PRECIOS.GUARDAR_LOTE_ARREGLOS", conexion);
        comando.CommandType = System.Data.CommandType.StoredProcedure;
        comando.Parameters.Add(Arreglo("P_IDS", OracleDbType.Decimal, lote.Select(p => (decimal)p.IdProducto).ToArray()));
        var nombres = Arreglo("P_NOMBRES", OracleDbType.Varchar2, lote.Select(p => p.Nombre).ToArray());
        nombres.ArrayBindSize = Enumerable.Repeat(100, lote.Length).ToArray();
        comando.Parameters.Add(nombres);
        comando.Parameters.Add(Arreglo("P_CATEGORIAS", OracleDbType.Decimal, lote.Select(p => (decimal)p.IdCategoria).ToArray()));
        comando.Parameters.Add(Arreglo("P_PRECIOS_LISTA", OracleDbType.Decimal, lote.Select(p => p.PrecioLista).ToArray()));
        comando.ExecuteNonQuery();
    }
    transaccion.Commit();
}

static OracleParameter Arreglo<T>(string nombre, OracleDbType tipo, T[] valores) => new(nombre, tipo)
{
    CollectionType = OracleCollectionType.PLSQLAssociativeArray,
    Value = valores,
    Size = valores.Length
};

static void Reiniciar(OracleConnection conexion)
{
    Ejecutar(conexion, "DELETE FROM PRODUCTO WHERE ID_PRODUCTO > 10000 AND ID_PRODUCTO <= 60000");
    Ejecutar(conexion, "MERGE INTO PRODUCTO p USING PRODUCTO_RESPALDO r ON (p.ID_PRODUCTO = r.ID_PRODUCTO) WHEN MATCHED THEN UPDATE SET p.PRECIO_LISTA = r.PRECIO_LISTA");
    Ejecutar(conexion, "COMMIT");
}

static void Ejecutar(OracleConnection conexion, string sentencia)
{
    using var comando = new OracleCommand(sentencia, conexion);
    comando.ExecuteNonQuery();
}

static long Estadistica(OracleConnection conexion, string nombre)
{
    using var comando = new OracleCommand("SELECT s.VALUE FROM V$MYSTAT s JOIN V$STATNAME n ON n.STATISTIC# = s.STATISTIC# WHERE n.NAME = :nombre", conexion);
    comando.Parameters.Add("nombre", OracleDbType.Varchar2).Value = nombre;
    return Convert.ToInt64(comando.ExecuteScalar());
}

static (long Productos, decimal Suma) Verificar(OracleConnection conexion)
{
    using var comando = new OracleCommand("SELECT COUNT(*), SUM(PRECIO_LISTA) FROM PRODUCTO WHERE ID_PRODUCTO <= 60000", conexion);
    using var lector = comando.ExecuteReader();
    lector.Read();
    return (lector.GetInt64(0), lector.GetDecimal(1));
}

record Precio(long IdProducto, string Nombre, int IdCategoria, decimal PrecioLista);
