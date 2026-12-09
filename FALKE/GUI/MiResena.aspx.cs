using System;
using System.Globalization;
using BE;
using BLL;
using SERVICES;
using TE;
using TLL;

namespace GUI
{
    public partial class MiResena : PaginaConAviso_GUI
    {
        private const string CLAVE_AVISO = "resena.aviso";

        private ActorUsuario_TE actor;
        private Resena_BE resena;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!SesionActual_GUI.Exigir()) return;

            actor = SesionActual_GUI.ObtenerActor();

            if (actor == null) return;

            if (actor.EsEmergencia)
            {
                phFormulario.Visible = false;
                Avisar("aviso-info", IdiomaActual_GUI.Texto("resena_emergencia"));
                return;
            }

            try
            {
                resena = new Resena_BLL().ObtenerPropia(actor);
            }
            catch (Exception ex)
            {
                LogErrores_SERVICE.Registrar("MiResena.Cargar", ex);
                phFormulario.Visible = false;
                Avisar("aviso-peligro", IdiomaActual_GUI.Texto("resena_error_cargar"));
                return;
            }

            if (IsPostBack) return;

            string aviso = Session[CLAVE_AVISO] as string;
            Session.Remove(CLAVE_AVISO);

            if (!string.IsNullOrEmpty(aviso)) Avisar("aviso-exito", aviso);

            CargarFormulario();
        }

        protected void Page_PreRender(object sender, EventArgs e)
        {
            if (actor == null || actor.EsEmergencia || !phFormulario.Visible) return;

            // Todo lo que se arma desde el código se rehace en cada vuelta, así acompaña al idioma elegido.
            bool publicada = resena != null;

            phPublicada.Visible = publicada;
            phSinPublicar.Visible = !publicada;
            phBorrar.Visible = publicada;
            btnGuardar.Text = publicada ? "[[resena_actualizar]]" : "[[resena_publicar]]";
            litAyudaTexto.Text = Server.HtmlEncode(IdiomaActual_GUI.Texto("resena_texto_ayuda", Resena_BLL.LARGO_TEXTO));

            try
            {
                Usuario_TE yo = new Usuario_TLL().ObtenerPorId(actor.IdUsuario);
                Empresa_BE empresa = new Empresa_BLL().ObtenerPorId(actor.IdEmpresa);

                vistaPrevia.Attributes["data-nombre"] = yo == null ? string.Empty : (yo.NombreUsuario + " " + yo.ApellidoUsuario).Trim();
                vistaPrevia.Attributes["data-empresa"] = empresa == null ? string.Empty : empresa.NombreEmpresa;
            }
            catch (Exception ex)
            {
                LogErrores_SERVICE.Registrar("MiResena.VistaPrevia", ex);
            }

            if (publicada)
            {
                string fecha = resena.FechaModificacion.ToString("g", IdiomaActual_GUI.Cultura);
                litUltimaActualizacion.Text = Server.HtmlEncode(IdiomaActual_GUI.Texto("resena_ultima_actualizacion", fecha));
            }
        }

        protected void btnBorrar_Click(object sender, EventArgs e)
        {
            if (actor == null || actor.EsEmergencia) return;

            try
            {
                new Resena_BLL().Eliminar(actor);

                Session[CLAVE_AVISO] = IdiomaActual_GUI.Texto("resena_borrada");
                Response.Redirect("MiResena.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
            }
            catch (InvalidOperationException ex)
            {
                Avisar("aviso-peligro", MensajeDe(ex));
            }
            catch (Exception ex)
            {
                LogErrores_SERVICE.Registrar("MiResena.Borrar", ex);
                Avisar("aviso-peligro", IdiomaActual_GUI.Texto("resena_error_borrar"));
            }
        }

        private void CargarFormulario()
        {
            if (resena == null)
            {
                rngPuntaje.Value = "0";
                txtResena.Text = string.Empty;
                chkNombre.Checked = true;
                chkEmpresa.Checked = true;
                chkInicio.Checked = true;
                return;
            }

            rngPuntaje.Value = resena.Puntaje.ToString("0.0", CultureInfo.InvariantCulture);
            txtResena.Text = resena.Texto;
            chkNombre.Checked = resena.MostrarNombre;
            chkEmpresa.Checked = resena.MostrarEmpresa;
            chkInicio.Checked = resena.MostrarEnInicio;
        }

        protected void btnGuardar_Click(object sender, EventArgs e)
        {
            if (actor == null || actor.EsEmergencia) return;

            decimal puntaje;
            if (!decimal.TryParse(rngPuntaje.Value, NumberStyles.Number, CultureInfo.InvariantCulture, out puntaje))
            {
                Avisar("aviso-peligro", IdiomaActual_GUI.Texto("resena_error_puntaje"));
                return;
            }

            var datos = new Resena_BE
            {
                Puntaje = puntaje,
                Texto = txtResena.Text,
                MostrarNombre = chkNombre.Checked,
                MostrarEmpresa = chkEmpresa.Checked,
                MostrarEnInicio = chkInicio.Checked
            };

            try
            {
                bool esNueva = new Resena_BLL().Guardar(actor, datos);

                Session[CLAVE_AVISO] = IdiomaActual_GUI.Texto(esNueva ? "resena_publicada" : "resena_actualizada");
                Response.Redirect("MiResena.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
            }
            catch (InvalidOperationException ex)
            {
                Avisar("aviso-peligro", MensajeDe(ex));
            }
            catch (Exception ex)
            {
                LogErrores_SERVICE.Registrar("MiResena.Guardar", ex);
                Avisar("aviso-peligro", IdiomaActual_GUI.Texto("resena_error_guardar"));
            }
        }
    }
}
