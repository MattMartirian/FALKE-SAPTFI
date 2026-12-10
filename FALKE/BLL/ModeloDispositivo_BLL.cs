using System;
using System.Collections.Generic;
using System.IO;
using System.Text;
using System.Xml;
using System.Xml.Linq;
using System.Xml.Schema;
using BE;
using ORM;
using SERVICES;
using TE;
using TLL;

namespace BLL
{
    public class ModeloDispositivo_BLL
    {
        private const int LARGO_NOMBRE = 50;

        private readonly ModeloDispositivoRepository modeloRepo;
        private readonly GestorIntegridad_SERVICE gestorIntegridad;
        private readonly BitacoraGestor_TLL bitacora;

        public ModeloDispositivo_BLL()
        {
            modeloRepo = new ModeloDispositivoRepository();
            gestorIntegridad = new GestorIntegridad_SERVICE();
            bitacora = new BitacoraGestor_TLL();
        }

        public List<ModeloDispositivo_BE> Listar(ActorUsuario_TE actor)
        {
            actor.Exigir(Patentes_TLL.VER_DISPOSITIVOS);

            return modeloRepo.ObtenerTodos();
        }

        public void Crear(ActorUsuario_TE actor, string nombre)
        {
            actor.Exigir(Patentes_TLL.GESTIONAR_MODELOS_DISPOSITIVO);

            nombre = Normalizar(nombre);
            ValidarNombre(nombre);

            if (modeloRepo.ExisteNombre(nombre, 0)) throw new ExcepcionTraducible_TLL("modelo_duplicado");

            var modelo = new ModeloDispositivo_BE { Nombre = nombre, Activo = true };

            Transaccion_ORM.Ejecutar(() =>
            {
                modeloRepo.Alta(modelo);
                gestorIntegridad.ActualizarDVHRegistro(TablasBD.ModeloDispositivo, new[] { modelo.IdModelo.ToString() });

                bitacora.Auditar(actor, "Dispositivos", null, EventosBitacora_TLL.MODELO_ALTA, CriticidadBitacora.Media, DetalleBitacora_TLL.Armar(nombre));
            });
        }

        public void Renombrar(ActorUsuario_TE actor, int idModelo, string nombre)
        {
            actor.Exigir(Patentes_TLL.GESTIONAR_MODELOS_DISPOSITIVO);

            ModeloDispositivo_BE modelo = ObtenerExistente(idModelo);

            nombre = Normalizar(nombre);
            ValidarNombre(nombre);

            if (string.Equals(modelo.Nombre, nombre, StringComparison.Ordinal)) throw new ExcepcionTraducible_TLL("comun_sin_cambios");
            if (modeloRepo.ExisteNombre(nombre, idModelo)) throw new ExcepcionTraducible_TLL("modelo_duplicado");

            string anterior = modelo.Nombre;
            modelo.Nombre = nombre;

            Transaccion_ORM.Ejecutar(() =>
            {
                modeloRepo.Modificar(modelo);
                gestorIntegridad.ActualizarDVHRegistro(TablasBD.ModeloDispositivo, new[] { idModelo.ToString() });

                bitacora.Auditar(actor, "Dispositivos", null, EventosBitacora_TLL.MODELO_MODIFICACION, CriticidadBitacora.Media, DetalleBitacora_TLL.Armar(anterior, " → ", nombre));
            });
        }

        public void DarDeBaja(ActorUsuario_TE actor, int idModelo)
        {
            CambiarActivo(actor, idModelo, false, EventosBitacora_TLL.MODELO_BAJA);
        }

        public void Reactivar(ActorUsuario_TE actor, int idModelo)
        {
            CambiarActivo(actor, idModelo, true, EventosBitacora_TLL.MODELO_REACTIVADO);
        }

        private void CambiarActivo(ActorUsuario_TE actor, int idModelo, bool activo, string evento)
        {
            actor.Exigir(Patentes_TLL.GESTIONAR_MODELOS_DISPOSITIVO);

            ModeloDispositivo_BE modelo = ObtenerExistente(idModelo);

            if (modelo.Activo == activo) throw new ExcepcionTraducible_TLL(activo ? "modelo_ya_activo" : "modelo_ya_de_baja");

            modelo.Activo = activo;

            Transaccion_ORM.Ejecutar(() =>
            {
                modeloRepo.Modificar(modelo);
                gestorIntegridad.ActualizarDVHRegistro(TablasBD.ModeloDispositivo, new[] { idModelo.ToString() });

                bitacora.Auditar(actor, "Dispositivos", null, evento, CriticidadBitacora.Media, DetalleBitacora_TLL.Armar(modelo.Nombre));
            });
        }

        // ---------- Catálogo en XML ----------

        private const int MAX_BYTES_XML = 256 * 1024;
        private const string RAIZ_XML = "modelosDispositivo";

