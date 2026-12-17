using System;
using System.Collections.Generic;
using System.Linq;
using System.Globalization;
using System.Data;
using System.Data.SqlClient;
using DAL;
using TE;

namespace ORM
{
    public class UsuarioRepository : RepositoryBase<Usuario_TE, int>
    {
        private readonly PermisoRepository permisoRepo;

        public UsuarioRepository() : base()
        {
            permisoRepo = new PermisoRepository();
        }

        public override void Alta(Usuario_TE u)
        {
            string sql = @"
                INSERT INTO UsuarioTable
                    (id_empresa, nombre_usuario, apellido_usuario, email_usuario,
                     contrasena_hash_usuario, rol_permiso, estado_usuario,
                     intentos_fallidos_usuario, id_idioma)
                VALUES
                    (@idEmpresa, @nombre, @apellido, @email,
                     @hash, @rolPermiso, @estado,
                     @intentos, @idIdioma);
                SELECT SCOPE_IDENTITY();";

            var idGenerado = Gestor.EjecutarScalar<decimal>(sql,
                new SqlParameter("@idEmpresa", u.IdEmpresa),
                new SqlParameter("@nombre", ValorONulo(CifradoBD_ORM.Cifrar(u.NombreUsuario))),
                new SqlParameter("@apellido", ValorONulo(CifradoBD_ORM.Cifrar(u.ApellidoUsuario))),
                new SqlParameter("@email", ValorONulo(CifrarEmail(u.EmailUsuario))),
                new SqlParameter("@hash", ValorONulo(u.ContrasenaHashUsuario)),
                new SqlParameter("@rolPermiso", u.Rol.Nombre),
                new SqlParameter("@estado", (int)u.Estado),
                new SqlParameter("@intentos", u.IntentosFallidosUsuario),
                new SqlParameter("@idIdioma", u.IdIdioma)
            );

            u.IdUsuario = Convert.ToInt32(idGenerado);
        }

        public override void Modificar(Usuario_TE u)
        {
            string sql = @"
                UPDATE UsuarioTable SET
                    id_empresa = @idEmpresa,
                    nombre_usuario = @nombre,
                    apellido_usuario = @apellido,
                    email_usuario = @email,
                    contrasena_hash_usuario = @hash,
                    rol_permiso = @rolPermiso,
                    estado_usuario = @estado,
                    intentos_fallidos_usuario = @intentos,
                    id_idioma = @idIdioma
                WHERE id_usuario = @id";

            Gestor.EjecutarNonQuery(sql,
                new SqlParameter("@id", u.IdUsuario),
                new SqlParameter("@idEmpresa", u.IdEmpresa),
                new SqlParameter("@nombre", ValorONulo(CifradoBD_ORM.Cifrar(u.NombreUsuario))),
                new SqlParameter("@apellido", ValorONulo(CifradoBD_ORM.Cifrar(u.ApellidoUsuario))),
                new SqlParameter("@email", ValorONulo(CifrarEmail(u.EmailUsuario))),
                new SqlParameter("@hash", ValorONulo(u.ContrasenaHashUsuario)),
                new SqlParameter("@rolPermiso", u.Rol.Nombre),
                new SqlParameter("@estado", (int)u.Estado),
                new SqlParameter("@intentos", u.IntentosFallidosUsuario),
                new SqlParameter("@idIdioma", u.IdIdioma)
            );
        }

        public override Usuario_TE ObtenerPorPK(int pk)
        {
            string sql = "SELECT * FROM UsuarioTable WHERE id_usuario = @id";
            var dt = Gestor.EjecutarQuery(sql, new SqlParameter("@id", pk));
            return dt.Rows.Count == 0 ? null : MapConRolPropio(dt.Rows[0]);
        }

        public override List<Usuario_TE> ObtenerTodos()
        {
            string sql = "SELECT * FROM UsuarioTable";
            return MapTodos(Gestor.EjecutarQuery(sql));
        }

        public Usuario_TE ObtenerPorEmail(string email)
        {
            string sql = "SELECT * FROM UsuarioTable WHERE email_usuario = @email";
            var dt = Gestor.EjecutarQuery(sql, new SqlParameter("@email", ValorONulo(CifrarEmail(email))));
            return dt.Rows.Count == 0 ? null : MapConRolPropio(dt.Rows[0]);
        }

