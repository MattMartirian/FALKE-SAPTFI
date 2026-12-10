using System;
using System.Collections.Generic;
using System.Web.UI.HtmlControls;

namespace GUI
{
    public partial class PublicoMaster : System.Web.UI.MasterPage
    {
        private static readonly HashSet<string> PaginasConAyuda = new HashSet<string>(StringComparer.OrdinalIgnoreCase)
        {
            "definirclave"
        };

        private string Pagina
        {
            get { return System.IO.Path.GetFileNameWithoutExtension(Request.CurrentExecutionFilePath) ?? string.Empty; }
        }

        public bool TieneAyuda
        {
            get { return PaginasConAyuda.Contains(Pagina); }
        }

        public string HtmlAyuda
        {
            get { return AyudaRapida_GUI.Html(IdiomaActual_GUI.Texto("ayuda_" + Pagina.ToLowerInvariant())); }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            SesionActual_GUI.RestaurarDesdeCookie();

            MarcarPaginaActual();

            bool haySesion = SesionActual_GUI.HayUsuario;
            phAnonimo.Visible = !haySesion;
            phAutenticado.Visible = haySesion;
        }

        private void MarcarPaginaActual()
        {
            string archivo = System.IO.Path.GetFileName(Request.CurrentExecutionFilePath);

            Marcar(navInicio, archivo, "Default.aspx");
            Marcar(navPlanes, archivo, "Planes.aspx");
            Marcar(navFaq, archivo, "Faq.aspx");
            Marcar(navQuienes, archivo, "QuienesSomos.aspx");
            Marcar(navContacto, archivo, "Contacto.aspx");
        }

        private static void Marcar(HtmlAnchor link, string archivoActual, string archivoDelLink)
        {
            if (!string.Equals(archivoActual, archivoDelLink, StringComparison.OrdinalIgnoreCase)) return;

            link.Attributes["aria-current"] = "page";
        }
    }
}
