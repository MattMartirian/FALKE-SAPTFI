<%@ Page Language="C#" MasterPageFile="~/App.master" AutoEventWireup="true" CodeFile="Dispositivos.aspx.cs" Inherits="GUI.Dispositivos" Title="[[app_dispositivos]]" %>

<asp:Content ContentPlaceHolderID="cabeza" runat="server">
    <style>

        .punto-estado
        {
            width: 9px;
            height: 9px;
            border-radius: var(--radio-full);
            display: inline-block;
            margin-right: 7px;
            background: var(--texto-tenue);
        }

        .punto-estado.enUso { background: var(--exito); }
        .punto-estado.disponible { background: var(--info); }
        .punto-estado.mantenimiento { background: var(--alerta); }
        .punto-estado.baja { background: var(--peligro); }

        .fila-baja-dispositivo > td
        {
            opacity: .55;
        }

        /* Las columnas tienen ancho fijo: abrir un detalle no cambia la disposición de la tabla. */
        #tablaDispositivos
        {
            table-layout: fixed;
            min-width: 820px;
        }

        #tablaDispositivos th:nth-child(1) { width: 17%; }
        #tablaDispositivos th:nth-child(2) { width: 21%; }
        #tablaDispositivos th:nth-child(3) { width: 17%; }
        #tablaDispositivos th:nth-child(4) { width: 14%; }
        #tablaDispositivos th:nth-child(5) { width: 14%; }
        #tablaDispositivos th:nth-child(6) { width: 170px; }

        #tablaDispositivos td
        {
            overflow-wrap: anywhere;
        }

        /* El detalle se despliega debajo de su dispositivo con la misma animación de las preguntas frecuentes. */
        .tabla tbody tr.fila-detalle:hover
        {
            background: transparent;
        }

        .tabla tbody tr.fila-detalle > td
        {
            padding: 0;
        }

        .acordeon-panel.ancho > *
        {
            max-width: none;
            padding: 0 20px;
        }

        .acordeon-panel.abierto .detalle-interno
        {
            border-bottom: 1px solid var(--borde);
        }

        .detalle-interno
        {
            background: var(--superficie-2);
            color: var(--texto);
            font-size: .88rem;
        }

        .detalle-cuerpo
        {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 28px;
        }

        .datos-dispositivo
        {
            width: 100%;
            border-collapse: collapse;
        }

        .datos-dispositivo th,
        .datos-dispositivo td
        {
            padding: 8px 0;
            border-bottom: 1px solid var(--borde);
            text-align: left;
            vertical-align: top;
        }

        .datos-dispositivo th
        {
            width: 42%;
            font-weight: 600;
            color: var(--texto-suave);
            padding-right: 16px;
        }

        .datos-dispositivo tr:last-child th,
        .datos-dispositivo tr:last-child td
        {
            border-bottom: 0;
        }

        /* Si hay muchos préstamos, la lista se desplaza dentro del detalle en lugar de estirarlo. */
        .historial-scroll
        {
            max-height: 190px;
            overflow-y: auto;
            border: 1px solid var(--borde);
            border-radius: var(--radio-md);
            background: var(--superficie);
        }

        .historial-scroll .tabla tbody tr:last-child td
        {
            border-bottom: 0;
        }

        .acciones-detalle
        {
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
            margin-top: 18px;
            padding-top: 16px;
            border-top: 1px solid var(--borde);
        }

        /* Botón "Ver detalle": cambia de texto y gira la flecha según esté abierto. */
        .btn-detalle .signo
        {
            transition: transform .28s cubic-bezier(.22, 1, .36, 1);
        }

        .btn-detalle[aria-expanded="true"] .signo
        {
            transform: rotate(180deg);
        }

        .btn-detalle .t-ocultar,
        .btn-detalle[aria-expanded="true"] .t-ver
        {
            display: none;
        }

        .btn-detalle[aria-expanded="true"] .t-ocultar
        {
            display: inline;
        }

        .agregar-modelo
        {
            display: flex;
            gap: 10px;
            align-items: flex-start;
        }

        .agregar-modelo .entrada
        {
            flex: 1;
        }

        .modelos-paginado
        {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 12px;
            margin-top: 12px;
        }

        .modelos-paginado .fila
        {
            gap: 8px;
        }

        .importacion-panel
        {
            border: 1px solid var(--borde);
            border-radius: var(--radio-lg);
            padding: 18px;
        }

        .importacion-titulo
        {
            margin: 0 0 10px;
            font-weight: 600;
            font-size: 1.02rem;
        }

        .importacion-chips
        {
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
            margin-bottom: 14px;
        }

        .importacion-lista
        {
            max-height: min(440px, 55vh);
            overflow: auto;
        }

        .importacion-lista thead th
        {
            position: sticky;
            top: 0;
            z-index: 1;
            background: var(--superficie-2);
        }

        .ayuda-dato
        {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 18px;
            height: 18px;
            margin-left: 8px;
            border: 1px solid var(--borde);
            border-radius: var(--radio-full);
            color: var(--texto-suave);
            font-size: .72rem;
            font-weight: 600;
            cursor: help;
        }

        .ayuda-dato:hover,
        .ayuda-dato:focus
        {
            border-color: var(--info);
            color: var(--info);
            outline: none;
        }

        .error-fila
        {
            margin-top: 2px;
            font-size: .8rem;
            color: var(--peligro);
        }

        .importacion-acciones
        {
            display: flex;
            justify-content: flex-end;
            gap: 10px;
            margin-top: 16px;
        }

        .tabla-modelos .entrada
        {
            min-width: 200px;
        }

        .tabla-modelos td
        {
            white-space: nowrap;
        }

        .grilla-exportar
        {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 1px;
            background: var(--borde);
            border: 1px solid var(--borde);
            border-radius: var(--radio-lg);
            overflow: hidden;
        }

        .celda-exportar
        {
            display: flex;
            align-items: center;
            gap: 10px;
            min-height: 66px;
            padding: 12px 14px;
            background: var(--superficie);
            cursor: pointer;
            line-height: 1.3;
        }

        .celda-exportar:hover
        {
            background: var(--superficie-2);
        }

        .celda-exportar:has(input:checked),
        .celda-exportar:has(input:checked):hover
        {
            background: var(--acento-suave);
        }

        .celda-exportar input
        {
            flex: none;
        }

        .celda-exportar .celda-nombre
        {
            flex: 1;
            min-width: 0;
            overflow-wrap: anywhere;
        }

        .celda-vacia,
        .celda-vacia:hover
        {
            cursor: default;
            background: var(--fondo);
        }

        .exportar-lista
        {
            max-height: min(380px, 50vh);
            overflow: auto;
        }

        .exportar-barra
        {
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            gap: 8px;
            margin-bottom: 12px;
        }

        .exportar-barra .texto-chico
        {
            margin-left: auto;
        }

        .exportar-archivo
        {
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .exportar-archivo .entrada
        {
            flex: 1;
        }

        .tabla-importacion
        {
            table-layout: fixed;
            width: 100%;
        }

        .fila-importar
        {
            display: flex;
            align-items: flex-start;
            gap: 10px;
            cursor: pointer;
        }

        .fila-importar input
        {
            margin-top: 3px;
            flex: none;
        }

        .fila-importar input:disabled
        {
            cursor: not-allowed;
        }

        .tabla-importacion .error-fila
        {
            margin-left: 26px;
        }

        .tabla-importacion td
        {
            white-space: normal;
            overflow-wrap: anywhere;
            vertical-align: middle;
        }
    </style>
</asp:Content>

<asp:Content ContentPlaceHolderID="cuerpo" runat="server">

    <div class="pagina-cabecera">
        <div>
            <h1 data-i18n="dispositivos.titulo">[[app_dispositivos]]</h1>
            <p class="texto-suave sin-margen" data-i18n="dispositivos.bajada">
                [[dispositivos_inventario_de_eye_trackers_y_a]]
            </p>
        </div>
        <div class="acciones">
            <asp:PlaceHolder ID="phBotonModelos" runat="server">
                <button type="button" class="btn btn-secundario" data-abre-modal="modalModelos">
                    <svg width="17" height="17" aria-hidden="true"><use href="#i-engranaje" /></svg>
                    <span>[[dispositivos_modelos]]</span>
                </button>
            </asp:PlaceHolder>
            <asp:PlaceHolder ID="phBotonAsignar" runat="server">
                <button type="button" class="btn btn-secundario" data-abre-modal="modalAsignar">
                    <svg width="17" height="17" aria-hidden="true"><use href="#i-empresa" /></svg>
                    <span data-i18n="dispositivos.asignar">[[dispositivos_asignar_a_empresa]]</span>
                </button>
            </asp:PlaceHolder>
            <asp:PlaceHolder ID="phBotonAlta" runat="server">
                <button type="button" class="btn btn-primario" data-abre-modal="modalAltaDispositivo">
                    <svg width="18" height="18" aria-hidden="true"><use href="#i-mas" /></svg>
                    <span data-i18n="dispositivos.nuevo">[[dispositivos_alta_de_dispositivo]]</span>
                </button>
            </asp:PlaceHolder>
        </div>
    </div>

    <asp:Panel ID="pnlAviso" runat="server" CssClass="aviso" Visible="false" role="status">
        <svg width="20" height="20" aria-hidden="true"><use href="#i-info" /></svg>
        <p class="sin-margen"><asp:Literal ID="litAviso" runat="server" /></p>
    </asp:Panel>

    <div class="metricas mb-24">
        <div>
            <div class="metrica-valor"><asp:Literal ID="litTotal" runat="server" /></div>
            <div class="metrica-nombre" data-i18n="dispositivos.metrica.total">[[dispositivos_en_inventario]]</div>
        </div>
        <div>
            <div class="metrica-valor"><asp:Literal ID="litPrestados" runat="server" /></div>
            <div class="metrica-nombre" data-i18n="dispositivos.metrica.prestados">[[dispositivos_prestados]]</div>
        </div>
        <div>
            <div class="metrica-valor"><asp:Literal ID="litDisponibles" runat="server" /></div>
            <div class="metrica-nombre" data-i18n="dispositivos.metrica.disponibles">[[dispositivos_disponibles]]</div>
        </div>
        <div>
            <div class="metrica-valor"><asp:Literal ID="litTaller" runat="server" /></div>
            <div class="metrica-nombre" data-i18n="dispositivos.metrica.taller">[[dispositivos_en_mantenimiento]]</div>
        </div>
    </div>

    <asp:Panel ID="pnlFiltros" runat="server" DefaultButton="btnBuscar">
        <div class="filtros">
            <div class="campo">
                <label for="txtBuscar" data-i18n="dispositivos.buscar">[[categorias_buscar]]</label>
                <asp:TextBox ID="txtBuscar" runat="server" CssClass="entrada" MaxLength="100" placeholder="[[dispositivos_serie_modelo_o_empresa]]" ClientIDMode="Static" />
            </div>
            <div class="campo">
                <label for="ddlFiltroEstado" data-i18n="dispositivos.estado">[[dispositivos_estado]]</label>
                <asp:DropDownList ID="ddlFiltroEstado" runat="server" CssClass="entrada" ClientIDMode="Static" />
            </div>
            <div class="campo">
                <label for="ddlFiltroModelo" data-i18n="dispositivos.modelo">[[dispositivos_modelo]]</label>
                <asp:DropDownList ID="ddlFiltroModelo" runat="server" CssClass="entrada" ClientIDMode="Static" />
            </div>
            <div class="acciones-filtro">
                <asp:Button ID="btnBuscar" runat="server" CssClass="btn btn-secundario" Text="[[categorias_buscar]]" OnClick="btnBuscar_Click" CausesValidation="false" />
            </div>
        </div>
    </asp:Panel>

    <asp:HiddenField ID="hfDispositivo" runat="server" ClientIDMode="Static" />

    <div class="tabla-scroll">
        <table class="tabla" id="tablaDispositivos">
            <caption class="solo-lectores">[[dispositivos_inventario_de_dispositivos]]</caption>
            <thead>
                <tr>
                    <th scope="col" data-i18n="dispositivos.col.serie">[[dispositivos_numero_de_serie]]</th>
                    <th scope="col" data-i18n="dispositivos.col.modelo">[[dispositivos_modelo]]</th>
                    <th scope="col" data-i18n="dispositivos.col.empresa">[[bitacora_empresa]]</th>
                    <th scope="col" data-i18n="dispositivos.col.entrega">[[dispositivos_entregado]]</th>
                    <th scope="col" data-i18n="dispositivos.col.estado">[[dispositivos_estado]]</th>
                    <th scope="col"><span class="solo-lectores" data-i18n="comun.acciones">[[categorias_acciones]]</span></th>
                </tr>
            </thead>
            <tbody>
                <asp:Repeater ID="rptDispositivos" runat="server" EnableViewState="false">
                    <ItemTemplate>
                        <tr class="<%#: ClaseFila(Container.DataItem) %>">
                            <td class="mono"><%#: Eval("NumeroSerie") %></td>
                            <td><%#: Eval("Modelo") %></td>
                            <td><%#: Dato((string)Eval("EmpresaActual")) %></td>
                            <td class="texto-suave"><%#: Fecha((DateTime?)Eval("FechaEntregaActual")) %></td>
                            <td><span class="punto-estado <%#: ClasePunto((BE.EstadoDispositivo)Eval("Estado")) %>" aria-hidden="true"></span><%#: Etiqueta((BE.EstadoDispositivo)Eval("Estado")) %></td>
                            <td>
                                <div class="acciones-fila">
                                    <button type="button" class="btn btn-secundario btn-chico btn-detalle" data-acordeon
                                            aria-controls="det-<%#: Eval("IdDispositivo") %>" aria-expanded="<%#: EstaAbierto(Container.DataItem) ? "true" : "false" %>">
                                        <span class="t-ver">[[dispositivos_ver_detalle]]</span><span class="t-ocultar">[[dispositivos_ocultar_detalle]]</span>
                                        <svg class="signo" width="15" height="15" aria-hidden="true"><use href="#i-flecha-abajo" /></svg>
                                    </button>
                                </div>
                            </td>
                        </tr>
                        <tr class="fila-detalle">
                            <td colspan="6">
                                <div class="acordeon-panel ancho<%#: EstaAbierto(Container.DataItem) ? " abierto" : "" %>" id="det-<%#: Eval("IdDispositivo") %>">
                                    <div class="detalle-interno">
                                        <div class="detalle-cuerpo">
                                            <div>
                                                <table class="datos-dispositivo">
                                                    <tbody>
                                                        <tr><th scope="row">[[dispositivos_prestado_a]]</th><td><%#: Dato((string)Eval("EmpresaActual")) %></td></tr>
                                                        <tr><th scope="row">[[dispositivos_fecha_de_entrega]]</th><td><%#: Fecha((DateTime?)Eval("FechaEntregaActual")) %></td></tr>
                                                        <tr><th scope="row">[[dispositivos_driver_requerido]]</th><td class="mono"><%#: Dato((string)Eval("DriverRequerido")) %></td></tr>
                                                        <tr><th scope="row">[[dispositivos_firmware]]</th><td class="mono"><%#: Dato((string)Eval("Firmware")) %></td></tr>
                                                    </tbody>
                                                </table>
                                            </div>
                                            <div>
                                                <p class="etiqueta" data-i18n="dispositivos.det.historial">[[dispositivos_historial_de_prestamos]]</p>
                                                <asp:Repeater runat="server" DataSource='<%# HistorialDe(Container.DataItem) %>' Visible='<%# HistorialDe(Container.DataItem).Count > 0 %>'>
                                                    <HeaderTemplate>
                                                        <div class="historial-scroll">
                                                            <table class="tabla">
                                                                <caption class="solo-lectores">[[dispositivos_historial_de_prestamos_del_dispositivo]]</caption>
                                                                <thead>
                                                                    <tr>
                                                                        <th scope="col">[[bitacora_empresa]]</th>
                                                                        <th scope="col">[[bitacora_desde]]</th>
                                                                        <th scope="col">[[bitacora_hasta]]</th>
                                                                    </tr>
                                                                </thead>
                                                                <tbody>
                                                    </HeaderTemplate>
                                                    <ItemTemplate>
                                                        <tr>
                                                            <td><%#: Eval("NombreEmpresa") %></td>
                                                            <td class="texto-suave"><%#: Fecha((DateTime)Eval("FechaEntrega")) %></td>
                                                            <td class="texto-suave"><%#: Hasta(Container.DataItem) %></td>
                                                        </tr>
                                                    </ItemTemplate>
                                                    <FooterTemplate>
                                                                </tbody>
                                                            </table>
                                                        </div>
                                                    </FooterTemplate>
                                                </asp:Repeater>
                                                <asp:PlaceHolder runat="server" Visible='<%# HistorialDe(Container.DataItem).Count == 0 %>'>
                                                    <p class="texto-chico texto-suave sin-margen">[[dispositivos_todavia_no_se_presto_a_ninguna]]</p>
                                                </asp:PlaceHolder>
                                            </div>
                                        </div>

                                        <asp:PlaceHolder runat="server" Visible='<%# HayAcciones(Container.DataItem) %>'>
                                            <div class="acciones-detalle">
                                                <asp:PlaceHolder runat="server" Visible='<%# MostrarAsignar(Container.DataItem) %>'>
                                                    <button type="button" class="btn btn-primario btn-chico" data-abre-modal="modalAsignar" data-dispositivo="<%#: Eval("IdDispositivo") %>" data-asignar-actual>[[dispositivos_asignar_a_empresa]]</button>
                                                </asp:PlaceHolder>
                                                <asp:PlaceHolder runat="server" Visible='<%# MostrarDevolver(Container.DataItem) %>'>
                                                    <button type="button" class="btn btn-secundario btn-chico" data-abre-modal="modalDevolver" data-dispositivo="<%#: Eval("IdDispositivo") %>">[[dispositivos_registrar_devolucion]]</button>
                                                </asp:PlaceHolder>
                                                <asp:PlaceHolder runat="server" Visible='<%# MostrarMantenimiento(Container.DataItem) %>'>
                                                    <button type="button" class="btn btn-secundario btn-chico" data-dispositivo="<%#: Eval("IdDispositivo") %>"
                                                            data-envia="btnMantenimiento" data-confirma="[[dispositivos_enviar_el_dispositivo_a_mantenimiento_de]]">[[dispositivos_enviar_a_mantenimiento]]</button>
                                                </asp:PlaceHolder>
                                                <asp:PlaceHolder runat="server" Visible='<%# MostrarTerminar(Container.DataItem) %>'>
                                                    <button type="button" class="btn btn-secundario btn-chico" data-dispositivo="<%#: Eval("IdDispositivo") %>"
                                                            data-envia="btnTerminar" data-confirma="[[dispositivos_terminar_el_mantenimiento_el_dispositivo]]">[[dispositivos_terminar_mantenimiento]]</button>
                                                </asp:PlaceHolder>
                                                <asp:PlaceHolder runat="server" Visible='<%# MostrarEditar(Container.DataItem) %>'>
                                                    <button type="button" class="btn btn-fantasma btn-chico" data-abre-modal="modalEditar" data-dispositivo="<%#: Eval("IdDispositivo") %>"
                                                            data-modelo="<%#: Eval("IdModelo") %>" data-firmware="<%#: Eval("Firmware") %>" data-driver="<%#: Eval("DriverRequerido") %>" data-rellena-edicion>[[dispositivos_editar_datos]]</button>
                                                </asp:PlaceHolder>
                                                <asp:PlaceHolder runat="server" Visible='<%# MostrarBaja(Container.DataItem) %>'>
                                                    <button type="button" class="btn btn-peligro btn-chico" data-abre-modal="modalBaja" data-dispositivo="<%#: Eval("IdDispositivo") %>">[[dispositivos_dar_de_baja]]</button>
                                                </asp:PlaceHolder>
                                            </div>
                                        </asp:PlaceHolder>
                                    </div>
                                </div>
                            </td>
                        </tr>
                    </ItemTemplate>
                </asp:Repeater>
            </tbody>
        </table>
    </div>

    <asp:PlaceHolder ID="phVacio" runat="server" Visible="false">
        <div class="vacio">
            <svg width="34" height="34" aria-hidden="true"><use href="#i-dispositivo" /></svg>
            <p class="sin-margen" data-i18n="dispositivos.vacio">[[dispositivos_no_hay_dispositivos_que_coincidan_con]]</p>
        </div>
    </asp:PlaceHolder>

    <%-- Botones de las acciones que piden confirmación: los dispara el botón del detalle, después de confirmar. --%>
    <asp:PlaceHolder ID="phAccionesOcultas" runat="server">
        <asp:Button ID="btnMantenimiento" runat="server" style="display:none" Text="[[dispositivos_enviar_a_mantenimiento]]" OnClick="btnMantenimiento_Click" CausesValidation="false" ClientIDMode="Static" />
        <asp:Button ID="btnTerminar" runat="server" style="display:none" Text="[[dispositivos_terminar_mantenimiento]]" OnClick="btnTerminar_Click" CausesValidation="false" ClientIDMode="Static" />
    </asp:PlaceHolder>

    <asp:PlaceHolder ID="phModalModelos" runat="server">
    <div class="modal-fondo" id="modalModelos" role="dialog" aria-modal="true" aria-labelledby="modelosTitulo" hidden>
        <div id="divModalModelos" runat="server" class="modal ancho">
            <div class="modal-cabecera">
                <div>
                    <h2 id="modelosTitulo">[[dispositivos_modelos_de_dispositivo]]</h2>
                    <p class="subtitulo sin-margen">
                        [[dispositivos_un_modelo_no_se_borra_al]]
                    </p>
                </div>
                <button type="button" class="modal-cerrar" data-cierra-modal aria-label="[[categorias_cerrar]]">
                    <svg width="18" height="18" aria-hidden="true"><use href="#i-cerrar" /></svg>
                </button>
            </div>
            <div class="modal-cuerpo">
                <asp:Panel ID="pnlAvisoModelos" runat="server" CssClass="aviso" Visible="false" role="status" ClientIDMode="Static">
                    <svg width="20" height="20" aria-hidden="true"><use href="#i-info" /></svg>
                    <p class="sin-margen"><asp:Literal ID="litAvisoModelos" runat="server" /></p>
                </asp:Panel>

                <asp:PlaceHolder ID="phImportarVista" runat="server" Visible="false">
                    <div class="importacion-panel">
                        <p class="importacion-titulo">[[modelo_import_titulo]]</p>
                        <div class="importacion-chips"><asp:Literal ID="litResumenImport" runat="server" /></div>

                        <asp:Panel ID="pnlPasoImport" runat="server" CssClass="aviso aviso-info" role="status">
                            <svg width="20" height="20" aria-hidden="true"><use href="#i-info" /></svg>
                            <p class="sin-margen"><asp:Literal ID="litPasoImport" runat="server" /></p>
                        </asp:Panel>

                        <asp:PlaceHolder ID="phBarraImport" runat="server">
                            <div class="exportar-barra">
                                <button type="button" class="btn btn-secundario btn-chico" id="btnImpTodos">[[modelo_export_todo]]</button>
                                <button type="button" class="btn btn-secundario btn-chico" id="btnImpNinguno">[[modelo_export_nada]]</button>
                                <span class="texto-chico texto-suave" id="contadorImport" runat="server" clientidmode="Static"></span>
                            </div>
                        </asp:PlaceHolder>

                        <div class="tabla-scroll importacion-lista">
                            <table class="tabla tabla-importacion">
                                <caption class="solo-lectores">[[modelo_import_titulo]]</caption>
                                <colgroup>
                                    <col style="width: 48%" />
                                    <col style="width: 16%" />
                                    <col style="width: 18%" />
                                    <col style="width: 18%" />
                                </colgroup>
                                <thead>
                                    <tr>
                                        <th scope="col">[[dispositivos_nombre]]</th>
                                        <th scope="col">[[modelo_import_col_archivo]]</th>
                                        <th scope="col">[[modelo_import_col_plataforma]]</th>
                                        <th scope="col">[[modelo_import_col_resultado]]</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <asp:Repeater ID="rptImportacion" runat="server">
                                        <ItemTemplate>
                                            <tr>
                                                <td>
                                                    <label class="fila-importar">
                                                        <asp:CheckBox ID="chkImportar" runat="server" Enabled='<%# EsNuevo(Container.DataItem) %>' Checked='<%# EsNuevo(Container.DataItem) %>' />
                                                        <span><%# NombreFila(Container.DataItem) %></span>
                                                    </label>
                                                    <asp:HiddenField ID="hfNombreImp" runat="server" Value='<%# Eval("Nombre") %>' />
                                                    <%# ErrorDebajo(Container.DataItem) %>
                                                </td>
                                                <td><%# BadgeArchivo(Container.DataItem) %></td>
                                                <td><%# BadgePlataforma(Container.DataItem) %></td>
                                                <td><span class="badge <%#: ClaseResultado(Container.DataItem) %>"><%#: TextoResultado(Container.DataItem) %></span><%# AyudaDetalle(Container.DataItem) %></td>
                                            </tr>
                                        </ItemTemplate>
                                    </asp:Repeater>
                                </tbody>
                            </table>
                        </div>

                        <div class="importacion-acciones">
                            <asp:Button ID="btnDescartarImport" runat="server" CssClass="btn btn-secundario" Text="[[modelo_import_cancelar]]" OnClick="btnDescartarImport_Click" CausesValidation="false" />
                            <asp:Button ID="btnConfirmarImport" runat="server" CssClass="btn btn-primario" OnClick="btnConfirmarImport_Click" CausesValidation="false" />
                        </div>
                    </div>
                </asp:PlaceHolder>

                <asp:PlaceHolder ID="phExportar" runat="server" Visible="false">
                    <div class="importacion-panel">
                        <p class="importacion-titulo">[[modelo_export_titulo]]</p>
                        <p class="texto-chico texto-suave">[[modelo_export_ayuda]]</p>

                        <div class="exportar-barra">
                            <asp:Button ID="btnExpTodos" runat="server" CssClass="btn btn-secundario btn-chico" Text="[[modelo_export_todo]]" OnClick="btnExpTodos_Click" CausesValidation="false" />
                            <asp:Button ID="btnExpNinguno" runat="server" CssClass="btn btn-secundario btn-chico" Text="[[modelo_export_nada]]" OnClick="btnExpNinguno_Click" CausesValidation="false" />
                            <span class="texto-chico texto-suave" id="contadorExport" runat="server" clientidmode="Static"></span>
                        </div>

                        <div class="exportar-lista">
                            <asp:Repeater ID="rptExportar" runat="server">
                                <HeaderTemplate><div class="grilla-exportar"></HeaderTemplate>
                                <ItemTemplate>
                                    <asp:PlaceHolder runat="server" Visible='<%# (int)Eval("IdModelo") > 0 %>'>
                                        <label class="celda-exportar">
                                            <asp:CheckBox ID="chkModelo" runat="server" Checked="true" />
                                            <span class="celda-nombre"><%#: Eval("Nombre") %></span>
                                            <asp:HiddenField ID="hfIdModelo" runat="server" Value='<%# Eval("IdModelo") %>' />
                                        </label>
                                    </asp:PlaceHolder>
                                    <asp:PlaceHolder runat="server" Visible='<%# (int)Eval("IdModelo") == 0 %>'>
                                        <div class="celda-exportar celda-vacia" aria-hidden="true"></div>
                                    </asp:PlaceHolder>
                                </ItemTemplate>
                                <FooterTemplate></div></FooterTemplate>
                            </asp:Repeater>
                        </div>

                        <asp:PlaceHolder ID="phPaginadoExportar" runat="server" Visible="false">
                            <div class="modelos-paginado">
                                <span class="texto-chico texto-suave"><asp:Literal ID="litPaginaExportar" runat="server" /></span>
                                <div class="fila">
                                    <asp:Button ID="btnExpAnterior" runat="server" CssClass="btn btn-fantasma btn-chico" Text="[[bitacora_anterior]]" OnClick="btnExpAnterior_Click" CausesValidation="false" />
                                    <asp:Button ID="btnExpSiguiente" runat="server" CssClass="btn btn-fantasma btn-chico" Text="[[bitacora_siguiente]]" OnClick="btnExpSiguiente_Click" CausesValidation="false" />
                                </div>
                            </div>
                        </asp:PlaceHolder>

                        <div class="campo mt-16">
                            <label for="txtNombreArchivo">[[modelo_export_nombre_archivo]]</label>
                            <div class="exportar-archivo">
                                <asp:TextBox ID="txtNombreArchivo" runat="server" CssClass="entrada" MaxLength="80" ClientIDMode="Static" />
                                <span class="texto-suave">.xml</span>
                            </div>
                        </div>

                        <div class="importacion-acciones">
                            <asp:Button ID="btnCancelarExport" runat="server" CssClass="btn btn-secundario" Text="[[categorias_cancelar]]" OnClick="btnCancelarExport_Click" CausesValidation="false" />
                            <asp:Button ID="btnAceptarExport" runat="server" CssClass="btn btn-primario" Text="[[modelo_export_aceptar]]" OnClick="btnAceptarExport_Click" CausesValidation="false" ClientIDMode="Static" />
                        </div>
                    </div>
                </asp:PlaceHolder>

                <asp:PlaceHolder ID="phGestionModelos" runat="server">
                <div class="campo">
                    <label for="txtNuevoModelo">[[dispositivos_agregar_un_modelo]]</label>
                    <div class="agregar-modelo">
                        <asp:TextBox ID="txtNuevoModelo" runat="server" CssClass="entrada" MaxLength="50" placeholder="Tobii Eye Tracker 5" ClientIDMode="Static" />
                        <asp:Button ID="btnAgregarModelo" runat="server" CssClass="btn btn-primario" Text="[[comun_agregar]]" OnClick="btnAgregarModelo_Click" CausesValidation="false" ClientIDMode="Static" />
                    </div>
                </div>

                <div class="campo">
                    <label>[[modelo_catalogo_xml]]</label>
                    <div class="fila">
                        <asp:Button ID="btnExportarModelos" runat="server" CssClass="btn btn-secundario" Text="[[modelo_exportar]]" OnClick="btnExportarModelos_Click" CausesValidation="false" ClientIDMode="Static" />
                        <button type="button" class="btn btn-secundario" id="btnElegirXml">[[modelo_importar]]</button>
                        <asp:FileUpload ID="fuModelos" runat="server" CssClass="solo-lectores" accept=".xml,application/xml,text/xml" ClientIDMode="Static" />
                        <asp:Button ID="btnAnalizarModelos" runat="server" style="display:none" Text="[[modelo_importar]]" OnClick="btnAnalizarModelos_Click" CausesValidation="false" ClientIDMode="Static" />
                    </div>
                </div>

                <div class="tabla-scroll">
                    <table class="tabla tabla-modelos">
                        <caption class="solo-lectores">[[dispositivos_modelos_de_dispositivo]]</caption>
                        <thead>
                            <tr>
                                <th scope="col">[[dispositivos_nombre]]</th>
                                <th scope="col">[[app_dispositivos]]</th>
                                <th scope="col">[[dispositivos_estado]]</th>
                                <th scope="col"><span class="solo-lectores">[[categorias_acciones]]</span></th>
                            </tr>
                        </thead>
                        <tbody>
                            <asp:Repeater ID="rptModelos" runat="server" OnItemCommand="rptModelos_ItemCommand">
                                <ItemTemplate>
                                    <tr class="<%#: (bool)Eval("Activo") ? "" : "fila-baja-dispositivo" %>">
                                        <td><asp:TextBox ID="txtNombreModelo" runat="server" CssClass="entrada" MaxLength="50" Text='<%# Eval("Nombre") %>' /></td>
                                        <td class="texto-suave"><%#: Eval("CantidadDispositivos") %></td>
                                        <td><span class="badge <%#: (bool)Eval("Activo") ? "badge-exito" : "badge-neutro" %>"><%#: (bool)Eval("Activo") ? "Activo" : "De baja" %></span></td>
                                        <td>
                                            <div class="acciones-fila">
                                                <asp:Button runat="server" CssClass="btn btn-secundario btn-chico" Text="[[comun_guardar_nombre]]" CommandName="renombrar" CommandArgument='<%# Eval("IdModelo") %>' CausesValidation="false" data-guardar="si" />
                                                <asp:Button runat="server" CssClass='<%# (bool)Eval("Activo") ? "btn btn-peligro btn-chico" : "btn btn-secundario btn-chico" %>'
                                                            Text='<%# (bool)Eval("Activo") ? "Dar de baja" : "Reactivar" %>' CommandName='<%# (bool)Eval("Activo") ? "baja" : "reactivar" %>'
                                                            CommandArgument='<%# Eval("IdModelo") %>' CausesValidation="false" />
                                            </div>
                                        </td>
                                    </tr>
                                </ItemTemplate>
                            </asp:Repeater>
                        </tbody>
                    </table>
                </div>
                <asp:PlaceHolder ID="phPaginadoModelos" runat="server" Visible="false">
                    <div class="modelos-paginado">
                        <span class="texto-chico texto-suave"><asp:Literal ID="litPaginaModelos" runat="server" /></span>
                        <div class="fila">
                            <asp:Button ID="btnModAnterior" runat="server" CssClass="btn btn-fantasma btn-chico" Text="[[bitacora_anterior]]" OnClick="btnModAnterior_Click" CausesValidation="false" />
                            <asp:Button ID="btnModSiguiente" runat="server" CssClass="btn btn-fantasma btn-chico" Text="[[bitacora_siguiente]]" OnClick="btnModSiguiente_Click" CausesValidation="false" />
                        </div>
                    </div>
                </asp:PlaceHolder>
                <asp:PlaceHolder ID="phSinModelos" runat="server" Visible="false">
                    <p class="texto-chico texto-suave mt-8 sin-margen">[[dispositivos_todavia_no_hay_modelos_agrega_el]]</p>
                </asp:PlaceHolder>
                </asp:PlaceHolder>
            </div>
            <div class="modal-pie">
                <button type="button" class="btn btn-secundario" data-cierra-modal>[[categorias_cerrar]]</button>
            </div>
        </div>
    </div>
    </asp:PlaceHolder>

    <asp:PlaceHolder ID="phModalAsignar" runat="server">
    <div class="modal-fondo" id="modalAsignar" role="dialog" aria-modal="true" aria-labelledby="asigTitulo" hidden>
        <div class="modal">
            <div class="modal-cabecera">
                <div>
                    <h2 id="asigTitulo" data-i18n="asignar.titulo">[[dispositivos_asignar_dispositivo]]</h2>
                    <p class="subtitulo sin-margen" data-i18n="asignar.subtitulo">
                        [[dispositivos_el_prestamo_queda_asociado_a_la]]
                    </p>
                </div>
                <button type="button" class="modal-cerrar" data-cierra-modal aria-label="[[categorias_cerrar]]">
                    <svg width="18" height="18" aria-hidden="true"><use href="#i-cerrar" /></svg>
                </button>
            </div>
            <div class="modal-cuerpo">
                <div class="campo">
                    <label for="ddlAsigDispositivo" data-i18n="asignar.dispositivo">[[dispositivos_dispositivo_disponible]]</label>
                    <asp:DropDownList ID="ddlAsigDispositivo" runat="server" CssClass="entrada" ClientIDMode="Static" data-foco-inicial="si" />
                </div>
                <div class="campo">
                    <label for="ddlAsigEmpresa" data-i18n="asignar.empresa">[[bitacora_empresa]]</label>
                    <asp:DropDownList ID="ddlAsigEmpresa" runat="server" CssClass="entrada" ClientIDMode="Static" />
                    <p class="ayuda" data-i18n="asignar.empresa.ayuda">
                        [[dispositivos_solo_aparecen_las_empresas_activas_con]]
                    </p>
                </div>
                <div class="aviso aviso-info mb-0">
                    <svg width="18" height="18" aria-hidden="true"><use href="#i-info" /></svg>
                    <p class="sin-margen">[[dispositivos_la_fecha_de_entrega_es_la]]</p>
                </div>
            </div>
            <div class="modal-pie">
                <button type="button" class="btn btn-secundario" data-cierra-modal data-i18n="comun.cancelar">[[categorias_cancelar]]</button>
                <asp:Button ID="btnAsignar" runat="server" CssClass="btn btn-primario" Text="[[dispositivos_registrar_prestamo]]" OnClick="btnAsignar_Click" CausesValidation="false" />
            </div>
        </div>
    </div>
    </asp:PlaceHolder>

    <asp:PlaceHolder ID="phModalAlta" runat="server">
    <div class="modal-fondo" id="modalAltaDispositivo" role="dialog" aria-modal="true" aria-labelledby="altaDisTitulo" hidden>
        <div class="modal">
            <div class="modal-cabecera">
                <div>
                    <h2 id="altaDisTitulo" data-i18n="altaDispositivo.titulo">[[dispositivos_alta_de_dispositivo]]</h2>
                    <p class="subtitulo sin-margen" data-i18n="altaDispositivo.subtitulo">
                        [[dispositivos_se_suma_al_inventario_en_estado]]
                    </p>
                </div>
                <button type="button" class="modal-cerrar" data-cierra-modal aria-label="[[categorias_cerrar]]">
                    <svg width="18" height="18" aria-hidden="true"><use href="#i-cerrar" /></svg>
                </button>
            </div>
            <div class="modal-cuerpo">
                <div class="campo">
                    <label for="txtAltaSerie" data-i18n="altaDispositivo.serie">[[dispositivos_numero_de_serie]]</label>
                    <asp:TextBox ID="txtAltaSerie" runat="server" CssClass="entrada mono" MaxLength="30" ClientIDMode="Static" data-foco-inicial="si" />
                    <p class="ayuda">[[dispositivos_el_de_fabrica_figura_en_la]]</p>
                </div>
                <div class="fila-campos">
                    <div class="campo">
                        <label for="ddlAltaModelo" data-i18n="altaDispositivo.modelo">[[dispositivos_modelo]]</label>
                        <asp:DropDownList ID="ddlAltaModelo" runat="server" CssClass="entrada" ClientIDMode="Static" />
                    </div>
                    <div class="campo">
                        <label for="txtAltaFirmware" data-i18n="altaDispositivo.firmware">[[dispositivos_firmware]] <span class="texto-tenue">[[dispositivos_opcional]]</span></label>
                        <asp:TextBox ID="txtAltaFirmware" runat="server" CssClass="entrada" MaxLength="20" ClientIDMode="Static" />
                    </div>
                </div>
                <div class="campo mb-0">
                    <label for="txtAltaDriver">[[dispositivos_driver_requerido]] <span class="texto-tenue">[[dispositivos_opcional]]</span></label>
                    <asp:TextBox ID="txtAltaDriver" runat="server" CssClass="entrada" MaxLength="20" ClientIDMode="Static" />
                </div>
            </div>
            <div class="modal-pie">
                <button type="button" class="btn btn-secundario" data-cierra-modal data-i18n="comun.cancelar">[[categorias_cancelar]]</button>
                <asp:Button ID="btnCrear" runat="server" CssClass="btn btn-primario" Text="[[dispositivos_dar_de_alta]]" OnClick="btnCrear_Click" CausesValidation="false" />
            </div>
        </div>
    </div>
    </asp:PlaceHolder>

    <asp:PlaceHolder ID="phModalEditar" runat="server">
    <div class="modal-fondo" id="modalEditar" role="dialog" aria-modal="true" aria-labelledby="editarDisTitulo" hidden>
        <div class="modal">
            <div class="modal-cabecera">
                <div>
                    <h2 id="editarDisTitulo">[[dispositivos_editar_datos_del_dispositivo]]</h2>
                    <p class="subtitulo sin-margen">[[dispositivos_el_numero_de_serie_y_el]]</p>
                </div>
                <button type="button" class="modal-cerrar" data-cierra-modal aria-label="[[categorias_cerrar]]">
                    <svg width="18" height="18" aria-hidden="true"><use href="#i-cerrar" /></svg>
                </button>
            </div>
            <div class="modal-cuerpo">
                <div class="campo">
                    <label for="ddlEdModelo">[[dispositivos_modelo]]</label>
                    <asp:DropDownList ID="ddlEdModelo" runat="server" CssClass="entrada" ClientIDMode="Static" />
                </div>
                <div class="fila-campos">
                    <div class="campo mb-0">
                        <label for="txtEdFirmware">[[dispositivos_firmware]]</label>
                        <asp:TextBox ID="txtEdFirmware" runat="server" CssClass="entrada" MaxLength="20" ClientIDMode="Static" />
                    </div>
                    <div class="campo mb-0">
                        <label for="txtEdDriver">[[dispositivos_driver_requerido]]</label>
                        <asp:TextBox ID="txtEdDriver" runat="server" CssClass="entrada" MaxLength="20" ClientIDMode="Static" />
                    </div>
                </div>
            </div>
            <div class="modal-pie">
                <button type="button" class="btn btn-secundario" data-cierra-modal>[[categorias_cancelar]]</button>
                <asp:Button ID="btnGuardarEdicion" runat="server" CssClass="btn btn-primario" Text="[[comun_guardar_cambios]]" OnClick="btnGuardarEdicion_Click" CausesValidation="false" />
            </div>
        </div>
    </div>
    </asp:PlaceHolder>

    <asp:PlaceHolder ID="phModalDevolver" runat="server">
    <div class="modal-fondo" id="modalDevolver" role="dialog" aria-modal="true" aria-labelledby="devolverTitulo" hidden>
        <div class="modal">
            <div class="modal-cabecera">
                <div>
                    <h2 id="devolverTitulo">[[dispositivos_registrar_devolucion]]</h2>
                    <p class="subtitulo sin-margen">[[dispositivos_cierra_el_prestamo_con_la_fecha]]</p>
                </div>
                <button type="button" class="modal-cerrar" data-cierra-modal aria-label="[[categorias_cerrar]]">
                    <svg width="18" height="18" aria-hidden="true"><use href="#i-cerrar" /></svg>
                </button>
            </div>
            <div class="modal-cuerpo">
                <label class="casilla-simple">
                    <asp:CheckBox ID="chkRequiereMantenimiento" runat="server" ClientIDMode="Static" />
                    <span>[[dispositivos_vuelve_con_problemas_enviarlo_a_mantenim]]</span>
                </label>
                <p class="ayuda">[[dispositivos_si_no_lo_marcas_queda_disponible]]</p>
            </div>
            <div class="modal-pie">
                <button type="button" class="btn btn-secundario" data-cierra-modal>[[categorias_cancelar]]</button>
                <asp:Button ID="btnDevolver" runat="server" CssClass="btn btn-primario" Text="[[dispositivos_registrar_devolucion]]" OnClick="btnDevolver_Click" CausesValidation="false" />
            </div>
        </div>
    </div>
    </asp:PlaceHolder>

    <asp:PlaceHolder ID="phModalBaja" runat="server">
    <div class="modal-fondo" id="modalBaja" role="dialog" aria-modal="true" aria-labelledby="bajaTitulo" hidden>
        <div class="modal">
            <div class="modal-cabecera">
                <div>
                    <h2 id="bajaTitulo">[[dispositivos_dar_de_baja_el_dispositivo]]</h2>
                    <p class="subtitulo sin-margen">[[dispositivos_la_baja_es_definitiva_y_queda]]</p>
                </div>
                <button type="button" class="modal-cerrar" data-cierra-modal aria-label="[[categorias_cerrar]]">
                    <svg width="18" height="18" aria-hidden="true"><use href="#i-cerrar" /></svg>
                </button>
            </div>
            <div class="modal-cuerpo">
                <div class="aviso aviso-alerta">
                    <svg width="20" height="20" aria-hidden="true"><use href="#i-alerta" /></svg>
                    <p class="sin-margen">[[dispositivos_un_dispositivo_dado_de_baja_no]]</p>
                </div>
                <div class="campo mb-0">
                    <label for="txtBajaMotivo">[[dispositivos_motivo]] <span class="texto-tenue">[[dispositivos_obligatorio]]</span></label>
                    <asp:TextBox ID="txtBajaMotivo" runat="server" CssClass="entrada" MaxLength="300" ClientIDMode="Static" />
                </div>
            </div>
            <div class="modal-pie">
                <button type="button" class="btn btn-secundario" data-cierra-modal>[[categorias_cancelar]]</button>
                <asp:Button ID="btnBaja" runat="server" CssClass="btn btn-peligro" Text="[[dispositivos_dar_de_baja]]" OnClick="btnBaja_Click" CausesValidation="false" />
            </div>
        </div>
    </div>
    </asp:PlaceHolder>

</asp:Content>

<asp:Content ContentPlaceHolderID="scripts" runat="server">
    <script>
        (function () {
            "use strict";

            function porId(id) { return document.getElementById(id); }

            document.addEventListener("click", function (e) {
                var boton = e.target.closest ? e.target.closest("[data-dispositivo]") : null;
                if (!boton) return;

                var id = boton.getAttribute("data-dispositivo");
                var oculto = porId("hfDispositivo");
                if (oculto) oculto.value = id;

                if (boton.hasAttribute("data-asignar-actual")) {
                    var lista = porId("ddlAsigDispositivo");
                    if (lista) lista.value = id;
                }

                if (boton.hasAttribute("data-rellena-edicion")) {
                    var modelo = porId("ddlEdModelo"), firmware = porId("txtEdFirmware"), driver = porId("txtEdDriver");
                    if (modelo) modelo.value = boton.getAttribute("data-modelo");
                    if (firmware) firmware.value = boton.getAttribute("data-firmware") || "";
                    if (driver) driver.value = boton.getAttribute("data-driver") || "";
                }

                var destino = boton.getAttribute("data-envia");
                if (destino) {
                    var texto = boton.getAttribute("data-confirma");
                    var envio = porId(destino);
                    if (envio && (!texto || window.confirm(texto))) envio.click();
                }
            });

            document.addEventListener("keydown", function (e) {
                if (e.key !== "Enter" || !e.target || e.target.tagName !== "INPUT" || e.target.type !== "text") return;
                if (!e.target.closest || !e.target.closest("#modalModelos")) return;

                e.preventDefault();

                if (e.target.id === "txtNombreArchivo") {
                    var aceptar = porId("btnAceptarExport");
                    if (aceptar) aceptar.click();
                    return;
                }

                var fila = e.target.closest("tr");
                var accion = fila ? fila.querySelector("[data-guardar]") : porId("btnAgregarModelo");
                if (accion) accion.click();
            });

            document.addEventListener("click", function (e) {
                var boton = e.target.closest ? e.target.closest("#btnElegirXml") : null;
                if (!boton) return;

                var archivo = porId("fuModelos");
                if (archivo) archivo.click();
            });

            document.addEventListener("change", function (e) {
                if (!e.target || e.target.id !== "fuModelos" || !e.target.files || e.target.files.length === 0) return;

                var analizar = porId("btnAnalizarModelos");
                if (analizar) analizar.click();
            });

            // Exportar e importar modelos: seleccionar todo / nada y contador. Al aceptar la exportación se espera la descarga para volver a la lista.
            (function () {
                var SELECTORES = {
                    exportar: { casillas: ".grilla-exportar input[type=checkbox]", contador: "contadorExport" },
                    importar: { casillas: ".tabla-importacion input[type=checkbox]:not(:disabled)", contador: "contadorImport" }
                };

                function actualizar(grupo) {
                    var contador = porId(grupo.contador);
                    if (!contador) return;

                    var todas = document.querySelectorAll(grupo.casillas), marcadas = 0;
                    for (var i = 0; i < todas.length; i++) if (todas[i].checked) marcadas++;

                    // En exportar la lista va por hojas: se suman los marcados de las otras hojas y el total de modelos.
                    var fuera = parseInt(contador.getAttribute("data-fuera") || "0", 10);
                    var total = contador.hasAttribute("data-total") ? parseInt(contador.getAttribute("data-total"), 10) : todas.length;

                    var plantilla = contador.getAttribute("data-plantilla") || "{0} / {1}";
                    contador.textContent = plantilla.replace("{0}", marcadas + fuera).replace("{1}", total);
                }

                function marcarTodas(grupo, valor) {
                    var todas = document.querySelectorAll(grupo.casillas);
                    for (var i = 0; i < todas.length; i++) todas[i].checked = valor;
                    actualizar(grupo);
                }

                document.addEventListener("click", function (e) {
                    var objetivo = e.target.closest ? e.target.closest("button, input") : null;
                    if (!objetivo) return;

                    if (objetivo.id === "btnImpTodos") marcarTodas(SELECTORES.importar, true);
                    else if (objetivo.id === "btnImpNinguno") marcarTodas(SELECTORES.importar, false);
                    else if (objetivo.id === "btnAceptarExport") esperarDescarga();
                });

                document.addEventListener("change", function (e) {
                    if (!e.target || e.target.type !== "checkbox" || !e.target.closest) return;

                    if (e.target.closest(".grilla-exportar")) actualizar(SELECTORES.exportar);
                    else if (e.target.closest(".tabla-importacion")) actualizar(SELECTORES.importar);
                });

                // La descarga no recarga la pantalla: cuando el servidor deja su marca, se vuelve a la lista de modelos.
                function esperarDescarga() {
                    var intentos = 0;
                    var reloj = setInterval(function () {
                        intentos++;

                        if (document.cookie.indexOf("falke_descarga=1") >= 0) {
                            clearInterval(reloj);
                            document.cookie = "falke_descarga=; expires=Thu, 01 Jan 1970 00:00:00 GMT; path=/";
                            window.location.replace("Dispositivos.aspx?modelos=1");
                        }
                        else if (intentos > 200) clearInterval(reloj);
                    }, 300);
                }

                window.addEventListener("load", function () {
                    actualizar(SELECTORES.exportar);
                    actualizar(SELECTORES.importar);
                });
            })();

            // El aviso del modal de modelos es de la acción que acaba de pasar: al cerrar la ventana se oculta.
            (function () {
                var modal = porId("modalModelos");
                if (!modal || !window.MutationObserver) return;

                new MutationObserver(function () {
                    var aviso = porId("pnlAvisoModelos");
                    if (modal.hidden && aviso) aviso.hidden = true;
                }).observe(modal, { attributes: true, attributeFilter: ["hidden"] });
            })();

            window.addEventListener("load", function () {
                var abierto = document.querySelector(".fila-detalle .acordeon-panel.abierto");
                if (abierto && abierto.scrollIntoView) abierto.scrollIntoView({ block: "nearest" });
            });
        })();
    </script>
</asp:Content>
