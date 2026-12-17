using System;
using System.Collections.Generic;
using System.Globalization;
using System.Security.Cryptography;
using SECURITY;

namespace ORM
{
    // Cifrado AES de los datos sensibles de la base: los repositorios cifran al guardar y descifran al leer.
    // Cifrar usa IV aleatorio. CifrarFijo usa IV derivado del texto: se usa solo en las columnas por las que se busca
    // por igualdad o que tienen indice unico (email, token, CUIT, nombre de empresa, nombre de categoria, serie, ruta de backup).
    public static class CifradoBD_ORM
    {
        public static readonly StringComparer Orden = StringComparer.Create(new CultureInfo("es-AR"), true);

        private static readonly HashSet<string> ColumnasCifradas = new HashSet<string>(StringComparer.OrdinalIgnoreCase)
        {
            "nombre_usuario", "apellido_usuario", "email_usuario", "email_actor", "nombre_u", "apellido_u", "analista_nombre", "analista_apellido",
            "nombre_empresa", "empresa_actual", "num_contacto_empresa", "cuit_empresa", "rubro_empresa", "domicilio_empresa", "contacto_comercial_empresa",
            "nombre_sesion", "objetivo_sesion", "ruta_video_sesion", "ruta_datos_sesion", "rango_edad_tester", "genero_tester", "familiaridad_tester",
            "ruta_backup", "detalle_bitacora",
            "nombre_categoria", "nombre_activo_categoria", "flujo_analizado_categoria", "flujo_categoria", "url_appweb",
            "numero_serie_dispositivo"
        };

        public static bool EsColumnaCifrada(string columna)
        {
            return columna != null && ColumnasCifradas.Contains(columna);
        }

        public static string Cifrar(string texto)
        {
            if (string.IsNullOrEmpty(texto)) return texto;

            return Cifrador_SECURITY.CifradorSingleton.EncriptadoReversible(texto);
        }

        public static string CifrarFijo(string texto)
        {
            if (string.IsNullOrEmpty(texto)) return texto;

            return Cifrador_SECURITY.CifradorSingleton.EncriptadoDeterministico(texto);
        }

        // Si el valor no esta cifrado (por ejemplo, una copia de respaldo vieja) se devuelve tal cual.
        public static string Descifrar(string valor)
        {
            if (string.IsNullOrEmpty(valor)) return valor;

            try
            {
                return Cifrador_SECURITY.CifradorSingleton.DesencriptadoReversible(valor);
            }
            catch (CryptographicException)
            {
                return valor;
            }
            catch (FormatException)
            {
                return valor;
            }
            catch (ArgumentException)
            {
                return valor;
            }
        }
    }
}
