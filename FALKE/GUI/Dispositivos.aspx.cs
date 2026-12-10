using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Web;
using System.Web.UI.WebControls;
using BE;
using BLL;
using SERVICES;
using TLL;
using TE;

namespace GUI
{
    public partial class Dispositivos : PaginaConAviso_GUI
    {
        private const string CLAVE_AVISO = "dispositivos.aviso";
        private const string CLAVE_AVISO_MODELOS = "dispositivos.aviso.modelos";
        private const string CLAVE_IMPORTACION = "dispositivos.modelos.importacion";
        private const int MODELOS_POR_PAGINA = 5;

        private bool ExportandoModelos
        {
            get { object valor = ViewState["expMod"]; return valor != null && (bool)valor; }
            set { ViewState["expMod"] = value; }
        }

        private const int EXPORTAR_POR_HOJA = 9;

        // Lo elegido para exportar vale para todas las hojas, no solo para la que se ve.
        private List<int> SeleccionExportar
        {
            get { var valor = ViewState["expSel"] as int[]; return valor == null ? new List<int>() : new List<int>(valor); }
            set { ViewState["expSel"] = value.ToArray(); }
        }

        private int PaginaExportar
        {
            get { object valor = ViewState["expPag"]; return valor == null ? 1 : (int)valor; }
            set { ViewState["expPag"] = value; }
        }
        private bool rearmarImportacion;

        private int PaginaModelos
        {
            get { object valor = ViewState["pm"]; return valor == null ? 1 : (int)valor; }
            set { ViewState["pm"] = value; }
        }
        private static CultureInfo Cultura
        {
            get { return IdiomaActual_GUI.Cultura; }
        }

        private ActorUsuario_TE actor;
        private Dictionary<int, List<Prestamo_BE>> historiales = new Dictionary<int, List<Prestamo_BE>>();
        private int idAbierto;
        protected bool PuedeAlta { get; private set; }
        protected bool PuedeAsignar { get; private set; }
        protected bool PuedeModelos { get; private set; }