        private const string XSD_MODELOS = @"<xs:schema xmlns:xs='http://www.w3.org/2001/XMLSchema' elementFormDefault='unqualified'>
  <xs:element name='modelosDispositivo'>
    <xs:complexType>
      <xs:sequence>
        <xs:element name='modelo' minOccurs='0' maxOccurs='500'>
          <xs:complexType>
            <xs:sequence>
              <xs:element name='nombre' type='xs:string'/>
              <xs:element name='activo' type='xs:boolean'/>
              <xs:element name='dispositivos' type='xs:nonNegativeInteger' minOccurs='0'/>
            </xs:sequence>
          </xs:complexType>
        </xs:element>
      </xs:sequence>
      <xs:attribute name='version' type='xs:string' use='required'/>
      <xs:attribute name='exportado' type='xs:string' use='optional'/>
    </xs:complexType>
  </xs:element>
</xs:schema>";

        // Exporta solo los modelos elegidos.
        public byte[] ExportarXml(ActorUsuario_TE actor, ICollection<int> idsElegidos)
        {
            actor.Exigir(Patentes_TLL.GESTIONAR_MODELOS_DISPOSITIVO);

            List<ModeloDispositivo_BE> todos = modeloRepo.ObtenerTodos();
            List<ModeloDispositivo_BE> modelos = new List<ModeloDispositivo_BE>();

            foreach (ModeloDispositivo_BE m in todos)
                if (idsElegidos != null && idsElegidos.Contains(m.IdModelo)) modelos.Add(m);

            if (modelos.Count == 0) throw new ExcepcionTraducible_TLL("modelo_export_ninguno");

            var raiz = new XElement(RAIZ_XML,
                new XAttribute("version", "1"),
                new XAttribute("exportado", XmlConvert.ToString(DateTime.Now, XmlDateTimeSerializationMode.Local)));

            foreach (ModeloDispositivo_BE m in modelos)
            {
                raiz.Add(new XElement("modelo",
                    new XElement("nombre", m.Nombre),
                    new XElement("activo", XmlConvert.ToString(m.Activo)),
                    new XElement("dispositivos", m.CantidadDispositivos)));
            }

            var documento = new XDocument(new XDeclaration("1.0", "utf-8", null), raiz);
            byte[] datos;

            using (var memoria = new MemoryStream())
            {
                using (XmlWriter escritor = XmlWriter.Create(memoria, new XmlWriterSettings { Encoding = new UTF8Encoding(false), Indent = true }))
                    documento.Save(escritor);

                datos = memoria.ToArray();
            }

            bitacora.Auditar(actor, "Dispositivos", null, EventosBitacora_TLL.MODELO_EXPORTACION, CriticidadBitacora.Baja, DetalleBitacora_TLL.Armar(modelos.Count.ToString(), "/", todos.Count.ToString()));

            return datos;
        }

        // Lee el XML (sin DTD, sin resolución externa, validado contra el XSD y con tope de tamaño) y lo compara con lo que hay. No guarda nada.
        public ImportacionModelos_BE AnalizarXml(ActorUsuario_TE actor, byte[] datos)
        {
            actor.Exigir(Patentes_TLL.GESTIONAR_MODELOS_DISPOSITIVO);

            if (datos == null || datos.Length == 0) throw new ExcepcionTraducible_TLL("modelo_import_archivo_vacio");
            if (datos.Length > MAX_BYTES_XML) throw new ExcepcionTraducible_TLL("modelo_xml_grande", MAX_BYTES_XML / 1024);

            var esquemas = new XmlSchemaSet();
            using (var lectorXsd = XmlReader.Create(new StringReader(XSD_MODELOS))) esquemas.Add(null, lectorXsd);

            var ajustes = new XmlReaderSettings
            {
                DtdProcessing = DtdProcessing.Prohibit,
                XmlResolver = null,
                ValidationType = ValidationType.Schema,
                Schemas = esquemas
            };

            ajustes.ValidationEventHandler += (origen, e) =>
            {
                throw new ExcepcionTraducible_TLL("modelo_xml_invalido", e.Exception != null ? e.Exception.LineNumber : 0);
            };

            XDocument documento;

            try
            {
                using (XmlReader lector = XmlReader.Create(new MemoryStream(datos), ajustes))
                    documento = XDocument.Load(lector);
            }
            catch (XmlException ex)
            {
                throw new ExcepcionTraducible_TLL("modelo_xml_invalido", ex.LineNumber);
            }

            var crudas = new List<LineaImportacionModelo_BE>();

            foreach (XElement m in documento.Root.Elements("modelo"))
            {
                crudas.Add(new LineaImportacionModelo_BE
                {
                    Nombre = Normalizar((string)m.Element("nombre")),
                    Activo = XmlConvert.ToBoolean(((string)m.Element("activo")).Trim())
                });
            }

            return Analizar(crudas);
        }

