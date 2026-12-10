using System;
using System.Text;
using System.Web;

namespace GUI
{
    public static class AyudaRapida_GUI
    {
        public static string Html(string texto)
        {
            StringBuilder html = new StringBuilder();
            string listaAbierta = null;

            foreach (string cruda in (texto ?? string.Empty).Replace("\r", string.Empty).Split('\n'))
            {
                string linea = cruda.Trim();

                if (linea.Length == 0) continue;

                string tipo = null;
                string contenido = linea;
                int punto = linea.IndexOf(". ", StringComparison.Ordinal);

                if (linea.StartsWith("- ", StringComparison.Ordinal))
                {
                    tipo = "ul";
                    contenido = linea.Substring(2);
                }
                else if (punto > 0 && punto <= 2 && char.IsDigit(linea[0]))
                {
                    tipo = "ol";
                    contenido = linea.Substring(punto + 2);
                }

                if (tipo != listaAbierta)
                {
                    if (listaAbierta != null) html.Append("</").Append(listaAbierta).Append(">");
                    if (tipo != null) html.Append("<").Append(tipo).Append(">");

                    listaAbierta = tipo;
                }

                if (tipo != null) html.Append("<li>").Append(HttpUtility.HtmlEncode(contenido)).Append("</li>");
                else html.Append(linea.EndsWith(":", StringComparison.Ordinal) ? "<p class=\"ayuda-intro\">" : "<p>").Append(HttpUtility.HtmlEncode(linea)).Append("</p>");
            }

            if (listaAbierta != null) html.Append("</").Append(listaAbierta).Append(">");

            return html.ToString();
        }
    }
}
