using DAL;
using System;
using System.Collections.Generic;
using System.Data;

namespace ORM
{
    public abstract class RepositoryBase<TEntity, TKey>
    {
        internal readonly GestorBaseDeDatos_DAL Gestor;

        protected RepositoryBase()
        {
            Gestor = GestorBaseDeDatos_DAL.Instancia;
        }

        public abstract void Alta(TEntity entidad);
        public abstract void Modificar(TEntity entidad);
        public abstract TEntity ObtenerPorPK(TKey pk);
        public abstract List<TEntity> ObtenerTodos();

        #region Helpers

        /// <summary>
        /// Devuelve el valor de una columna del DataRow y lo convierte al tipo especificado.
        /// </summary>
        protected static T Valor<T>(DataRow dr, string columna)
        {
            var val = dr[columna];

            if (val == DBNull.Value) return default;

            // Las columnas sensibles estan cifradas en la base: se descifran al leerlas.
            if (typeof(T) == typeof(string) && CifradoBD_ORM.EsColumnaCifrada(columna))
            {
                var cifrado = val as string;
                if (cifrado != null) return (T)(object)CifradoBD_ORM.Descifrar(cifrado);
            }

            var tipoDestino = typeof(T);
            var tipoNullable = Nullable.GetUnderlyingType(tipoDestino);
            var tipoReal = tipoNullable ?? tipoDestino;

            if (tipoReal.IsEnum)
            {
                // La columna puede venir como numero (1) o como nombre (activo)
                var texto = val as string;
                if (texto != null) return (T)Enum.Parse(tipoReal, texto, true);

                return (T)Enum.ToObject(tipoReal, val);
            }

            return (T)Convert.ChangeType(val, tipoReal);
        }

        /// <summary>
        /// Convierte un valor null de C# en DBNull.Value para su uso como parámetro SQL.
        /// </summary>
        protected static object ValorONulo(object valor)
        {
            return valor ?? DBNull.Value;
        }

        /// <summary>
        /// Une nombre y apellido ya descifrados, sin espacios sobrantes.
        /// </summary>
        protected static string NombreCompleto(string nombre, string apellido)
        {
            return ((nombre ?? string.Empty) + " " + (apellido ?? string.Empty)).Trim();
        }

        #endregion
    }
}