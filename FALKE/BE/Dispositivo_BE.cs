using System;
using System.Collections.Generic;

namespace BE
{
    public enum EstadoDispositivo
    {
        Disponible,
        EnUso,
        EnMantenimiento,
        DeBaja
    }

    public class ModeloDispositivo_BE
    {
        public int IdModelo { get; set; }
        public string Nombre { get; set; }
        public bool Activo { get; set; }
        public string DVH { get; set; }

        public int CantidadDispositivos { get; set; }
    }

    public class Dispositivo_BE
    {
        public int IdDispositivo { get; set; }
        public string NumeroSerie { get; set; }
        public int IdModelo { get; set; }
        public string Modelo { get; set; }
        public string Firmware { get; set; }
        public string DriverRequerido { get; set; }
        public EstadoDispositivo Estado { get; set; }
        public string DVH { get; set; }
        public int? IdEmpresaActual { get; set; }
        public string EmpresaActual { get; set; }
        public DateTime? FechaEntregaActual { get; set; }
    }

    public class Prestamo_BE
    {
        public int IdPrestamo { get; set; }
        public int IdDispositivo { get; set; }
        public int IdEmpresa { get; set; }
        public string NombreEmpresa { get; set; }
        public DateTime FechaEntrega { get; set; }
        public DateTime? FechaDevolucion { get; set; }
        public string DVH { get; set; }

        public bool Abierto
        {
            get { return !FechaDevolucion.HasValue; }
        }
    }

    public enum ResultadoImportacionModelo
    {
        Nuevo,
        SinCambios,
        Advertencia,
        Error
    }

    [Serializable]
    public class LineaImportacionModelo_BE
    {
        public string Nombre { get; set; }
        public bool Activo { get; set; }
        public ResultadoImportacionModelo Resultado { get; set; }
        public string ClaveMensaje { get; set; }
        public object ParametroMensaje { get; set; }

        // Estado que hay hoy en la plataforma (null si el modelo no existe), para mostrarlo en la vista previa.
        public bool? ActivoPlataforma { get; set; }
    }

    [Serializable]
    public class ImportacionModelos_BE
    {
        public List<LineaImportacionModelo_BE> Lineas { get; set; } = new List<LineaImportacionModelo_BE>();

        public int Nuevos { get { return Contar(ResultadoImportacionModelo.Nuevo); } }
        public int SinCambios { get { return Contar(ResultadoImportacionModelo.SinCambios); } }
        public int Advertencias { get { return Contar(ResultadoImportacionModelo.Advertencia); } }
        public int Errores { get { return Contar(ResultadoImportacionModelo.Error); } }

        private int Contar(ResultadoImportacionModelo resultado)
        {
            int n = 0;
            foreach (LineaImportacionModelo_BE l in Lineas) if (l.Resultado == resultado) n++;
            return n;
        }
    }
}
