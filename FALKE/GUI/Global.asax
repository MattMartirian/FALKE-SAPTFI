<%@ Application Language="C#" %>
<%@ Import Namespace="System.Configuration" %>
<%@ Import Namespace="DAL" %>
<%@ Import Namespace="SERVICES" %>
<%@ Import Namespace="TLL" %>
<script runat="server">

    void Application_BeginRequest(object sender, EventArgs e)
    {
        if (!Request.IsSecureConnection)
        {
            string puerto = ConfigurationManager.AppSettings["PuertoHttps"];
            string sufijo = (!string.IsNullOrEmpty(puerto) && puerto != "443") ? ":" + puerto : string.Empty;

            Response.StatusCode = 301;
            Response.StatusDescription = "Moved Permanently";
            Response.RedirectLocation = "https://" + Request.Url.Host + sufijo + Request.RawUrl;
            CompleteRequest();
            return;
        }

        int segundos;

        if (int.TryParse(ConfigurationManager.AppSettings["FALKE_HSTS_SEGUNDOS"], out segundos) && segundos > 0)
        {
            Response.AppendHeader("Strict-Transport-Security", "max-age=" + segundos);
        }
    }

    void Application_EndRequest(object sender, EventArgs e)
    {
        GestorBaseDeDatos_DAL.Instancia.AbortarTransaccion();
    }

</script>
