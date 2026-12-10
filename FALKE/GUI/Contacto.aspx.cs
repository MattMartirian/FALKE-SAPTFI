using System;
using System.Configuration;
using System.Net.Mail;
using System.Text;
using SERVICES;

namespace GUI
{
    public partial class Contacto : PaginaBase_GUI
    {
        private const string K_ULTIMO = "ContactoUltimoEnvio";
        private const int ESPERA_SEGUNDOS = 30;
        private const string DESTINO_POR_DEFECTO = "contacto@patternblue.com.ar";

        protected void Page_Load(object sender, EventArgs e)
        {
        }

        protected string Seleccionado(string valor)
        {
            return string.Equals(Request.Form["ctcMotivo"], valor, StringComparison.Ordinal) ? "selected=\"selected\"" : string.Empty;
        }

        protected void btnEnviar_Click(object sender, EventArgs e)
        {
            if (!string.IsNullOrEmpty(Request.Form["sitio_web"]))
            {
                MostrarExito();
                return;
            }

            string nombre = txtNombre.Text.Trim();
            string apellido = txtApellido.Text.Trim();
            string empresa = txtEmpresa.Text.Trim();
            string email = txtEmail.Text.Trim();
            string telefono = txtTelefono.Text.Trim();
            string mensaje = txtMensaje.Text.Trim();

            if (nombre.Length == 0 || apellido.Length == 0 || email.Length == 0 || mensaje.Length == 0)
            {
                MostrarError("contacto_error_campos");
                return;
            }

            if (!EmailValido(email))
            {
                MostrarError("contacto_error_email");
                return;
            }

            if (!chkConsentimiento.Checked)
            {
                MostrarError("contacto_error_consentimiento");
                return;
            }

            object ultimo = Session[K_ULTIMO];

            if (ultimo is DateTime && (DateTime.Now - (DateTime)ultimo).TotalSeconds < ESPERA_SEGUNDOS)
            {
                MostrarError("contacto_error_espera");
                return;
            }

            try
            {
                string motivo = NombreMotivo(Request.Form["ctcMotivo"]);
                string destino = (ConfigurationManager.AppSettings["FALKE_SMTP_FROM"] ?? string.Empty).Trim();

                if (destino.Length == 0) destino = (ConfigurationManager.AppSettings["FALKE_SMTP_USER"] ?? string.Empty).Trim();

                if (destino.Length == 0) destino = DESTINO_POR_DEFECTO;

                StringBuilder cuerpo = new StringBuilder();
                cuerpo.AppendLine("Nueva consulta desde el sitio de Falke");
                cuerpo.AppendLine();
                cuerpo.AppendLine("Motivo: " + motivo);
                cuerpo.AppendLine("Nombre: " + nombre + " " + apellido);
                cuerpo.AppendLine("Empresa: " + (empresa.Length == 0 ? "-" : empresa));
                cuerpo.AppendLine("Correo: " + email);
                cuerpo.AppendLine("Teléfono: " + (telefono.Length == 0 ? "-" : telefono));
                cuerpo.AppendLine();
                cuerpo.AppendLine("Mensaje:");
                cuerpo.AppendLine(mensaje);

                Email_SERVICE.Enviar(destino, "Consulta desde el sitio: " + motivo, cuerpo.ToString());

                Session[K_ULTIMO] = DateTime.Now;
                MostrarExito();
            }
            catch (Exception ex)
            {
                LogErrores_SERVICE.Registrar("Contacto", ex);
                MostrarError("contacto_error_envio");
            }
        }

        private static string NombreMotivo(string valor)
        {
            switch (valor)
            {
                case "contratar": return "Quiero contratar Falke";
                case "plan": return "Consulta sobre un plan";
                case "soporte": return "Soporte técnico";
                default: return "Otro tema";
            }
        }

        private static bool EmailValido(string email)
        {
            try
            {
                MailAddress direccion = new MailAddress(email);
                return string.Equals(direccion.Address, email, StringComparison.OrdinalIgnoreCase) && email.IndexOf('.', email.IndexOf('@')) > 0;
            }
            catch (FormatException)
            {
                return false;
            }
        }

        private void MostrarExito()
        {
            pnlFormulario.Visible = false;
            avisoError.Visible = false;
            avisoExito.Visible = true;
        }

        private void MostrarError(string clave)
        {
            litError.Text = IdiomaActual_GUI.Texto(clave);
            avisoError.Visible = true;
        }
    }
}
