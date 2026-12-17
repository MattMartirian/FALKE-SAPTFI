using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using BE;

namespace ORM
{
    public class ResenaRepository : RepositoryBase<Resena_BE, int>
    {
        public ResenaRepository() : base() { }

        public override void Alta(Resena_BE r)
        {
            const string sql = @"
                INSERT INTO ResenaTable (id_usuario, puntaje_resena, texto_resena, fecha_creacion_resena, fecha_modificacion_resena,
                                         mostrar_nombre_resena, mostrar_empresa_resena, mostrar_en_inicio_resena)
                VALUES (@idUsuario, @puntaje, @texto, @creacion, @modificacion, @nombre, @empresa, @inicio);
                SELECT CAST(SCOPE_IDENTITY() AS int);";

            r.IdResena = Gestor.EjecutarScalar<int>(sql, Parametros(r));
        }

        public override void Modificar(Resena_BE r)
        {
            const string sql = @"
                UPDATE ResenaTable SET
                    puntaje_resena = @puntaje,
                    texto_resena = @texto,
                    fecha_modificacion_resena = @modificacion,
                    mostrar_nombre_resena = @nombre,
                    mostrar_empresa_resena = @empresa,
                    mostrar_en_inicio_resena = @inicio
                WHERE id_resena = @id";

            var parametros = new List<SqlParameter>(Parametros(r)) { new SqlParameter("@id", r.IdResena) };

            Gestor.EjecutarNonQuery(sql, parametros.ToArray());
        }

        public void Eliminar(int idResena)
        {
            Gestor.EjecutarNonQuery("DELETE FROM ResenaTable WHERE id_resena = @id", new SqlParameter("@id", idResena));
        }

        public override Resena_BE ObtenerPorPK(int pk)
        {
            var dt = Gestor.EjecutarQuery("SELECT * FROM ResenaTable WHERE id_resena = @id", new SqlParameter("@id", pk));
            return dt.Rows.Count == 0 ? null : Map(dt.Rows[0]);
        }

        public Resena_BE ObtenerPorUsuario(int idUsuario)
        {
            var dt = Gestor.EjecutarQuery("SELECT * FROM ResenaTable WHERE id_usuario = @idUsuario", new SqlParameter("@idUsuario", idUsuario));
            return dt.Rows.Count == 0 ? null : Map(dt.Rows[0]);
        }

        public override List<Resena_BE> ObtenerTodos()
        {
            var lista = new List<Resena_BE>();
            foreach (DataRow row in Gestor.EjecutarQuery("SELECT * FROM ResenaTable ORDER BY fecha_modificacion_resena DESC").Rows) lista.Add(Map(row));
            return lista;
        }

        public void ObtenerPromedio(out decimal promedio, out int cantidad)
        {
            var dt = Gestor.EjecutarQuery("SELECT COUNT(1) AS cantidad, AVG(CAST(puntaje_resena AS decimal(9, 4))) AS promedio FROM ResenaTable");

            cantidad = Convert.ToInt32(dt.Rows[0]["cantidad"]);
            promedio = dt.Rows[0]["promedio"] == DBNull.Value ? 0m : Convert.ToDecimal(dt.Rows[0]["promedio"]);
        }

        // Reseñas marcadas para la página de inicio. Los datos personales se devuelven solo si el usuario los habilitó.
        public List<ResenaPublica_BE> ObtenerVisiblesEnInicio(int maximo)
        {
            // Nombre, apellido y empresa estan cifrados: se descifran aca y se muestran solo si el usuario lo habilito.
            const string sql = @"
                SELECT TOP (@maximo)
                       r.puntaje_resena, r.texto_resena, r.fecha_modificacion_resena,
                       r.mostrar_nombre_resena, r.mostrar_empresa_resena,
                       u.nombre_usuario, u.apellido_usuario, e.nombre_empresa
                FROM ResenaTable r
                JOIN UsuarioTable u ON u.id_usuario = r.id_usuario
                LEFT JOIN EmpresaClienteTable e ON e.id_empresa = u.id_empresa
                WHERE r.mostrar_en_inicio_resena = 1
                ORDER BY r.fecha_modificacion_resena DESC";

            var lista = new List<ResenaPublica_BE>();

            foreach (DataRow dr in Gestor.EjecutarQuery(sql, new SqlParameter("@maximo", maximo)).Rows)
            {
                lista.Add(new ResenaPublica_BE
                {
                    Puntaje = Valor<decimal>(dr, "puntaje_resena"),
                    Texto = Valor<string>(dr, "texto_resena"),
                    Fecha = Valor<DateTime>(dr, "fecha_modificacion_resena"),
                    Nombre = Valor<bool>(dr, "mostrar_nombre_resena")
                        ? NombreCompleto(Valor<string>(dr, "nombre_usuario"), Valor<string>(dr, "apellido_usuario"))
                        : null,
                    Empresa = Valor<bool>(dr, "mostrar_empresa_resena") ? Valor<string>(dr, "nombre_empresa") : null
                });
            }

            return lista;
        }

        private static SqlParameter[] Parametros(Resena_BE r)
        {
            return new[]
            {
                new SqlParameter("@idUsuario", r.IdUsuario),
                new SqlParameter("@puntaje", SqlDbType.Decimal) { Precision = 2, Scale = 1, Value = r.Puntaje },
                new SqlParameter("@texto", r.Texto),
                new SqlParameter("@creacion", r.FechaCreacion),
                new SqlParameter("@modificacion", r.FechaModificacion),
                new SqlParameter("@nombre", r.MostrarNombre),
                new SqlParameter("@empresa", r.MostrarEmpresa),
                new SqlParameter("@inicio", r.MostrarEnInicio)
            };
        }

        private static Resena_BE Map(DataRow dr)
        {
            return new Resena_BE
            {
                IdResena = Valor<int>(dr, "id_resena"),
                IdUsuario = Valor<int>(dr, "id_usuario"),
                Puntaje = Valor<decimal>(dr, "puntaje_resena"),
                Texto = Valor<string>(dr, "texto_resena"),
                FechaCreacion = Valor<DateTime>(dr, "fecha_creacion_resena"),
                FechaModificacion = Valor<DateTime>(dr, "fecha_modificacion_resena"),
                MostrarNombre = Valor<bool>(dr, "mostrar_nombre_resena"),
                MostrarEmpresa = Valor<bool>(dr, "mostrar_empresa_resena"),
                MostrarEnInicio = Valor<bool>(dr, "mostrar_en_inicio_resena"),
                DVH = Valor<string>(dr, "DVH")
            };
        }
    }
}
