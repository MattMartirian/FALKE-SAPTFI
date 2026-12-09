using System;

namespace BE
{
    public class Resena_BE
    {
        public int IdResena { get; set; }
        public int IdUsuario { get; set; }

        // De 0 a 5, de a 0,5.
        public decimal Puntaje { get; set; }
        public string Texto { get; set; }

        public DateTime FechaCreacion { get; set; }
        public DateTime FechaModificacion { get; set; }

        public bool MostrarNombre { get; set; }
        public bool MostrarEmpresa { get; set; }
        public bool MostrarEnInicio { get; set; }

        public string DVH { get; set; }
    }

    // Lo único de una reseña que se puede mostrar en la página pública: nombre y empresa solo si el usuario lo permitió.
    public class ResenaPublica_BE
    {
        public decimal Puntaje { get; set; }
        public string Texto { get; set; }
        public DateTime Fecha { get; set; }

        public string Nombre { get; set; }
        public string Empresa { get; set; }
    }

    public class ResumenResenas_BE
    {
        // Promedio y cantidad de TODAS las reseñas, estén o no visibles en la página de inicio.
        public decimal Promedio { get; set; }
        public int Cantidad { get; set; }

        public System.Collections.Generic.List<ResenaPublica_BE> Visibles { get; set; }
    }
}
