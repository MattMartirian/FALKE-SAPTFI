using System;
using System.Collections.Generic;
using TLL;

namespace GUI
{
    public partial class ManualDeUso : PaginaBase_GUI
    {
        private const string SOLO_USUARIO_REAL = "@usuario_real";

        private static readonly Dictionary<string, string[]> PermisosPorEntrada = new Dictionary<string, string[]>
        {
            { "primerospasos", new[] { Patentes_TLL.OPERAR_ANALISIS } },
            { "instalar", new[] { Patentes_TLL.OPERAR_ANALISIS } },
            { "calibrar", new[] { Patentes_TLL.OPERAR_ANALISIS } },
            { "grabar", new[] { Patentes_TLL.OPERAR_ANALISIS } },
            { "categorias", new[] { Patentes_TLL.OPERAR_ANALISIS } },
            { "analizar", new[] { Patentes_TLL.OPERAR_ANALISIS } },
            { "multiple", new[] { Patentes_TLL.OPERAR_ANALISIS } },
            { "usuarios", new[] { Patentes_TLL.VER_USUARIOS } },
            { "empresa", new[] { Patentes_TLL.VER_DATOS_EMPRESA } },
            { "dispositivos", new[] { Patentes_TLL.VER_DISPOSITIVOS } },
            { "resena", new[] { SOLO_USUARIO_REAL } },
            { "bitacora", new[] { Patentes_TLL.VER_BITACORA } },
            { "integridad", new[] { Patentes_TLL.RECALCULAR_INTEGRIDAD } },
            { "rolesperm", new[] { Patentes_TLL.GESTIONAR_ROLES } },
            { "respaldos", new[] { Patentes_TLL.VER_RESPALDOS } },
            { "idiomas", new[] { Patentes_TLL.GESTIONAR_IDIOMAS } },
            { "empresas", new[] { Patentes_TLL.VER_USUARIOS_TODAS_EMPRESAS } },
            { "fagente", new[] { Patentes_TLL.OPERAR_ANALISIS } },
            { "fpunto", new[] { Patentes_TLL.OPERAR_ANALISIS } },
            { "fcategoria", new[] { Patentes_TLL.OPERAR_ANALISIS } },
            { "fintegridad", new[] { Patentes_TLL.RECALCULAR_INTEGRIDAD } }
        };

        private static readonly Dictionary<string, string[]> EntradasPorSeccion = new Dictionary<string, string[]>
        {
            { "inicio", new[] { "queesfalke", "primerospasos", "menu", "roles" } },
            { "grabar", new[] { "instalar", "calibrar", "grabar", "categorias", "analizar", "multiple" } },
            { "equipo", new[] { "usuarios", "empresa", "dispositivos" } },
            { "cuenta", new[] { "perfil", "clave", "resena", "acceso" } },
            { "sistema", new[] { "bitacora", "integridad", "rolesperm", "respaldos", "idiomas", "empresas" } },
            { "faq", new[] { "fmenu", "fagente", "fpunto", "fcorreo", "folvide", "fbloqueada", "fcategoria", "fintegridad" } }
        };

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!SesionActual_GUI.Exigir()) return;
        }

        protected bool Ver(string entrada)
        {
            string[] permisos;

            if (!PermisosPorEntrada.TryGetValue(entrada, out permisos)) return true;

            foreach (string permiso in permisos)
            {
                if (permiso == SOLO_USUARIO_REAL)
                {
                    if (SesionActual_GUI.HayUsuario && !SesionActual_GUI.EsEmergencia) return true;
                }
                else if (SesionActual_GUI.HayUsuario && SesionActual_GUI.Puede(permiso))
                {
                    return true;
                }
            }

            return false;
        }

        protected bool VerSeccion(string seccion)
        {
            string[] entradas;

            if (!EntradasPorSeccion.TryGetValue(seccion, out entradas)) return false;

            foreach (string entrada in entradas)
            {
                if (Ver(entrada)) return true;
            }

            return false;
        }
    }
}