        // Solo crea los que faltan, con el estado que trae el archivo. Lo que ya existe no se toca: si el estado difiere, queda el de la plataforma.
        public int AplicarImportacion(ActorUsuario_TE actor, ImportacionModelos_BE pendiente, ICollection<string> nombresElegidos)
        {
            actor.Exigir(Patentes_TLL.GESTIONAR_MODELOS_DISPOSITIVO);

            if (pendiente == null || pendiente.Lineas.Count == 0) throw new ExcepcionTraducible_TLL("modelo_import_sin_pendiente");

            // Se vuelve a comparar: pudo cambiar la base desde que se subió el archivo.
            ImportacionModelos_BE actual = Analizar(pendiente.Lineas);

            if (actual.Errores > 0) throw new ExcepcionTraducible_TLL("modelo_import_con_errores");

            var elegidos = new HashSet<string>(nombresElegidos ?? new List<string>(), StringComparer.OrdinalIgnoreCase);
            var nuevos = new List<LineaImportacionModelo_BE>();
            int totalNuevos = 0;

            foreach (LineaImportacionModelo_BE l in actual.Lineas)
            {
                if (l.Resultado != ResultadoImportacionModelo.Nuevo) continue;

                totalNuevos++;
                if (elegidos.Contains(l.Nombre)) nuevos.Add(l);
            }

            if (totalNuevos == 0) throw new ExcepcionTraducible_TLL("modelo_import_nada");
            if (nuevos.Count == 0) throw new ExcepcionTraducible_TLL("modelo_import_ninguno");

            Transaccion_ORM.Ejecutar(() =>
            {
                foreach (LineaImportacionModelo_BE l in nuevos)
                {
                    var modelo = new ModeloDispositivo_BE { Nombre = l.Nombre, Activo = l.Activo };

                    modeloRepo.Alta(modelo);
                    gestorIntegridad.ActualizarDVHRegistro(TablasBD.ModeloDispositivo, new[] { modelo.IdModelo.ToString() });

                    bitacora.Auditar(actor, "Dispositivos", null, EventosBitacora_TLL.MODELO_ALTA, CriticidadBitacora.Media, DetalleBitacora_TLL.Armar(l.Nombre));
                }

                bitacora.Auditar(actor, "Dispositivos", null, EventosBitacora_TLL.MODELO_IMPORTACION, CriticidadBitacora.Media,
                    DetalleBitacora_TLL.Armar(nuevos.Count.ToString(), "/", totalNuevos.ToString()));
            });

            return nuevos.Count;
        }

        private ImportacionModelos_BE Analizar(List<LineaImportacionModelo_BE> crudas)
        {
            var existentes = new Dictionary<string, ModeloDispositivo_BE>(StringComparer.OrdinalIgnoreCase);
            foreach (ModeloDispositivo_BE m in modeloRepo.ObtenerTodos()) existentes[m.Nombre] = m;

            var vistos = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
            var resultado = new ImportacionModelos_BE();

            foreach (LineaImportacionModelo_BE cruda in crudas)
            {
                var linea = new LineaImportacionModelo_BE { Nombre = cruda.Nombre ?? string.Empty, Activo = cruda.Activo };
                ModeloDispositivo_BE existente;

                if (existentes.TryGetValue(linea.Nombre, out existente)) linea.ActivoPlataforma = existente.Activo;

                if (linea.Nombre.Length == 0) Marcar(linea, ResultadoImportacionModelo.Error, "modelo_nombre_obligatorio", null);
                else if (linea.Nombre.Length > LARGO_NOMBRE) Marcar(linea, ResultadoImportacionModelo.Error, "modelo_nombre_largo", LARGO_NOMBRE);
                else if (!vistos.Add(linea.Nombre)) Marcar(linea, ResultadoImportacionModelo.Error, "modelo_import_repetido", null);
                else if (existentes.TryGetValue(linea.Nombre, out existente))
                {
                    if (existente.Activo == linea.Activo)
                    {
                        if (string.Equals(existente.Nombre, linea.Nombre, StringComparison.Ordinal)) Marcar(linea, ResultadoImportacionModelo.SinCambios, "modelo_import_ya_existe", null);
                        else Marcar(linea, ResultadoImportacionModelo.SinCambios, "modelo_import_ya_existe_como", existente.Nombre);
                    }
                    else Marcar(linea, ResultadoImportacionModelo.Advertencia, existente.Activo ? "modelo_import_base_activo" : "modelo_import_base_de_baja", null);
                }
                else Marcar(linea, ResultadoImportacionModelo.Nuevo, null, null);

                resultado.Lineas.Add(linea);
            }

            return resultado;
        }

        private static void Marcar(LineaImportacionModelo_BE linea, ResultadoImportacionModelo resultado, string clave, object parametro)
        {
            linea.Resultado = resultado;
            linea.ClaveMensaje = clave;
            linea.ParametroMensaje = parametro;
        }

        private ModeloDispositivo_BE ObtenerExistente(int idModelo)
        {
            ModeloDispositivo_BE modelo = modeloRepo.ObtenerPorPK(idModelo);

            if (modelo == null) throw new ExcepcionTraducible_TLL("modelo_no_existe");

            return modelo;
        }

        private static string Normalizar(string nombre)
        {
            return string.Join(" ", (nombre ?? string.Empty).Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries));
        }

        private static void ValidarNombre(string nombre)
        {
            if (nombre.Length == 0) throw new ExcepcionTraducible_TLL("modelo_nombre_obligatorio");
            if (nombre.Length > LARGO_NOMBRE) throw new ExcepcionTraducible_TLL("modelo_nombre_largo", LARGO_NOMBRE);
        }
    }
}