        public List<Usuario_TE> ObtenerPorEmpresa(int idEmpresa)
        {
            string sql = @"
                SELECT * FROM UsuarioTable
                WHERE id_empresa = @idEmpresa";

            return MapTodos(Gestor.EjecutarQuery(sql, new SqlParameter("@idEmpresa", idEmpresa)));
        }

        public void ActualizarIntentosFallidos(int idUsuario, int intentos)
        {
            string sql = "UPDATE UsuarioTable SET intentos_fallidos_usuario = @intentos WHERE id_usuario = @id";
            Gestor.EjecutarNonQuery(sql, new SqlParameter("@id", idUsuario), new SqlParameter("@intentos", intentos));
        }

        public void ActualizarEstado(int idUsuario, int estado)
        {
            string sql = "UPDATE UsuarioTable SET estado_usuario = @estado WHERE id_usuario = @id";
            Gestor.EjecutarNonQuery(sql,
                new SqlParameter("@id", idUsuario),
                new SqlParameter("@estado", estado));
        }

        public void RegistrarIntentoFallido(int idUsuario, int maximoIntentos, out int intentos, out bool bloqueado)
        {
            var pIntentos = new SqlParameter("@intentos", SqlDbType.Int) { Direction = ParameterDirection.Output };
            var pBloqueado = new SqlParameter("@bloqueado", SqlDbType.Bit) { Direction = ParameterDirection.Output };

            ReglaBaseDatos_ORM.Ejecutar(() => Gestor.EjecutarProcedimiento("dbo.sp_Usuario_RegistrarIntentoFallido",
                new SqlParameter("@id_usuario", idUsuario),
                new SqlParameter("@max_intentos", maximoIntentos),
                pIntentos,
                pBloqueado));

            intentos = Convert.ToInt32(pIntentos.Value);
            bloqueado = Convert.ToBoolean(pBloqueado.Value);
        }

        public void CambiarRol(int idUsuario, string nuevoRol, string rolAdministrador)
        {
            ReglaBaseDatos_ORM.Ejecutar(() => Gestor.EjecutarProcedimiento("dbo.sp_Usuario_CambiarRol",
                new SqlParameter("@id_usuario", idUsuario),
                new SqlParameter("@nuevo_rol", nuevoRol),
                new SqlParameter("@rol_administrador", rolAdministrador)));
        }

        public void ActualizarDatos(int idUsuario, string nombre, string apellido, int idIdioma, string email, int idEmpresa)
        {
            string sql = @"
                UPDATE UsuarioTable SET
                    nombre_usuario = @nombre,
                    apellido_usuario = @apellido,
                    id_idioma = @idIdioma,
                    email_usuario = @email,
                    id_empresa = @empresa
                WHERE id_usuario = @id";

            Gestor.EjecutarNonQuery(sql,
                new SqlParameter("@id", idUsuario),
                new SqlParameter("@nombre", ValorONulo(CifradoBD_ORM.Cifrar(nombre))),
                new SqlParameter("@apellido", ValorONulo(CifradoBD_ORM.Cifrar(apellido))),
                new SqlParameter("@idIdioma", idIdioma),
                new SqlParameter("@email", ValorONulo(CifrarEmail(email))),
                new SqlParameter("@empresa", idEmpresa));
        }

        public void ActualizarPerfil(int idUsuario, string nombre, string apellido, int idIdioma)
        {
            string sql = @"
                UPDATE UsuarioTable SET
                    nombre_usuario = @nombre,
                    apellido_usuario = @apellido,
                    id_idioma = @idIdioma
                WHERE id_usuario = @id";

            Gestor.EjecutarNonQuery(sql,
                new SqlParameter("@id", idUsuario),
                new SqlParameter("@nombre", ValorONulo(CifradoBD_ORM.Cifrar(nombre))),
                new SqlParameter("@apellido", ValorONulo(CifradoBD_ORM.Cifrar(apellido))),
                new SqlParameter("@idIdioma", idIdioma));
        }

        public int ContarAdministradores(int idEmpresa, string nombreRolAdministrador, int excluirIdUsuario)
        {
            string sql = @"
                SELECT COUNT(1) FROM UsuarioTable
                WHERE id_empresa = @idEmpresa
                  AND rol_permiso = @rol
                  AND id_usuario <> @excluir";

            var dt = Gestor.EjecutarQuery(sql,
                new SqlParameter("@idEmpresa", idEmpresa),
                new SqlParameter("@rol", nombreRolAdministrador),
                new SqlParameter("@excluir", excluirIdUsuario));

            return Convert.ToInt32(dt.Rows[0][0]);
        }

