using System;
using BE;
using ORM;
using SERVICES;
using TE;
using TLL;

namespace BLL
{
    public class Resena_BLL
    {
        public const int LARGO_TEXTO = 500;

        private const string MODULO = "Reseñas";

        private readonly ResenaRepository resenaRepo;
        private readonly GestorIntegridad_SERVICE gestorIntegridad;
        private readonly BitacoraGestor_TLL bitacora;

        public Resena_BLL()
        {
            resenaRepo = new ResenaRepository();
            gestorIntegridad = new GestorIntegridad_SERVICE();
            bitacora = new BitacoraGestor_TLL();
        }

        // Cada usuario tiene como máximo una reseña. Devuelve null si todavía no publicó.
        public Resena_BE ObtenerPropia(ActorUsuario_TE actor)
        {
            ExigirUsuario(actor);

            return resenaRepo.ObtenerPorUsuario(actor.IdUsuario);
        }

        // Publica la reseña si es la primera vez y la actualiza si ya existía. Devuelve true si fue una publicación nueva.
        public bool Guardar(ActorUsuario_TE actor, Resena_BE datos)
        {
            ExigirUsuario(actor);

            if (datos == null) throw new ArgumentNullException(nameof(datos));

            Validar(datos);

            Resena_BE existente = resenaRepo.ObtenerPorUsuario(actor.IdUsuario);
            bool esNueva = existente == null;
            DateTime ahora = DateTime.Now;

            Resena_BE resena = esNueva ? new Resena_BE { IdUsuario = actor.IdUsuario, FechaCreacion = ahora } : existente;

            resena.Puntaje = datos.Puntaje;
            resena.Texto = datos.Texto.Trim();
            resena.MostrarNombre = datos.MostrarNombre;
            resena.MostrarEmpresa = datos.MostrarEmpresa;
            resena.MostrarEnInicio = datos.MostrarEnInicio;
            resena.FechaModificacion = ahora;

            Transaccion_ORM.Ejecutar(() =>
            {
                if (esNueva) resenaRepo.Alta(resena);
                else resenaRepo.Modificar(resena);

                gestorIntegridad.ActualizarDVHRegistro(TablasBD.Resena, new[] { resena.IdResena.ToString() });

                bitacora.Auditar(actor, MODULO, actor.IdEmpresa, esNueva ? EventosBitacora_TLL.RESENA_ALTA : EventosBitacora_TLL.RESENA_MODIFICACION,
                    CriticidadBitacora.Baja, DetalleBitacora_TLL.Armar(resena.Puntaje.ToString("0.0", System.Globalization.CultureInfo.InvariantCulture) + "/5"));
            });

            return esNueva;
        }

        // Borra la reseña propia. Devuelve false si no había ninguna.
        public bool Eliminar(ActorUsuario_TE actor)
        {
            ExigirUsuario(actor);

            Resena_BE existente = resenaRepo.ObtenerPorUsuario(actor.IdUsuario);

            if (existente == null) return false;

            Transaccion_ORM.Ejecutar(() =>
            {
                resenaRepo.Eliminar(existente.IdResena);

                gestorIntegridad.GuardarIntegridadTabla(TablasBD.Resena);

                bitacora.Auditar(actor, MODULO, actor.IdEmpresa, EventosBitacora_TLL.RESENA_BAJA, CriticidadBitacora.Media,
                    DetalleBitacora_TLL.Armar(existente.Puntaje.ToString("0.0", System.Globalization.CultureInfo.InvariantCulture) + "/5"));
            });

            return true;
        }

        // Para la página de inicio (pública, sin sesión): promedio de todas las reseñas y las tarjetas habilitadas para mostrarse.
        public ResumenResenas_BE ObtenerResumenPublico(int maximoTarjetas = 12)
        {
            decimal promedio;
            int cantidad;

            resenaRepo.ObtenerPromedio(out promedio, out cantidad);

            return new ResumenResenas_BE
            {
                Promedio = Math.Round(promedio, 2, MidpointRounding.AwayFromZero),
                Cantidad = cantidad,
                Visibles = cantidad == 0 ? new System.Collections.Generic.List<ResenaPublica_BE>() : resenaRepo.ObtenerVisiblesEnInicio(maximoTarjetas)
            };
        }

        private static void ExigirUsuario(ActorUsuario_TE actor)
        {
            if (actor == null || actor.EsEmergencia || actor.IdUsuario <= 0) throw new ExcepcionTraducible_TLL("resena_emergencia");
        }

        private static void Validar(Resena_BE datos)
        {
            bool mediaEstrella = datos.Puntaje * 2m == decimal.Truncate(datos.Puntaje * 2m);

            if (datos.Puntaje < 0m || datos.Puntaje > 5m || !mediaEstrella) throw new ExcepcionTraducible_TLL("resena_error_puntaje");

            string texto = (datos.Texto ?? string.Empty).Trim();

            if (texto.Length == 0) throw new ExcepcionTraducible_TLL("resena_error_texto_vacio");
            if (texto.Length > LARGO_TEXTO) throw new ExcepcionTraducible_TLL("resena_error_texto_largo", LARGO_TEXTO);
        }
    }
}
