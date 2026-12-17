using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using BE;

namespace ORM
{
    public class SesionGrabadaRepository : RepositoryBase<SesionGrabada_BE, int>
    {
        public SesionGrabadaRepository() : base() { }

        public override void Alta(SesionGrabada_BE s)
        {
            string sql = @"
                INSERT INTO SesionGrabadaTable
                    (id_categoria, id_usuario, id_dispositivo, fecha_sesion, estado_sesion,
                     nombre_sesion, objetivo_sesion,
                     rango_edad_tester, genero_tester, familiaridad_tester,
                     duracion_seg_sesion, muestras_sesion, bytes_video_sesion, desfase_mirada_ms_sesion)
                VALUES
                    (@idCategoria, @idUsuario, @idDispositivo, @fecha, @estado,
                     @nombre, @objetivo,
                     @edad, @genero, @familiaridad,
                     @duracion, @muestras, @bytes, @desfase);
                SELECT CAST(SCOPE_IDENTITY() AS int);";

            s.IdSesion = Gestor.EjecutarScalar<int>(sql,
                new SqlParameter("@idCategoria", s.IdCategoria),
                new SqlParameter("@idUsuario", s.IdUsuario),
                new SqlParameter("@idDispositivo", s.IdDispositivo),
                new SqlParameter("@fecha", s.Fecha),
                new SqlParameter("@estado", s.Estado),
                new SqlParameter("@nombre", ValorONulo(CifradoBD_ORM.Cifrar(s.Nombre))),
                new SqlParameter("@objetivo", ValorONulo(CifradoBD_ORM.Cifrar(s.Objetivo))),
                new SqlParameter("@edad", ValorONulo(CifradoBD_ORM.Cifrar(s.RangoEdad))),
                new SqlParameter("@genero", ValorONulo(CifradoBD_ORM.Cifrar(s.Genero))),
                new SqlParameter("@familiaridad", ValorONulo(CifradoBD_ORM.Cifrar(s.Familiaridad))),
                new SqlParameter("@duracion", s.DuracionSegundos),
                new SqlParameter("@muestras", s.Muestras),
                new SqlParameter("@bytes", s.BytesVideo),
                new SqlParameter("@desfase", s.DesfaseMiradaMs));
        }

        public override void Modificar(SesionGrabada_BE s)
        {
            throw new NotSupportedException();
        }

        public override SesionGrabada_BE ObtenerPorPK(int pk)
        {
            var dt = Gestor.EjecutarQuery("SELECT * FROM SesionGrabadaTable WHERE id_sesion = @id", new SqlParameter("@id", pk));
            return dt.Rows.Count == 0 ? null : Map(dt.Rows[0]);
        }

        public override List<SesionGrabada_BE> ObtenerTodos()
        {
            var lista = new List<SesionGrabada_BE>();
            foreach (DataRow row in Gestor.EjecutarQuery("SELECT * FROM SesionGrabadaTable ORDER BY fecha_sesion DESC").Rows) lista.Add(Map(row));
            return lista;
        }

        // El filtro por empresa va en el SQL (JOIN con la categoria): una sesion de otra empresa no se puede traer ni sabiendo su ID.
        private const string SQL_CON_DATOS = @"
            SELECT s.*, c.nombre_categoria, c.tipo_activo_digital_categoria,
                   u.nombre_usuario AS analista_nombre, u.apellido_usuario AS analista_apellido,
                   c.flujo_analizado_categoria AS flujo_categoria,
                   COALESCE(vj.plataforma_videojuego, aw.dispositivo_objetivo_appweb) AS plataforma_categoria,
                   COALESCE(am.sistema_operativo_appmovil, sw.sistema_operativo_software) AS so_categoria,
                   pu.canal_distribucion_publicidad AS canal_categoria
            FROM SesionGrabadaTable s
            INNER JOIN CategoriaTable c ON c.id_categoria = s.id_categoria
            LEFT JOIN UsuarioTable u ON u.id_usuario = s.id_usuario
            LEFT JOIN CategoriaAppWebTable aw ON aw.id_categoria = c.id_categoria
            LEFT JOIN CategoriaAppMovilTable am ON am.id_categoria = c.id_categoria
            LEFT JOIN CategoriaPublicidadTable pu ON pu.id_categoria = c.id_categoria
            LEFT JOIN CategoriaSoftwareTable sw ON sw.id_categoria = c.id_categoria
            LEFT JOIN CategoriaVideojuegoTable vj ON vj.id_categoria = c.id_categoria
            WHERE c.id_empresa = @idEmpresa";

