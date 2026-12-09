using System;
using System.Collections.Generic;
using System.Globalization;
using System.Text;
using BE;
using BLL;
using SERVICES;

namespace GUI
{
    public partial class Inicio : PaginaBase_GUI
    {
        private const string TRAZO_ESTRELLA = "M12 3.2l2.7 5.6 6.1.8-4.5 4.2 1.1 6.1L12 17l-5.4 2.9 1.1-6.1L3.2 9.6l6.1-.8z";

        private ResumenResenas_BE resumen;

        protected string HtmlEstrellasPromedio { get; private set; }
        protected string TextoPromedio { get; private set; }
        protected string TextoPromedioAria { get; private set; }
        protected string TextoCantidad { get; private set; }

        protected void Page_Load(object sender, EventArgs e)
        {
        }

        protected void Page_PreRender(object sender, EventArgs e)
        {
            // Los textos y las fechas se arman en cada vuelta, así acompañan al idioma elegido.
            try
            {
                resumen = new Resena_BLL().ObtenerResumenPublico();
            }
            catch (Exception ex)
            {
                LogErrores_SERVICE.Registrar("Inicio.Opiniones", ex);
                phOpiniones.Visible = false;
                return;
            }

            phOpiniones.Visible = resumen.Cantidad > 0 && resumen.Visibles.Count > 0;

            if (!phOpiniones.Visible) return;

            string numero = resumen.Promedio.ToString("0.00", IdiomaActual_GUI.Cultura);

            HtmlEstrellasPromedio = HtmlEstrellas(resumen.Promedio);
            TextoPromedio = numero;
            TextoPromedioAria = IdiomaActual_GUI.Texto("default_opiniones_promedio_aria", numero);
            TextoCantidad = resumen.Cantidad == 1
                ? IdiomaActual_GUI.Texto("default_opiniones_basado_una")
                : IdiomaActual_GUI.Texto("default_opiniones_basado", resumen.Cantidad);

            // Orden aleatorio en cada carga.
            var azar = new Random(Guid.NewGuid().GetHashCode());
            var mezcladas = new List<ResenaPublica_BE>(resumen.Visibles);

            for (int i = mezcladas.Count - 1; i > 0; i--)
            {
                int j = azar.Next(i + 1);
                ResenaPublica_BE temporal = mezcladas[i];
                mezcladas[i] = mezcladas[j];
                mezcladas[j] = temporal;
            }

            rptOpiniones.DataSource = mezcladas;
            rptOpiniones.DataBind();
        }

        // Cada estrella se llena por su cuenta: con 3,68 las tres primeras van completas, la cuarta al 68 % y la quinta vacía.
        protected static string HtmlEstrellas(decimal valor)
        {
            var html = new StringBuilder();

            for (int i = 0; i < 5; i++)
            {
                decimal relleno = Math.Max(0m, Math.Min(1m, valor - i));
                int porcentaje = (int)Math.Round(relleno * 100m, MidpointRounding.AwayFromZero);

                html.Append("<span class=\"estrella\"><svg class=\"e-base\" viewBox=\"0 0 24 24\" aria-hidden=\"true\"><path d=\"").Append(TRAZO_ESTRELLA).Append("\" /></svg>");

                if (porcentaje > 0)
                {
                    html.Append("<span class=\"e-llena\" style=\"width:").Append(porcentaje.ToString(CultureInfo.InvariantCulture))
                        .Append("%\"><svg viewBox=\"0 0 24 24\" aria-hidden=\"true\"><path d=\"").Append(TRAZO_ESTRELLA).Append("\" /></svg></span>");
                }

                html.Append("</span>");
            }

            return html.ToString();
        }

        protected string TextoPuntaje(object item)
        {
            decimal puntaje = ((ResenaPublica_BE)item).Puntaje;

            return IdiomaActual_GUI.Texto("resena_puntaje_valor", puntaje.ToString("0.#", IdiomaActual_GUI.Cultura));
        }

        protected string Nombre(object item)
        {
            var resena = (ResenaPublica_BE)item;

            return string.IsNullOrWhiteSpace(resena.Nombre) ? IdiomaActual_GUI.Texto("resena_anonimo") : resena.Nombre;
        }
    }
}