        private int Seleccionado
        {
            get
            {
                int id;

                string texto = IsPostBack ? hfDispositivo.Value : Request.QueryString["id"];

                return int.TryParse(texto, out id) && id > 0 ? id : 0;
            }
        }
        protected void Page_Init(object sender, EventArgs e)
        {
            actor = SesionActual_GUI.ObtenerActor();

            if (actor == null) return;

            if (!actor.Puede(Patentes_TLL.VER_DISPOSITIVOS))
            {
                Response.Redirect("SinPermiso.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
                actor = null;
                return;
            }

            PuedeAlta = actor.Puede(Patentes_TLL.ALTA_DISPOSITIVO);
            PuedeAsignar = actor.Puede(Patentes_TLL.ASIGNAR_DISPOSITIVO);
            PuedeModelos = actor.Puede(Patentes_TLL.GESTIONAR_MODELOS_DISPOSITIVO);

            phBotonModelos.Visible = PuedeModelos;
            phBotonAlta.Visible = PuedeAlta;
            phBotonAsignar.Visible = PuedeAsignar;
            phModalModelos.Visible = PuedeModelos;
            phModalAlta.Visible = PuedeAlta;
            phModalEditar.Visible = PuedeAlta;
            phModalBaja.Visible = PuedeAlta;
            phAccionesOcultas.Visible = PuedeAlta;
            phModalAsignar.Visible = PuedeAsignar;
            phModalDevolver.Visible = PuedeAsignar;

            try
            {
                CargarListas();
            }
            catch (Exception ex)
            {
                LogErrores_SERVICE.Registrar("Dispositivos.Listas", ex);
            }
        }

        protected override void AlCambiarIdioma()
        {
            if (actor == null) return;

            try
            {
                ConservandoSeleccion(CargarListas, ddlFiltroEstado, ddlFiltroModelo, ddlAltaModelo, ddlEdModelo, ddlAsigDispositivo, ddlAsigEmpresa);
            }
            catch (Exception ex)
            {
                LogErrores_SERVICE.Registrar("Dispositivos.Listas", ex);
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (actor == null)
            {
                SesionActual_GUI.Exigir();
                return;
            }

            if (IsPostBack && PuedeModelos && ExportandoModelos) CosecharSeleccionExportar();

            // El aviso del modal queda guardado en el ViewState: se limpia en cada envío para que un error viejo no reaparezca.
            if (IsPostBack && PuedeModelos) pnlAvisoModelos.Visible = false;

            if (IsPostBack) return;

            Session.Remove(CLAVE_IMPORTACION);

            int paginaPedida;
            if (int.TryParse(Request.QueryString["pm"], out paginaPedida) && paginaPedida > 0) PaginaModelos = paginaPedida;

            string aviso = Session[CLAVE_AVISO] as string;
            Session.Remove(CLAVE_AVISO);

            if (!string.IsNullOrEmpty(aviso)) Avisar("aviso-exito", aviso);

            if (PuedeModelos && Request.QueryString["modelos"] == "1")
            {
                string avisoModelos = Session[CLAVE_AVISO_MODELOS] as string;
                Session.Remove(CLAVE_AVISO_MODELOS);

                if (!string.IsNullOrEmpty(avisoModelos)) AvisarModelos("aviso-exito", avisoModelos);

                AbrirModal("modalModelos");
            }
        }

        protected void Page_PreRender(object sender, EventArgs e)
        {
            if (actor == null) return;

            try
            {
                var bll = new Dispositivo_BLL();
                List<Dispositivo_BE> todos = bll.Listar(actor);

                litTotal.Text = todos.Count(d => d.Estado != EstadoDispositivo.DeBaja).ToString(CultureInfo.InvariantCulture);
                litPrestados.Text = todos.Count(d => d.Estado == EstadoDispositivo.EnUso).ToString(CultureInfo.InvariantCulture);
                litDisponibles.Text = todos.Count(d => d.Estado == EstadoDispositivo.Disponible).ToString(CultureInfo.InvariantCulture);
                litTaller.Text = todos.Count(d => d.Estado == EstadoDispositivo.EnMantenimiento).ToString(CultureInfo.InvariantCulture);

                List<Dispositivo_BE> filtrados = bll.Listar(actor, txtBuscar.Text, EstadoFiltro(), ModeloFiltro());

                historiales = bll.ObtenerHistorialCompleto(actor).GroupBy(p => p.IdDispositivo).ToDictionary(g => g.Key, g => g.ToList());
                idAbierto = Seleccionado;

                if (idAbierto > 0 && !todos.Any(d => d.IdDispositivo == idAbierto) && !pnlAviso.Visible)
                {
                    Avisar("aviso-peligro", IdiomaActual_GUI.Texto("disp_no_existe"));
                    idAbierto = 0;
                }

                rptDispositivos.DataSource = filtrados;
                rptDispositivos.DataBind();
                phVacio.Visible = filtrados.Count == 0;

                if (PuedeModelos)
                {
                    List<ModeloDispositivo_BE> modelos = new ModeloDispositivo_BLL().Listar(actor);

                    int paginas = Math.Max(1, (modelos.Count + MODELOS_POR_PAGINA - 1) / MODELOS_POR_PAGINA);
                    int pagina = Math.Min(Math.Max(PaginaModelos, 1), paginas);
                    PaginaModelos = pagina;

                    rptModelos.DataSource = modelos.Skip((pagina - 1) * MODELOS_POR_PAGINA).Take(MODELOS_POR_PAGINA).ToList();
                    rptModelos.DataBind();
                    phSinModelos.Visible = modelos.Count == 0;

                    phPaginadoModelos.Visible = paginas > 1;
                    litPaginaModelos.Text = IdiomaActual_GUI.Texto("bitacora_pagina", pagina, paginas);
                    btnModAnterior.Enabled = pagina > 1;
                    btnModSiguiente.Enabled = pagina < paginas;

                    var importacion = Session[CLAVE_IMPORTACION] as ImportacionModelos_BE;
                    phImportarVista.Visible = importacion != null;
                    bool exportando = ExportandoModelos && importacion == null;

                    phGestionModelos.Visible = importacion == null && !exportando;
                    phExportar.Visible = exportando;
                    divModalModelos.Attributes["class"] = importacion == null ? "modal ancho" : "modal extra";

                    if (exportando)
                    {
                        int hojas = Math.Max(1, (modelos.Count + EXPORTAR_POR_HOJA - 1) / EXPORTAR_POR_HOJA);
                        int hoja = Math.Min(Math.Max(PaginaExportar, 1), hojas);
                        PaginaExportar = hoja;

                        var elegidosExportar = new HashSet<int>(SeleccionExportar);
                        List<ModeloDispositivo_BE> enHoja = modelos.Skip((hoja - 1) * EXPORTAR_POR_HOJA).Take(EXPORTAR_POR_HOJA).ToList();

                        // La grilla se completa de a filas de 3 con celdas vacías, para que parezca una tabla pareja.
                        var celdas = new List<ModeloDispositivo_BE>(enHoja);
                        while (celdas.Count % 3 != 0) celdas.Add(new ModeloDispositivo_BE { IdModelo = 0 });

                        rptExportar.DataSource = celdas;
                        rptExportar.DataBind();

                        foreach (RepeaterItem item in rptExportar.Items)
                        {
                            var casilla = item.FindControl("chkModelo") as CheckBox;
                            var oculto = item.FindControl("hfIdModelo") as HiddenField;
                            int idCelda;

                            if (casilla != null && oculto != null && int.TryParse(oculto.Value, out idCelda)) casilla.Checked = elegidosExportar.Contains(idCelda);
                        }

                        phPaginadoExportar.Visible = hojas > 1;
                        litPaginaExportar.Text = IdiomaActual_GUI.Texto("bitacora_pagina", hoja, hojas);
                        btnExpAnterior.Enabled = hoja > 1;
                        btnExpSiguiente.Enabled = hoja < hojas;

                        int fuera = elegidosExportar.Count(id => !enHoja.Any(m => m.IdModelo == id) && modelos.Any(m => m.IdModelo == id));

                        contadorExport.Attributes["data-plantilla"] = IdiomaActual_GUI.Texto("modelo_export_contador", "{0}", "{1}");
                        contadorExport.Attributes["data-fuera"] = fuera.ToString(CultureInfo.InvariantCulture);
                        contadorExport.Attributes["data-total"] = modelos.Count.ToString(CultureInfo.InvariantCulture);

                        if (string.IsNullOrWhiteSpace(txtNombreArchivo.Text))
                            txtNombreArchivo.Text = "modelos-dispositivo-" + DateTime.Now.ToString("yyyyMMdd", CultureInfo.InvariantCulture);
                    }

                    if (importacion != null)
                    {
                        // primero lo que hay que mirar: errores, advertencias, nuevos y al final lo que no cambia
                        // Se vuelve a armar en cada carga (por el idioma), conservando lo que el usuario tenía marcado.
                        HashSet<string> marcados = null;

                        if (!rearmarImportacion && rptImportacion.Items.Count > 0)
                        {
                            marcados = new HashSet<string>(StringComparer.OrdinalIgnoreCase);

                            foreach (RepeaterItem item in rptImportacion.Items)
                            {
                                var casilla = item.FindControl("chkImportar") as CheckBox;
                                var nombre = item.FindControl("hfNombreImp") as HiddenField;

                                if (casilla != null && nombre != null && casilla.Checked) marcados.Add(nombre.Value);
                            }
                        }

                        rptImportacion.DataSource = importacion.Lineas.OrderBy(l => OrdenResultado(l.Resultado)).ToList();
                        rptImportacion.DataBind();

                        if (marcados != null)
                        {
                            foreach (RepeaterItem item in rptImportacion.Items)
                            {
                                var casilla = item.FindControl("chkImportar") as CheckBox;
                                var nombre = item.FindControl("hfNombreImp") as HiddenField;

                                if (casilla != null && nombre != null && casilla.Enabled) casilla.Checked = marcados.Contains(nombre.Value);
                            }
                        }

                        phBarraImport.Visible = importacion.Nuevos > 0;
                        contadorImport.Attributes["data-plantilla"] = IdiomaActual_GUI.Texto("modelo_export_contador", "{0}", "{1}");

                        litResumenImport.Text =
                            Chip("badge-exito", "modelo_chip_nuevos", importacion.Nuevos) +
                            Chip("badge-neutro", "modelo_chip_sin_cambios", importacion.SinCambios) +
                            Chip("badge-alerta", "modelo_chip_advertencias", importacion.Advertencias) +
                            Chip("badge-peligro", "modelo_chip_errores", importacion.Errores);

                        bool hayErrores = importacion.Errores > 0;
                        bool hayNuevos = importacion.Nuevos > 0;

                        pnlPasoImport.CssClass = "aviso " + (hayErrores ? "aviso-peligro" : hayNuevos ? "aviso-info" : "aviso-alerta");
                        litPasoImport.Text = HttpUtility.HtmlEncode(hayErrores
                            ? IdiomaActual_GUI.Texto("modelo_import_paso_errores", importacion.Errores)
                            : hayNuevos
                                ? IdiomaActual_GUI.Texto("modelo_import_paso_confirmar", importacion.Nuevos)
                                : IdiomaActual_GUI.Texto("modelo_import_paso_nada"));

                        btnConfirmarImport.Visible = !hayErrores && hayNuevos;
                        btnConfirmarImport.Text = IdiomaActual_GUI.Texto("modelo_import_confirmar_sel");
                    }
                }
            }
            catch (Exception ex)
            {
                LogErrores_SERVICE.Registrar("Dispositivos.Listar", ex);
                Avisar("aviso-peligro", IdiomaActual_GUI.Texto("disp_error_cargar"));
            }
        }

        private void CargarListas()
        {
            var bllListas = new Dispositivo_BLL();
            List<Dispositivo_BE> todos = bllListas.Listar(actor);
            List<ModeloDispositivo_BE> modelos = new ModeloDispositivo_BLL().Listar(actor);

            ddlFiltroEstado.Items.Clear();
            ddlFiltroEstado.Items.Add(new ListItem(IdiomaActual_GUI.Texto("comun_todos"), string.Empty));
            foreach (EstadoDispositivo estado in Enum.GetValues(typeof(EstadoDispositivo)))
                ddlFiltroEstado.Items.Add(new ListItem(Etiqueta(estado), ((int)estado).ToString(CultureInfo.InvariantCulture)));

            ddlFiltroModelo.Items.Clear();
            ddlFiltroModelo.Items.Add(new ListItem(IdiomaActual_GUI.Texto("comun_todos"), string.Empty));
            foreach (ModeloDispositivo_BE modelo in modelos)
                ddlFiltroModelo.Items.Add(new ListItem(modelo.Nombre, modelo.IdModelo.ToString(CultureInfo.InvariantCulture)));

            if (PuedeAlta)
            {
                ddlAltaModelo.Items.Clear();
                ddlAltaModelo.Items.Add(new ListItem(modelos.Any(m => m.Activo) ? IdiomaActual_GUI.Texto("disp_elegir_modelo_opcion") : IdiomaActual_GUI.Texto("disp_sin_modelos"), "0"));
                foreach (ModeloDispositivo_BE modelo in modelos.Where(m => m.Activo))
                    ddlAltaModelo.Items.Add(new ListItem(modelo.Nombre, modelo.IdModelo.ToString(CultureInfo.InvariantCulture)));

                ddlEdModelo.Items.Clear();
                foreach (ModeloDispositivo_BE modelo in modelos)
                    ddlEdModelo.Items.Add(new ListItem(modelo.Activo ? modelo.Nombre : IdiomaActual_GUI.Texto("disp_modelo_de_baja_sufijo", modelo.Nombre), modelo.IdModelo.ToString(CultureInfo.InvariantCulture)));
            }

            if (!PuedeAsignar) return;

            ddlAsigDispositivo.Items.Clear();
            foreach (var d in todos.Where(x => x.Estado == EstadoDispositivo.Disponible))
                ddlAsigDispositivo.Items.Add(new ListItem(d.NumeroSerie + " — " + d.Modelo, d.IdDispositivo.ToString(CultureInfo.InvariantCulture)));
            if (ddlAsigDispositivo.Items.Count == 0) ddlAsigDispositivo.Items.Add(new ListItem(IdiomaActual_GUI.Texto("disp_sin_disponibles"), "0"));

            ddlAsigEmpresa.Items.Clear();
            foreach (Empresa_BE empresa in bllListas.EmpresasParaPrestar(actor))
            {
                int? limite = Dispositivo_BLL.LimiteDelPlan(empresa.PlanSuscripcion);
                string uso = limite.HasValue ? IdiomaActual_GUI.Texto("disp_empresa_uso_tope", empresa.DispositivosPrestados, limite.Value) : IdiomaActual_GUI.Texto("disp_empresa_uso_prestados", empresa.DispositivosPrestados);

                ddlAsigEmpresa.Items.Add(new ListItem(empresa.NombreEmpresa + " — plan " + empresa.PlanSuscripcion + " (" + uso + ")", empresa.IdEmpresa.ToString(CultureInfo.InvariantCulture)));
            }
            if (ddlAsigEmpresa.Items.Count == 0) ddlAsigEmpresa.Items.Add(new ListItem(IdiomaActual_GUI.Texto("disp_sin_empresas_activas"), "0"));
        }

        private EstadoDispositivo? EstadoFiltro()
        {
            int estado;

            if (int.TryParse(ddlFiltroEstado.SelectedValue, out estado) && Enum.IsDefined(typeof(EstadoDispositivo), estado))
                return (EstadoDispositivo)estado;

            return null;
        }

        private int? ModeloFiltro()
        {
            int modelo;

            return int.TryParse(ddlFiltroModelo.SelectedValue, out modelo) && modelo > 0 ? modelo : (int?)null;
        }

        protected void btnBuscar_Click(object sender, EventArgs e)
        {
            hfDispositivo.Value = string.Empty;
        }

        protected void btnCrear_Click(object sender, EventArgs e)
        {
            if (actor == null) return;

            string serie = txtAltaSerie.Text.Trim();
            int idModelo;
            int.TryParse(ddlAltaModelo.SelectedValue, out idModelo);

            var dispositivo = new Dispositivo_BE
            {
                NumeroSerie = serie,
                IdModelo = idModelo,
                Firmware = txtAltaFirmware.Text,
                DriverRequerido = txtAltaDriver.Text
            };

            if (!Ejecutar(() => new Dispositivo_BLL().Crear(actor, dispositivo), "Dispositivos.Alta", "modalAltaDispositivo")) return;

            Dispositivo_BE creado = new Dispositivo_BLL().Listar(actor, serie).FirstOrDefault(d => d.NumeroSerie == serie);
            IrAlDetalle(creado != null ? creado.IdDispositivo : 0, IdiomaActual_GUI.Texto("disp_alta_ok", serie));
        }

        protected void btnAsignar_Click(object sender, EventArgs e)
        {
            if (actor == null) return;

            int idDispositivo, idEmpresa;

            if (!int.TryParse(ddlAsigDispositivo.SelectedValue, out idDispositivo) || idDispositivo <= 0 ||
                !int.TryParse(ddlAsigEmpresa.SelectedValue, out idEmpresa) || idEmpresa <= 0)
            {
                Fallar(IdiomaActual_GUI.Texto("disp_elegir_disponible_y_empresa"), "modalAsignar");
                return;
            }

            string empresa = ddlAsigEmpresa.SelectedItem.Text.Split(new[] { " — " }, StringSplitOptions.None)[0];

            if (!Ejecutar(() => new Dispositivo_BLL().AsignarAEmpresa(actor, idDispositivo, idEmpresa), "Dispositivos.Asignar", "modalAsignar")) return;

            IrAlDetalle(idDispositivo, IdiomaActual_GUI.Texto("disp_prestado_ok", empresa));
        }

        protected void btnDevolver_Click(object sender, EventArgs e)
        {
            if (actor == null) return;

            bool mantenimiento = chkRequiereMantenimiento.Checked;

            if (Ejecutar(() => new Dispositivo_BLL().RegistrarDevolucion(actor, Seleccionado, mantenimiento), "Dispositivos.Devolver", "modalDevolver"))
                Avisar("aviso-exito", mantenimiento ? IdiomaActual_GUI.Texto("disp_devolucion_a_mantenimiento") : IdiomaActual_GUI.Texto("disp_devolucion_disponible"));
        }

        protected void btnMantenimiento_Click(object sender, EventArgs e)
        {
            if (actor == null) return;

            if (Ejecutar(() => new Dispositivo_BLL().EnviarAMantenimiento(actor, Seleccionado), "Dispositivos.Mantenimiento", null))
                Avisar("aviso-exito", IdiomaActual_GUI.Texto("disp_paso_a_mantenimiento"));
        }

        protected void btnTerminar_Click(object sender, EventArgs e)
        {
            if (actor == null) return;

            if (Ejecutar(() => new Dispositivo_BLL().TerminarMantenimiento(actor, Seleccionado), "Dispositivos.TerminarMantenimiento", null))
                Avisar("aviso-exito", IdiomaActual_GUI.Texto("disp_mantenimiento_terminado"));
        }

        protected void btnBaja_Click(object sender, EventArgs e)
        {
            if (actor == null) return;

            string motivo = txtBajaMotivo.Text;

            if (Ejecutar(() => new Dispositivo_BLL().DarDeBaja(actor, Seleccionado, motivo), "Dispositivos.Baja", "modalBaja"))
            {
                txtBajaMotivo.Text = string.Empty;
                Avisar("aviso-exito", IdiomaActual_GUI.Texto("disp_baja_ok"));
            }
        }

        protected void btnGuardarEdicion_Click(object sender, EventArgs e)
        {
            if (actor == null) return;

            int idModelo;
            int.TryParse(ddlEdModelo.SelectedValue, out idModelo);

            var nuevos = new Dispositivo_BE
            {
                IdModelo = idModelo,
                Firmware = txtEdFirmware.Text,
                DriverRequerido = txtEdDriver.Text
            };

            if (Ejecutar(() => new Dispositivo_BLL().Modificar(actor, Seleccionado, nuevos), "Dispositivos.Modificar", "modalEditar"))
                Avisar("aviso-exito", IdiomaActual_GUI.Texto("disp_actualizado"));
        }

        protected void btnAgregarModelo_Click(object sender, EventArgs e)
        {
            if (actor == null || !PuedeModelos) return;

            string nombre = txtNuevoModelo.Text;

            EjecutarModelos(() => new ModeloDispositivo_BLL().Crear(actor, nombre), "Dispositivos.ModeloAlta", IdiomaActual_GUI.Texto("disp_modelo_agregado", nombre.Trim()));
        }

        protected void rptModelos_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (actor == null || !PuedeModelos) return;

            int idModelo;
            if (!int.TryParse(Convert.ToString(e.CommandArgument, CultureInfo.InvariantCulture), out idModelo)) return;

            var bll = new ModeloDispositivo_BLL();

            switch (e.CommandName)
            {
                case "renombrar":
                    string nombre = ((TextBox)e.Item.FindControl("txtNombreModelo")).Text;
                    EjecutarModelos(() => bll.Renombrar(actor, idModelo, nombre), "Dispositivos.ModeloRenombrar", IdiomaActual_GUI.Texto("disp_modelo_nombre_guardado"));
                    break;

                case "baja":
                    EjecutarModelos(() => bll.DarDeBaja(actor, idModelo), "Dispositivos.ModeloBaja", IdiomaActual_GUI.Texto("disp_modelo_baja_ok"));
                    break;

                case "reactivar":
                    EjecutarModelos(() => bll.Reactivar(actor, idModelo), "Dispositivos.ModeloReactivar", IdiomaActual_GUI.Texto("disp_modelo_reactivado"));
                    break;
            }
        }

        protected void btnModAnterior_Click(object sender, EventArgs e)
        {
            PaginaModelos = Math.Max(1, PaginaModelos - 1);
            AbrirModal("modalModelos");
        }

        protected void btnModSiguiente_Click(object sender, EventArgs e)
        {
            PaginaModelos = PaginaModelos + 1;
            AbrirModal("modalModelos");
        }

        // "Exportar XML" abre la pantalla de selección; el archivo se genera recién al aceptar.
        protected void btnExportarModelos_Click(object sender, EventArgs e)
        {
            if (actor == null || !PuedeModelos) return;

            Session.Remove(CLAVE_IMPORTACION);

            // Arranca con todos los modelos elegidos y en la primera hoja.
            List<ModeloDispositivo_BE> modelos = null;
            if (!Intentar(() => modelos = new ModeloDispositivo_BLL().Listar(actor), "Dispositivos.ModelosExportar", FallarModelos)) return;

            SeleccionExportar = modelos.Select(m => m.IdModelo).ToList();
            PaginaExportar = 1;
            ExportandoModelos = true;
            txtNombreArchivo.Text = string.Empty;
            AbrirModal("modalModelos");
        }

        // Guarda lo marcado en la hoja que se estaba viendo, sin perder lo elegido en las otras hojas.
        private void CosecharSeleccionExportar()
        {
            var elegidos = new HashSet<int>(SeleccionExportar);

            foreach (RepeaterItem item in rptExportar.Items)
            {
                var casilla = item.FindControl("chkModelo") as CheckBox;
                var oculto = item.FindControl("hfIdModelo") as HiddenField;
                int id;

                if (casilla == null || oculto == null || !int.TryParse(oculto.Value, out id) || id <= 0) continue;

                if (casilla.Checked) elegidos.Add(id);
                else elegidos.Remove(id);
            }

            SeleccionExportar = elegidos.ToList();
        }

        protected void btnExpTodos_Click(object sender, EventArgs e)
        {
            if (actor == null || !PuedeModelos) return;

            List<ModeloDispositivo_BE> modelos = null;
            if (!Intentar(() => modelos = new ModeloDispositivo_BLL().Listar(actor), "Dispositivos.ModelosExportar", FallarModelos)) return;

            SeleccionExportar = modelos.Select(m => m.IdModelo).ToList();
            AbrirModal("modalModelos");
        }

        protected void btnExpNinguno_Click(object sender, EventArgs e)
        {
            SeleccionExportar = new List<int>();
            AbrirModal("modalModelos");
        }

        protected void btnExpAnterior_Click(object sender, EventArgs e)
        {
            PaginaExportar = Math.Max(1, PaginaExportar - 1);
            AbrirModal("modalModelos");
        }

        protected void btnExpSiguiente_Click(object sender, EventArgs e)
        {
            PaginaExportar = PaginaExportar + 1;
            AbrirModal("modalModelos");
        }

        protected void btnCancelarExport_Click(object sender, EventArgs e)
        {
            ExportandoModelos = false;
            AbrirModal("modalModelos");
        }

        protected void btnAceptarExport_Click(object sender, EventArgs e)
        {
            if (actor == null || !PuedeModelos) return;

            List<int> elegidos = SeleccionExportar;

            byte[] datos = null;

            if (!Intentar(() => datos = new ModeloDispositivo_BLL().ExportarXml(actor, elegidos), "Dispositivos.ModelosExportar", FallarModelos)) return;

            string nombre = NombreArchivoSeguro(txtNombreArchivo.Text);
            string codificado = Uri.EscapeDataString(nombre);
            string alternativo = new string(nombre.Select(c => c < 128 ? c : '_').ToArray());

            Response.Clear();
            Response.ContentType = "application/xml";
            Response.AddHeader("Content-Disposition", "attachment; filename=\"" + alternativo + "\"; filename*=UTF-8''" + codificado);
            Response.Cookies.Add(new HttpCookie("falke_descarga", "1") { Path = "/" });
            Response.BinaryWrite(datos);
            Response.Flush();
            Response.SuppressContent = true;
            Context.ApplicationInstance.CompleteRequest();
        }

        // Sin caracteres inválidos, sin ".xml" repetido y con un largo razonable.
        private static string NombreArchivoSeguro(string pedido)
        {
            string nombre = (pedido ?? string.Empty).Trim();

            foreach (char invalido in System.IO.Path.GetInvalidFileNameChars()) nombre = nombre.Replace(invalido.ToString(), string.Empty);

            nombre = nombre.Replace("\"", string.Empty).Replace(";", string.Empty).Trim().TrimEnd('.');

            if (nombre.EndsWith(".xml", StringComparison.OrdinalIgnoreCase)) nombre = nombre.Substring(0, nombre.Length - 4).TrimEnd();
            if (nombre.Length > 80) nombre = nombre.Substring(0, 80).TrimEnd();
            if (nombre.Length == 0) nombre = "modelos-dispositivo-" + DateTime.Now.ToString("yyyyMMdd", CultureInfo.InvariantCulture);

            return nombre + ".xml";
        }

        protected void btnAnalizarModelos_Click(object sender, EventArgs e)
        {
            if (actor == null || !PuedeModelos) return;

            Session.Remove(CLAVE_IMPORTACION);
            ExportandoModelos = false;

            if (!fuModelos.HasFile)
            {
                FallarModelos(IdiomaActual_GUI.Texto("modelo_import_archivo_vacio"));
                return;
            }

            byte[] datos = fuModelos.FileBytes;
            ImportacionModelos_BE importacion = null;

            if (!Intentar(() => importacion = new ModeloDispositivo_BLL().AnalizarXml(actor, datos), "Dispositivos.ModelosAnalizar", FallarModelos)) return;

            Session[CLAVE_IMPORTACION] = importacion;
            rearmarImportacion = true;
            AbrirModal("modalModelos");
        }

        protected void btnDescartarImport_Click(object sender, EventArgs e)
        {
            Session.Remove(CLAVE_IMPORTACION);
            AbrirModal("modalModelos");
        }

        protected void btnConfirmarImport_Click(object sender, EventArgs e)
        {
            if (actor == null || !PuedeModelos) return;

            var importacion = Session[CLAVE_IMPORTACION] as ImportacionModelos_BE;

            if (importacion == null)
            {
                FallarModelos(IdiomaActual_GUI.Texto("modelo_import_sin_pendiente"));
                return;
            }

            var elegidos = new List<string>();

            foreach (RepeaterItem item in rptImportacion.Items)
            {
                var casilla = item.FindControl("chkImportar") as CheckBox;
                var nombre = item.FindControl("hfNombreImp") as HiddenField;

                if (casilla != null && nombre != null && casilla.Enabled && casilla.Checked) elegidos.Add(nombre.Value);
            }

            int creados = 0;

            if (!Intentar(() => creados = new ModeloDispositivo_BLL().AplicarImportacion(actor, importacion, elegidos), "Dispositivos.ModelosImportar", FallarModelos)) return;

            Session.Remove(CLAVE_IMPORTACION);
            RedirigirModelos(IdiomaActual_GUI.Texto("modelo_import_aplicado", creados));
        }

        private static int OrdenResultado(ResultadoImportacionModelo resultado)
        {
            switch (resultado)
            {
                case ResultadoImportacionModelo.Error: return 0;
                case ResultadoImportacionModelo.Advertencia: return 1;
                case ResultadoImportacionModelo.Nuevo: return 2;
                default: return 3;
            }
        }

        private static string Chip(string clase, string clave, int cantidad)
        {
            if (cantidad == 0) return string.Empty;

            return "<span class=\"badge " + clase + "\">" + HttpUtility.HtmlEncode(IdiomaActual_GUI.Texto(clave, cantidad)) + "</span>";
        }

        private static string BadgeEstado(bool activo)
        {
            return "<span class=\"badge " + (activo ? "badge-exito" : "badge-neutro") + "\">"
                + HttpUtility.HtmlEncode(IdiomaActual_GUI.Texto(activo ? "modelo_import_activo" : "modelo_import_de_baja")) + "</span>";
        }

        protected static string BadgeArchivo(object linea)
        {
            return BadgeEstado(((LineaImportacionModelo_BE)linea).Activo);
        }

        protected static string BadgePlataforma(object linea)
        {
            bool? activo = ((LineaImportacionModelo_BE)linea).ActivoPlataforma;

            if (!activo.HasValue) return "<span class=\"texto-suave\">" + HttpUtility.HtmlEncode(IdiomaActual_GUI.Texto("modelo_import_no_existe")) + "</span>";

            return BadgeEstado(activo.Value);
        }

        protected static bool EsNuevo(object linea)
        {
            return ((LineaImportacionModelo_BE)linea).Resultado == ResultadoImportacionModelo.Nuevo;
        }

        protected static string ClaseResultado(object linea)
        {
            switch (((LineaImportacionModelo_BE)linea).Resultado)
            {
                case ResultadoImportacionModelo.Nuevo: return "badge-exito";
                case ResultadoImportacionModelo.Advertencia: return "badge-alerta";
                case ResultadoImportacionModelo.Error: return "badge-peligro";
                default: return "badge-neutro";
            }
        }

        protected static string TextoResultado(object linea)
        {
            switch (((LineaImportacionModelo_BE)linea).Resultado)
            {
                case ResultadoImportacionModelo.Nuevo: return IdiomaActual_GUI.Texto("modelo_import_nuevo");
                case ResultadoImportacionModelo.Advertencia: return IdiomaActual_GUI.Texto("modelo_import_advertencia");
                case ResultadoImportacionModelo.Error: return IdiomaActual_GUI.Texto("modelo_import_error");
                default: return IdiomaActual_GUI.Texto("modelo_import_sin_cambios");
            }
        }

        protected static string NombreFila(object linea)
        {
            string nombre = ((LineaImportacionModelo_BE)linea).Nombre;

            if (string.IsNullOrWhiteSpace(nombre))
                return "<em class=\"texto-suave\">" + HttpUtility.HtmlEncode(IdiomaActual_GUI.Texto("modelo_import_sin_nombre")) + "</em>";

            return HttpUtility.HtmlEncode(nombre);
        }

        // Signo "?" junto al resultado: al pasar el mouse (o enfocar con el teclado) muestra el detalle, si lo hay.
        protected static string AyudaDetalle(object linea)
        {
            string detalle = TextoDetalle(linea);

            if (detalle.Length == 0) return string.Empty;

            string codificado = HttpUtility.HtmlAttributeEncode(detalle);

            return "<span class=\"ayuda-dato\" tabindex=\"0\" role=\"img\" title=\"" + codificado + "\" aria-label=\"" + codificado + "\">?</span>";
        }

        // Los errores se leen sin tener que pasar el mouse: el motivo va debajo del nombre.
        protected static string ErrorDebajo(object linea)
        {
            if (((LineaImportacionModelo_BE)linea).Resultado != ResultadoImportacionModelo.Error) return string.Empty;

            string detalle = TextoDetalle(linea);

            return detalle.Length == 0 ? string.Empty : "<div class=\"error-fila\">" + HttpUtility.HtmlEncode(detalle) + "</div>";
        }

        protected static string TextoDetalle(object linea)
        {
            var l = (LineaImportacionModelo_BE)linea;

            if (string.IsNullOrEmpty(l.ClaveMensaje)) return string.Empty;

            return l.ParametroMensaje == null ? IdiomaActual_GUI.Texto(l.ClaveMensaje) : IdiomaActual_GUI.Texto(l.ClaveMensaje, l.ParametroMensaje);
        }

        private void FallarModelos(string mensaje)
        {
            AvisarModelos("aviso-peligro", mensaje);
            AbrirModal("modalModelos");
        }

        private void RedirigirModelos(string exito)
        {
            Session[CLAVE_AVISO_MODELOS] = exito;
            Response.Redirect("Dispositivos.aspx?modelos=1&pm=" + PaginaModelos.ToString(CultureInfo.InvariantCulture), false);
            Context.ApplicationInstance.CompleteRequest();
        }

        private void EjecutarModelos(Action accion, string origen, string exito)
        {
            if (!Intentar(accion, origen, FallarModelos)) return;

            RedirigirModelos(exito);
        }

        private bool Ejecutar(Action accion, string origen, string modal)
        {
            return Intentar(accion, origen, mensaje => Fallar(mensaje, modal));
        }

        private void Fallar(string mensaje, string modal)
        {
            Avisar("aviso-peligro", mensaje);

            if (modal != null) AbrirModal(modal);
        }

        private void AbrirModal(string modal)
        {
            ClientScript.RegisterStartupScript(GetType(), "abrir" + modal,
                "window.addEventListener('load',function(){try{window.Falke.abrirModal('" + modal + "');}catch(e){}});", true);
        }

        private void IrAlDetalle(int idDispositivo, string aviso)
        {
            Session[CLAVE_AVISO] = aviso;
            Response.Redirect(idDispositivo > 0 ? "Dispositivos.aspx?id=" + idDispositivo : "Dispositivos.aspx", false);
            Context.ApplicationInstance.CompleteRequest();
        }

        private void AvisarModelos(string variante, string texto)
        {
            Avisar(pnlAvisoModelos, litAvisoModelos, variante, texto);
        }

        protected static string Fecha(DateTime fecha)
        {
            return fecha.ToString("d MMM yyyy", Cultura);
        }

        protected static string Fecha(DateTime? fecha)
        {
            return fecha.HasValue ? Fecha(fecha.Value) : "—";
        }

        protected static string Dato(string valor)
        {
            return string.IsNullOrWhiteSpace(valor) ? "—" : valor;
        }

        protected static string Hasta(object item)
        {
            var p = (Prestamo_BE)item;

            return p.Abierto ? IdiomaActual_GUI.Texto("disp_prestamo_en_curso") : Fecha(p.FechaDevolucion);
        }

        protected static string Etiqueta(EstadoDispositivo estado)
        {
            return IdiomaActual_GUI.Texto(Dispositivo_BLL.ClaveEstado(estado));
        }

        protected static string ClasePunto(EstadoDispositivo estado)
        {
            switch (estado)
            {
                case EstadoDispositivo.EnUso: return "enUso";
                case EstadoDispositivo.EnMantenimiento: return "mantenimiento";
                case EstadoDispositivo.DeBaja: return "baja";
                default: return "disponible";
            }
        }
        protected static string ClaseFila(object item)
        {
            return ((Dispositivo_BE)item).Estado == EstadoDispositivo.DeBaja ? "fila-baja-dispositivo" : string.Empty;
        }

        protected bool EstaAbierto(object item)
        {
            return ((Dispositivo_BE)item).IdDispositivo == idAbierto;
        }

        protected List<Prestamo_BE> HistorialDe(object item)
        {
            List<Prestamo_BE> lista;

            return historiales.TryGetValue(((Dispositivo_BE)item).IdDispositivo, out lista) ? lista : new List<Prestamo_BE>();
        }

        protected bool MostrarAsignar(object item)
        {
            return PuedeAsignar && ((Dispositivo_BE)item).Estado == EstadoDispositivo.Disponible;
        }

        protected bool MostrarDevolver(object item)
        {
            return PuedeAsignar && ((Dispositivo_BE)item).Estado == EstadoDispositivo.EnUso;
        }

        protected bool MostrarMantenimiento(object item)
        {
            return PuedeAlta && ((Dispositivo_BE)item).Estado == EstadoDispositivo.Disponible;
        }

        protected bool MostrarTerminar(object item)
        {
            return PuedeAlta && ((Dispositivo_BE)item).Estado == EstadoDispositivo.EnMantenimiento;
        }

        protected bool MostrarEditar(object item)
        {
            return PuedeAlta && ((Dispositivo_BE)item).Estado != EstadoDispositivo.DeBaja;
        }

        protected bool MostrarBaja(object item)
        {
            EstadoDispositivo estado = ((Dispositivo_BE)item).Estado;

            return PuedeAlta && (estado == EstadoDispositivo.Disponible || estado == EstadoDispositivo.EnMantenimiento);
        }

        protected bool HayAcciones(object item)
        {
            return MostrarAsignar(item) || MostrarDevolver(item) || MostrarMantenimiento(item) || MostrarTerminar(item) || MostrarEditar(item) || MostrarBaja(item);
        }
    }
}
