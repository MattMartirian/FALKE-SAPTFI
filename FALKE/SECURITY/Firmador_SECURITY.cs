using System;
using System.IO;
using System.Security.Cryptography;
using System.Text;
using System.Xml;

namespace SECURITY
{
    // Firma digital con RSA 2048 y SHA-256 (PKCS#1 v1.5).
    // La clave privada vive en un archivo del servidor y nunca se entrega. A los navegadores solo llega la clave publica,
    // que sirve para verificar pero no para firmar.
    public sealed class Firmador_SECURITY
    {
        private const int TamanoClaveBits = 2048;
        private const int LargoHash = 32;

        private static readonly object candado = new object();

        private readonly string rutaClave;

        public Firmador_SECURITY(string rutaClave)
        {
            if (string.IsNullOrWhiteSpace(rutaClave)) throw new ArgumentException("firma_clave_ausente", nameof(rutaClave));

            this.rutaClave = rutaClave;
        }

        public bool ExisteClave()
        {
            return File.Exists(rutaClave);
        }

        public static byte[] CalcularHash(Stream datos)
        {
            if (datos == null) throw new ArgumentNullException(nameof(datos));

            using (SHA256 sha256 = SHA256.Create())
            {
                return sha256.ComputeHash(datos);
            }
        }

        public static string AHex(byte[] bytes)
        {
            if (bytes == null) throw new ArgumentNullException(nameof(bytes));

            StringBuilder texto = new StringBuilder(bytes.Length * 2);

            foreach (byte b in bytes) texto.Append(b.ToString("x2"));

            return texto.ToString();
        }

        // Firma el hash SHA-256 de un archivo. Si todavia no hay clave, la crea (solo pasa al publicar la primera version).
        public byte[] Firmar(byte[] hash)
        {
            if (hash == null || hash.Length != LargoHash) throw new ArgumentException("firma_hash_invalido", nameof(hash));

            RSAParameters parametros = Cargar(true);

            using (RSACng rsa = new RSACng())
            {
                rsa.ImportParameters(parametros);

                return rsa.SignHash(hash, HashAlgorithmName.SHA256, RSASignaturePadding.Pkcs1);
            }
        }

        // Verifica con la parte publica de la clave. Es la misma comprobacion que hace el navegador del cliente.
        public bool Verificar(byte[] hash, byte[] firma)
        {
            if (hash == null || hash.Length != LargoHash || firma == null || firma.Length == 0) return false;

            RSAParameters completos = Cargar(false);
            RSAParameters publicos = new RSAParameters { Modulus = completos.Modulus, Exponent = completos.Exponent };

            using (RSACng rsa = new RSACng())
            {
                rsa.ImportParameters(publicos);

                return rsa.VerifyHash(hash, firma, HashAlgorithmName.SHA256, RSASignaturePadding.Pkcs1);
            }
        }

        // Clave publica en formato JWK, que es lo que entiende crypto.subtle.importKey del navegador.
        public string ClavePublicaJwk()
        {
            RSAParameters parametros = Cargar(false);

            return "{\"kty\":\"RSA\",\"alg\":\"RS256\",\"ext\":true,\"n\":\"" + ABase64Url(SinCerosIniciales(parametros.Modulus)) + "\",\"e\":\"" + ABase64Url(SinCerosIniciales(parametros.Exponent)) + "\"}";
        }

        // Huella corta para comparar a ojo: primeros 16 bytes del SHA-256 del modulo, en grupos de 4 caracteres.
        public string Huella()
        {
            RSAParameters parametros = Cargar(false);

            using (SHA256 sha256 = SHA256.Create())
            {
                string hex = AHex(sha256.ComputeHash(SinCerosIniciales(parametros.Modulus))).ToUpperInvariant().Substring(0, 32);
                StringBuilder grupos = new StringBuilder();

                for (int i = 0; i < hex.Length; i += 4)
                {
                    if (i > 0) grupos.Append(' ');

                    grupos.Append(hex, i, 4);
                }

                return grupos.ToString();
            }
        }

        private RSAParameters Cargar(bool crearSiFalta)
        {
            lock (candado)
            {
                if (!File.Exists(rutaClave))
                {
                    if (!crearSiFalta) throw new InvalidOperationException("firma_clave_ausente");

                    Crear();
                }

                return Leer();
            }
        }

        private void Crear()
        {
            string carpeta = Path.GetDirectoryName(rutaClave);

            if (!string.IsNullOrEmpty(carpeta)) Directory.CreateDirectory(carpeta);

            RSAParameters parametros;

            using (RSACng rsa = new RSACng(TamanoClaveBits))
            {
                parametros = rsa.ExportParameters(true);
            }

            string temporal = rutaClave + ".tmp";

            File.WriteAllText(temporal, Serializar(parametros), new UTF8Encoding(false));
            File.Move(temporal, rutaClave);
        }

        private static string Serializar(RSAParameters p)
        {
            StringBuilder xml = new StringBuilder();

            xml.Append("<RSAKeyValue>");
            Agregar(xml, "Modulus", p.Modulus);
            Agregar(xml, "Exponent", p.Exponent);
            Agregar(xml, "P", p.P);
            Agregar(xml, "Q", p.Q);
            Agregar(xml, "DP", p.DP);
            Agregar(xml, "DQ", p.DQ);
            Agregar(xml, "InverseQ", p.InverseQ);
            Agregar(xml, "D", p.D);
            xml.Append("</RSAKeyValue>");

            return xml.ToString();
        }

        private static void Agregar(StringBuilder xml, string nombre, byte[] valor)
        {
            xml.Append('<').Append(nombre).Append('>').Append(Convert.ToBase64String(valor)).Append("</").Append(nombre).Append('>');
        }

        private RSAParameters Leer()
        {
            try
            {
                XmlDocument documento = new XmlDocument { XmlResolver = null };

                documento.LoadXml(File.ReadAllText(rutaClave, Encoding.UTF8));

                XmlElement raiz = documento.DocumentElement;

                return new RSAParameters
                {
                    Modulus = Campo(raiz, "Modulus"),
                    Exponent = Campo(raiz, "Exponent"),
                    P = Campo(raiz, "P"),
                    Q = Campo(raiz, "Q"),
                    DP = Campo(raiz, "DP"),
                    DQ = Campo(raiz, "DQ"),
                    InverseQ = Campo(raiz, "InverseQ"),
                    D = Campo(raiz, "D")
                };
            }
            catch (InvalidOperationException)
            {
                throw;
            }
            catch (Exception ex)
            {
                throw new InvalidOperationException("firma_clave_ilegible", ex);
            }
        }

        private static byte[] Campo(XmlElement raiz, string nombre)
        {
            XmlNode nodo = raiz == null ? null : raiz.SelectSingleNode(nombre);

            if (nodo == null || string.IsNullOrWhiteSpace(nodo.InnerText)) throw new InvalidOperationException("firma_clave_ilegible");

            return Convert.FromBase64String(nodo.InnerText.Trim());
        }

        private static byte[] SinCerosIniciales(byte[] valor)
        {
            int inicio = 0;

            while (inicio < valor.Length - 1 && valor[inicio] == 0) inicio++;

            if (inicio == 0) return valor;

            byte[] recortado = new byte[valor.Length - inicio];

            Buffer.BlockCopy(valor, inicio, recortado, 0, recortado.Length);

            return recortado;
        }

        private static string ABase64Url(byte[] valor)
        {
            return Convert.ToBase64String(valor).TrimEnd('=').Replace('+', '-').Replace('/', '_');
        }
    }
}
