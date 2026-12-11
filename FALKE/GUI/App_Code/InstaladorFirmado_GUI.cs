using System;
using System.Globalization;
using System.IO;
using System.Text;
using System.Text.RegularExpressions;
using System.Web;
using SECURITY;
using TLL;

namespace GUI
{
    public sealed class InstaladorInfo_GUI
    {
        public string Version { get; set; }
        public DateTime FechaUtc { get; set; }
        public long Tamano { get; set; }
        public string Sha256 { get; set; }
        public string Firma { get; set; }

        public bool Firmado
        {
            get { return !string.IsNullOrEmpty(Firma) && !string.IsNullOrEmpty(Sha256); }
        }
    }

    // Guarda el zip del instalador, calcula su SHA-256 y lo firma con RSA. El navegador del cliente verifica la firma antes de guardar el archivo.
    public static class InstaladorFirmado_GUI
    {
        public const string ARCHIVO = "FALKE_SW.zip";
        public const long MAX_BYTES = 1024L * 1024L * 1024L;

        private const string CARPETA = "~/App_Data/Instaladores";
        private const string CARPETA_ANTERIOR = "~/Instaladores";
        private const string ARCHIVO_DATOS = "FALKE_SW.firma";
        private const string RUTA_CLAVE = "~/App_Data/claves/falke_firma.xml";

        private static readonly Regex VersionValida = new Regex(@"^[A-Za-z0-9][A-Za-z0-9 ._-]{0,29}$", RegexOptions.Compiled);
        private static readonly object candado = new object();

        // La copia firmada (App_Data) tiene prioridad. Si no hay, se usa la carpeta de antes, sin firma.
        public static string RutaZip()
        {
            string firmado = Path.Combine(Mapear(CARPETA), ARCHIVO);

            if (File.Exists(firmado)) return firmado;

            string anterior = Path.Combine(Mapear(CARPETA_ANTERIOR), ARCHIVO);

            return File.Exists(anterior) ? anterior : null;
        }

        public static InstaladorInfo_GUI Leer()
        {
            string zip = RutaZip();

            if (zip == null) return null;

            FileInfo archivo = new FileInfo(zip);

            InstaladorInfo_GUI info = new InstaladorInfo_GUI
            {
                Version = string.Empty,
                FechaUtc = archivo.LastWriteTimeUtc,
                Tamano = archivo.Length
            };

            string datos = Path.Combine(Path.GetDirectoryName(zip), ARCHIVO_DATOS);

            if (!File.Exists(datos)) return info;

            foreach (string linea in File.ReadAllLines(datos, Encoding.UTF8))
            {
                int separador = linea.IndexOf('=');

                if (separador <= 0) continue;

                string clave = linea.Substring(0, separador).Trim();
                string valor = linea.Substring(separador + 1).Trim();

                switch (clave)
                {
                    case "version":
                        info.Version = valor;
                        break;
                    case "fecha_utc":
                        DateTime fecha;
                        if (DateTime.TryParse(valor, CultureInfo.InvariantCulture, DateTimeStyles.RoundtripKind, out fecha)) info.FechaUtc = fecha.ToUniversalTime();
                        break;
                    case "tamano":
                        long tamano;
                        if (long.TryParse(valor, NumberStyles.None, CultureInfo.InvariantCulture, out tamano)) info.Tamano = tamano;
                        break;
                    case "sha256":
                        info.Sha256 = valor;
                        break;
                    case "firma":
                        info.Firma = valor;
                        break;
                }
            }

            return info;
        }

        public static string HuellaClave()
        {
            try
            {
                Firmador_SECURITY firmador = new Firmador_SECURITY(Mapear(RUTA_CLAVE));

                return firmador.ExisteClave() ? firmador.Huella() : null;
            }
            catch (Exception)
            {
                return null;
            }
        }

        // JSON que baja el navegador antes del zip: hash, firma y clave publica para verificar.
        public static string JsonFirma()
        {
            InstaladorInfo_GUI info = Leer();
            Firmador_SECURITY firmador = new Firmador_SECURITY(Mapear(RUTA_CLAVE));

            if (info == null || !info.Firmado || !firmador.ExisteClave()) return "{\"firmado\":false}";

            return "{\"firmado\":true"
                + ",\"version\":" + Texto(info.Version)
                + ",\"fecha\":" + Texto(info.FechaUtc.ToString("o", CultureInfo.InvariantCulture))
                + ",\"tamano\":" + info.Tamano.ToString(CultureInfo.InvariantCulture)
                + ",\"sha256\":" + Texto(info.Sha256)
                + ",\"firma\":" + Texto(info.Firma)
                + ",\"huella\":" + Texto(firmador.Huella())
                + ",\"clave\":" + firmador.ClavePublicaJwk()
                + "}";
        }