        public string ObtenerNombreEmpresa(int idEmpresa)
        {
            var dt = Gestor.EjecutarQuery(
                "SELECT nombre_empresa FROM EmpresaClienteTable WHERE id_empresa = @id",
                new SqlParameter("@id", idEmpresa));

            return dt.Rows.Count == 0 ? null : CifradoBD_ORM.Descifrar(Convert.ToString(dt.Rows[0][0]));
        }

        public string ObtenerEstadoEmpresa(int idEmpresa)
        {
            var dt = Gestor.EjecutarQuery(
                "SELECT estado_empresa FROM EmpresaClienteTable WHERE id_empresa = @id",
                new SqlParameter("@id", idEmpresa));

            return dt.Rows.Count == 0 ? null : Convert.ToString(dt.Rows[0][0]);
        }

        public bool ExisteEmpresa(int idEmpresa)
        {
            return ObtenerNombreEmpresa(idEmpresa) != null;
        }

        // El filtro por empresa lo fuerza la capa de negocio segun el permiso de la sesion: aca se aplica tal cual.
        // Nombre, apellido y email estan cifrados en la base: la busqueda por texto y el orden se resuelven aca, ya descifrados.
        public PaginaUsuarios_TE Listar(FiltroUsuarios_TE filtro)
        {
            int tamano = Math.Max(1, Math.Min(filtro.Tamano, FiltroUsuarios_TE.TAMANO_MAXIMO));
            int pagina = Math.Max(1, filtro.Pagina);

            var dt = Gestor.EjecutarQuery(@"
                SELECT u.id_usuario, u.id_empresa, e.nombre_empresa, u.nombre_usuario, u.apellido_usuario,
                       u.email_usuario, u.id_idioma, u.rol_permiso, u.estado_usuario
                FROM UsuarioTable u
                LEFT JOIN EmpresaClienteTable e ON e.id_empresa = u.id_empresa
                WHERE (@idEmpresa IS NULL OR u.id_empresa = @idEmpresa)
                  AND (@rol IS NULL OR u.rol_permiso = @rol)
                  AND (@estado IS NULL OR u.estado_usuario = @estado)",
                new SqlParameter("@idEmpresa", filtro.IdEmpresa.HasValue ? (object)filtro.IdEmpresa.Value : DBNull.Value),
                new SqlParameter("@rol", string.IsNullOrWhiteSpace(filtro.Rol) ? DBNull.Value : (object)filtro.Rol.Trim()),
                new SqlParameter("@estado", filtro.Estado.HasValue ? (object)((int)filtro.Estado.Value).ToString() : DBNull.Value));

            string texto = string.IsNullOrWhiteSpace(filtro.Texto) ? null : filtro.Texto.Trim();
            var items = new List<UsuarioListado_TE>();

            foreach (DataRow dr in dt.Rows)
            {
                var item = new UsuarioListado_TE
                {
                    IdUsuario = Valor<int>(dr, "id_usuario"),
                    IdEmpresa = Valor<int>(dr, "id_empresa"),
                    NombreEmpresa = Valor<string>(dr, "nombre_empresa"),
                    NombreUsuario = Valor<string>(dr, "nombre_usuario"),
                    ApellidoUsuario = Valor<string>(dr, "apellido_usuario"),
                    EmailUsuario = NormalizarEmail(Valor<string>(dr, "email_usuario")),
                    IdIdioma = Valor<int>(dr, "id_idioma"),
                    Rol = Valor<string>(dr, "rol_permiso"),
                    Estado = Valor<EstadoUsuario>(dr, "estado_usuario")
                };

                if (texto != null
                    && !Contiene(item.NombreUsuario, texto)
                    && !Contiene(item.ApellidoUsuario, texto)
                    && !Contiene(item.EmailUsuario, texto))
                    continue;

                items.Add(item);
            }

            var ordenados = items
                .OrderBy(i => i.NombreEmpresa ?? string.Empty, CifradoBD_ORM.Orden)
                .ThenBy(i => i.ApellidoUsuario ?? string.Empty, CifradoBD_ORM.Orden)
                .ThenBy(i => i.NombreUsuario ?? string.Empty, CifradoBD_ORM.Orden)
                .ThenBy(i => i.IdUsuario)
                .ToList();

            var resultado = new PaginaUsuarios_TE
            {
                Total = ordenados.Count,
                Pagina = pagina,
                Tamano = tamano
            };

            foreach (var item in ordenados.Skip((pagina - 1) * tamano).Take(tamano))
                resultado.Items.Add(item);

            return resultado;
        }

