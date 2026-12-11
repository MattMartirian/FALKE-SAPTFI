using System;
using System.Globalization;
using System.IO;
using System.Text;
using System.Web;
using SERVICES;
using TE;
using TLL;

namespace GUI
{
    public partial class Descargas : PaginaConAviso_GUI
    {
        private static readonly bool MODO_PRUEBA = false;

        private bool permitido;
        private bool servido;

        // Quien puede publicar versiones nuevas del instalador.
        private static bool PuedePublicar
        {
            get { return SesionActual_GUI.Puede(Patentes_TLL.GESTIONAR_MODELOS_DISPOSITIVO); }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            permitido = SesionActual_GUI.ExigirPermiso(Patentes_TLL.OPERAR_ANALISIS);

            if (!permitido) return;

            string recurso = Request.QueryString["recurso"];

            if (string.Equals(recurso, "firma", StringComparison.Ordinal)) ServirFirma();
            else if (string.Equals(recurso, "zip", StringComparison.Ordinal)) ServirZip();
        }

        protected void Page_PreRender(object sender, EventArgs e)
        {
            if (!permitido || servido) return;

            InstaladorInfo_GUI info = InstaladorFirmado_GUI.Leer();
            string huella = InstaladorFirmado_GUI.HuellaClave();

            bool disponible = info != null;
            bool firmado = disponible && info.Firmado && huella != null;
            bool publica = PuedePublicar;

            phVerificado.Visible = firmado;
            btnTodo.Visible = !firmado;
            btnTodo.Enabled = disponible || MODO_PRUEBA;
            litIncluye.Text = disponible ? Server.HtmlEncode(Traducir("descargas_tobii_titulo") + " · " + Traducir("descargas_agente_titulo")) : "";

            if (firmado)
            {
                litFirma.Text = Server.HtmlEncode(Traducir("descargas_firmado_por", info.Version, FormatoFecha(info.FechaUtc)));
                litHuella.Text = Server.HtmlEncode(Traducir("descargas_huella", huella));
            }

            if (!disponible) Avisar("aviso-alerta", Traducir("descargas_sin_instaladores"));
            else if (!firmado && publica && !IsPostBack) Avisar("aviso-alerta", Traducir("descargas_sin_firma"));

            pnlPublicar.Visible = publica;

            if (publica) litActual.Text = ArmarDatos(info, huella);
        }

        protected void btnTodo_Click(object sender, EventArgs e)
        {
            string ruta = InstaladorFirmado_GUI.RutaZip();

            if (ruta == null)
            {
                if (MODO_PRUEBA) descargaPasos.Attributes.Remove("hidden");

                return;
            }

            Intentar(() => EnviarArchivo(ruta), "Descargas.Zip", mensaje => Avisar("aviso-peligro", mensaje));
        }

        protected void btnPublicar_Click(object sender, EventArgs e)
        {
            if (!permitido) return;

            ActorUsuario_TE actor = SesionActual_GUI.ObtenerActor();
            InstaladorInfo_GUI info = null;

            bool exito = Intentar(() =>
            {
                if (actor == null || !PuedePublicar) throw new UnauthorizedAccessException();

                info = InstaladorFirmado_GUI.Publicar(fuInstalador.HasFile ? fuInstalador.PostedFile : null, txtVersion.Text);
            }, "Descargas.Publicar", mensaje => Avisar("aviso-peligro", mensaje));

            if (!exito) return;

            new BitacoraGestor_TLL().Registrar(actor.IdUsuario, "Descargas", EventosBitacora_TLL.INSTALADOR_PUBLICADO, CriticidadBitacora.Media, actor.IdEmpresa,
                DetalleBitacora_TLL.Armar(info.Version, " (SHA-256 ", info.Sha256.Substring(0, 16), ")"));

            txtVersion.Text = string.Empty;

            Avisar("aviso-exito", Traducir("descargas_publicado", info.Version));
        }

        // Datos de la version publicada, para quien administra.
        private string ArmarDatos(InstaladorInfo_GUI info, string huella)
        {
            string guion = "-";
            bool hay = info != null;

            StringBuilder html = new StringBuilder();

            html.Append("<h3 class=\"descarga-subtitulo\">").Append(Server.HtmlEncode(Traducir("descargas_actual_titulo"))).Append("</h3>");
            html.Append("<dl class=\"descarga-datos\">");
            Fila(html, "descargas_etiqueta_version", hay && info.Version.Length > 0 ? info.Version : guion);
            Fila(html, "descargas_dato_fecha", hay ? FormatoFecha(info.FechaUtc) : guion);
            Fila(html, "descargas_dato_tamano", hay ? (info.Tamano / 1048576.0).ToString("0.0", CultureInfo.InvariantCulture) + " MB" : guion);
            Fila(html, "descargas_dato_sha", hay && info.Firmado ? info.Sha256 : guion);
            Fila(html, "descargas_dato_huella", huella ?? guion);
            html.Append("</dl>");

            return html.ToString();
        }

        private void Fila(StringBuilder html, string claveEtiqueta, string valor)
        {
            html.Append("<dt>").Append(Server.HtmlEncode(Traducir(claveEtiqueta))).Append("</dt><dd>").Append(Server.HtmlEncode(valor)).Append("</dd>");
        }

        private static string FormatoFecha(DateTime fechaUtc)
        {
            return fechaUtc.ToLocalTime().ToString("dd/MM/yyyy HH:mm", CultureInfo.InvariantCulture);
        }

        // Hash, firma y clave publica en JSON. El navegador los usa para verificar el zip antes de guardarlo.
        private void ServirFirma()
        {
            string json;

            try
            {
                json = InstaladorFirmado_GUI.JsonFirma();
            }
            catch (Exception ex)
            {
                LogErrores_SERVICE.Registrar("Descargas.Firma", ex);
                json = "{\"firmado\":false}";
            }

            Response.Clear();
            Response.ContentType = "application/json";
            Response.Cache.SetCacheability(HttpCacheability.NoCache);
            Response.Cache.SetNoStore();
            Response.BinaryWrite(new UTF8Encoding(false).GetBytes(json));

            Terminar();
        }

        private void ServirZip()
        {
            string ruta = InstaladorFirmado_GUI.RutaZip();

            Response.Clear();

            if (ruta == null)
            {
                Response.StatusCode = 404;
                Terminar();
                return;
            }

            Response.ContentType = "application/zip";
            Response.Cache.SetCacheability(HttpCacheability.NoCache);
            Response.Cache.SetNoStore();
            Response.AddHeader("Content-Disposition", "attachment; filename=\"" + InstaladorFirmado_GUI.ARCHIVO + "\"");
            Response.TransmitFile(ruta);

            Terminar();
        }

        private void Terminar()
        {
            Response.Flush();
            Response.SuppressContent = true;
            Context.ApplicationInstance.CompleteRequest();
            servido = true;
        }

        // manda el zip tal cual esta en el servidor (instalador viejo, sin firma)
        private void EnviarArchivo(string ruta)
        {
            Response.Clear();
            Response.ContentType = "application/zip";
            Response.AddHeader("Content-Disposition", "attachment; filename=\"" + InstaladorFirmado_GUI.ARCHIVO + "\"");
            Response.TransmitFile(ruta);
            Response.Flush();
            Context.ApplicationInstance.CompleteRequest();
        }
    }
}