        // Guarda el zip, calcula el hash, lo firma y lo deja listo para descargar. Reemplaza la version anterior.
        public static InstaladorInfo_GUI Publicar(HttpPostedFile archivo, string version)
        {
            if (archivo == null || archivo.ContentLength <= 0) throw new ExcepcionTraducible_TLL("descargas_error_sin_archivo");

            if (!string.Equals(Path.GetExtension(archivo.FileName), ".zip", StringComparison.OrdinalIgnoreCase)) throw new ExcepcionTraducible_TLL("descargas_error_no_zip");

            if (archivo.ContentLength > MAX_BYTES) throw new ExcepcionTraducible_TLL("descargas_error_muy_grande", MAX_BYTES / (1024 * 1024));

            version = (version ?? string.Empty).Trim();

            if (version.Length == 0) version = DateTime.Now.ToString("yyyyMMdd-HHmm", CultureInfo.InvariantCulture);

            if (!VersionValida.IsMatch(version)) throw new ExcepcionTraducible_TLL("descargas_error_version");

            string carpeta = Mapear(CARPETA);
            string destino = Path.Combine(carpeta, ARCHIVO);
            string destinoDatos = Path.Combine(carpeta, ARCHIVO_DATOS);
            string sufijo = "." + Guid.NewGuid().ToString("N") + ".tmp";
            string temporal = destino + sufijo;
            string temporalDatos = destinoDatos + sufijo;

            Directory.CreateDirectory(carpeta);

            lock (candado)
            {
                try
                {
                    archivo.SaveAs(temporal);

                    byte[] hash;

                    using (FileStream flujo = new FileStream(temporal, FileMode.Open, FileAccess.Read, FileShare.Read))
                    {
                        if (!EsZip(flujo)) throw new ExcepcionTraducible_TLL("descargas_error_no_zip");

                        flujo.Position = 0;
                        hash = Firmador_SECURITY.CalcularHash(flujo);
                    }

                    byte[] firma;

                    try
                    {
                        Firmador_SECURITY firmador = new Firmador_SECURITY(Mapear(RUTA_CLAVE));

                        firma = firmador.Firmar(hash);

                        if (!firmador.Verificar(hash, firma)) throw new ExcepcionTraducible_TLL("descargas_error_firma");
                    }
                    catch (ExcepcionTraducible_TLL)
                    {
                        throw;
                    }
                    catch (InvalidOperationException ex)
                    {
                        throw new ExcepcionTraducible_TLL(ex.Message);
                    }

                    InstaladorInfo_GUI info = new InstaladorInfo_GUI
                    {
                        Version = version,
                        FechaUtc = DateTime.UtcNow,
                        Tamano = new FileInfo(temporal).Length,
                        Sha256 = Firmador_SECURITY.AHex(hash),
                        Firma = Convert.ToBase64String(firma)
                    };

                    File.WriteAllLines(temporalDatos, new[]
                    {
                        "version=" + info.Version,
                        "fecha_utc=" + info.FechaUtc.ToString("o", CultureInfo.InvariantCulture),
                        "tamano=" + info.Tamano.ToString(CultureInfo.InvariantCulture),
                        "sha256=" + info.Sha256,
                        "firma=" + info.Firma
                    }, new UTF8Encoding(false));

                    Reemplazar(temporal, destino);
                    Reemplazar(temporalDatos, destinoDatos);

                    return info;
                }
                finally
                {
                    Borrar(temporal);
                    Borrar(temporalDatos);
                }
            }
        }

        // Un zip empieza con la firma de archivo local PK 03 04.
        private static bool EsZip(Stream flujo)
        {
            byte[] cabecera = new byte[4];

            if (flujo.Read(cabecera, 0, 4) != 4) return false;

            return cabecera[0] == 0x50 && cabecera[1] == 0x4B && cabecera[2] == 0x03 && cabecera[3] == 0x04;
        }

        private static void Reemplazar(string origen, string destino)
        {
            if (File.Exists(destino)) File.Replace(origen, destino, null);
            else File.Move(origen, destino);
        }

        private static void Borrar(string ruta)
        {
            try
            {
                if (File.Exists(ruta)) File.Delete(ruta);
            }
            catch (Exception)
            {
            }
        }

        private static string Mapear(string ruta)
        {
            return HttpContext.Current.Server.MapPath(ruta);
        }

        private static string Texto(string valor)
        {
            return "\"" + HttpUtility.JavaScriptStringEncode(valor ?? string.Empty) + "\"";
        }
    }
}