        private static bool Contiene(string texto, string buscado)
        {
            return texto != null && CultureInfo.InvariantCulture.CompareInfo.IndexOf(texto, buscado, CompareOptions.IgnoreCase) >= 0;
        }

        // El email se guarda en minusculas y con el cifrado determinista, para poder buscar por igualdad.
        private static string CifrarEmail(string email)
        {
            return email == null ? null : CifradoBD_ORM.CifrarFijo(email.Trim().ToLowerInvariant());
        }

        public Dictionary<string, int> ContarUsuariosPorRol()
        {
            var cuentas = new Dictionary<string, int>();

            foreach (DataRow row in Gestor.EjecutarQuery("SELECT rol_permiso, COUNT(1) AS n FROM UsuarioTable GROUP BY rol_permiso").Rows)
                cuentas[Convert.ToString(row["rol_permiso"])] = Convert.ToInt32(row["n"]);

            return cuentas;
        }

        public bool ExisteUsuarioConRol(string nombrePermiso)
        {
            string sql = "SELECT COUNT(1) FROM UsuarioTable WHERE rol_permiso = @nombre";
            var dt = Gestor.EjecutarQuery(sql, new SqlParameter("@nombre", nombrePermiso));
            return Convert.ToInt32(dt.Rows[0][0]) > 0;
        }

        #region Mapping

        private static Usuario_TE Map(DataRow dr, PermisoCompuesto_TE rol)
        {
            return new Usuario_TE
            {
                IdUsuario = Valor<int>(dr, "id_usuario"),
                IdEmpresa = Valor<int>(dr, "id_empresa"),
                NombreUsuario = Valor<string>(dr, "nombre_usuario"),
                ApellidoUsuario = Valor<string>(dr, "apellido_usuario"),
                EmailUsuario = NormalizarEmail(Valor<string>(dr, "email_usuario")),
                ContrasenaHashUsuario = Valor<string>(dr, "contrasena_hash_usuario"),
                Rol = rol,
                Estado = Valor<EstadoUsuario>(dr, "estado_usuario"),
                IntentosFallidosUsuario = Valor<int>(dr, "intentos_fallidos_usuario"),
                IdIdioma = Valor<int>(dr, "id_idioma"),
                DVH = Valor<string>(dr, "DVH")
            };
        }

        private Usuario_TE MapConRolPropio(DataRow dr)
        {
            string nombreRol = Valor<string>(dr, "rol_permiso");
            return Map(dr, ResolverRol(nombreRol, permisoRepo.ConstruirArbolRol(nombreRol)));
        }

        private static string NormalizarEmail(string email)
        {
            return email == null ? null : email.Trim().ToLowerInvariant();
        }

        private static PermisoCompuesto_TE ResolverRol(string nombreRol, PermisoCompuesto_TE nodoResuelto)
        {
            if (string.IsNullOrEmpty(nombreRol)) return null;

            return nodoResuelto ?? new PermisoCompuesto_TE(nombreRol, true);
        }

        private static PermisoCompuesto_TE ResolverRol(string nombreRol, Dictionary<string, PermisoAbstracto_TE> arbolPermisos)
        {
            if (string.IsNullOrEmpty(nombreRol)) return null;

            PermisoAbstracto_TE nodo = null;
            if (arbolPermisos != null) arbolPermisos.TryGetValue(nombreRol, out nodo);

            return ResolverRol(nombreRol, nodo as PermisoCompuesto_TE);
        }

        private List<Usuario_TE> MapTodos(DataTable dt)
        {
            var arbolPermisos = permisoRepo.ConstruirArbol();
            var lista = new List<Usuario_TE>();

            foreach (DataRow row in dt.Rows)
            {
                lista.Add(Map(row, ResolverRol(Valor<string>(row, "rol_permiso"), arbolPermisos)));
            }

            return lista
                .OrderBy(u => u.ApellidoUsuario ?? string.Empty, CifradoBD_ORM.Orden)
                .ThenBy(u => u.NombreUsuario ?? string.Empty, CifradoBD_ORM.Orden)
                .ToList();
        }

        #endregion
    }
}