        public List<SesionGrabada_BE> ObtenerPorEmpresa(int idEmpresa)
        {
            var dt = Gestor.EjecutarQuery(SQL_CON_DATOS + " ORDER BY s.fecha_sesion DESC", new SqlParameter("@idEmpresa", idEmpresa));
            var lista = new List<SesionGrabada_BE>();
            foreach (DataRow row in dt.Rows) lista.Add(Map(row));
            return lista;
        }

        public SesionGrabada_BE ObtenerDeEmpresa(int idEmpresa, int idSesion)
        {
            var dt = Gestor.EjecutarQuery(SQL_CON_DATOS + " AND s.id_sesion = @idSesion",
                new SqlParameter("@idEmpresa", idEmpresa),
                new SqlParameter("@idSesion", idSesion));
            return dt.Rows.Count == 0 ? null : Map(dt.Rows[0]);
        }

        // El nombre esta cifrado: se cuentan aca los nombres iguales a la base o con el formato "base - algo".
        public int ContarEncadenadas(int idCategoria, string nombreBase)
        {
            var dt = Gestor.EjecutarQuery("SELECT nombre_sesion FROM SesionGrabadaTable WHERE id_categoria = @c",
                new SqlParameter("@c", idCategoria));

            int cuenta = 0;
            string prefijo = nombreBase + " - ";

            foreach (DataRow row in dt.Rows)
            {
                string nombre = Valor<string>(row, "nombre_sesion");
                if (nombre == null) continue;

                if (string.Equals(nombre, nombreBase, StringComparison.OrdinalIgnoreCase)
                    || nombre.StartsWith(prefijo, StringComparison.OrdinalIgnoreCase)) cuenta++;
            }

            return cuenta;
        }

        private static SesionGrabada_BE Map(DataRow dr)
        {
            return new SesionGrabada_BE
            {
                IdSesion = Valor<int>(dr, "id_sesion"),
                IdCategoria = Valor<int>(dr, "id_categoria"),
                IdUsuario = Valor<int>(dr, "id_usuario"),
                IdDispositivo = Valor<int>(dr, "id_dispositivo"),
                Fecha = Valor<DateTime>(dr, "fecha_sesion"),
                Estado = Valor<string>(dr, "estado_sesion"),
                Nombre = Valor<string>(dr, "nombre_sesion"),
                Objetivo = Valor<string>(dr, "objetivo_sesion"),
                RangoEdad = Valor<string>(dr, "rango_edad_tester"),
                Genero = Valor<string>(dr, "genero_tester"),
                Familiaridad = Valor<string>(dr, "familiaridad_tester"),
                DuracionSegundos = Valor<int>(dr, "duracion_seg_sesion"),
                Muestras = Valor<int>(dr, "muestras_sesion"),
                BytesVideo = Valor<long>(dr, "bytes_video_sesion"),
                DesfaseMiradaMs = Valor<int>(dr, "desfase_mirada_ms_sesion"),
                DVH = Valor<string>(dr, "DVH"),
                NombreCategoria = dr.Table.Columns.Contains("nombre_categoria") ? Valor<string>(dr, "nombre_categoria") : null,
                TipoActivo = dr.Table.Columns.Contains("tipo_activo_digital_categoria") ? Valor<string>(dr, "tipo_activo_digital_categoria") : null,
                NombreAnalista = dr.Table.Columns.Contains("analista_nombre") ? NombreCompleto(Valor<string>(dr, "analista_nombre"), Valor<string>(dr, "analista_apellido")) : null,
                Plataforma = dr.Table.Columns.Contains("plataforma_categoria") ? Valor<string>(dr, "plataforma_categoria") : null,
                SistemaOperativo = dr.Table.Columns.Contains("so_categoria") ? Valor<string>(dr, "so_categoria") : null,
                Canal = dr.Table.Columns.Contains("canal_categoria") ? Valor<string>(dr, "canal_categoria") : null,
                Flujo = dr.Table.Columns.Contains("flujo_categoria") ? Valor<string>(dr, "flujo_categoria") : null
            };
        }
    }
}
