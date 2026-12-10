<%@ Page Language="C#" MasterPageFile="~/App.master" AutoEventWireup="true" CodeFile="ManualDeUso.aspx.cs" Inherits="GUI.ManualDeUso" Title="[[manual_titulo]]" %>

<asp:Content ContentPlaceHolderID="cuerpo" runat="server">

    <div class="manual">

        <header class="manual-cabecera">
            <h1>[[manual_titulo]]</h1>
            <p>[[manual_bajada]]</p>

            <div class="manual-buscador campo-buscar">
                <label class="solo-lectores" for="manualBuscar">[[manual_buscar_etiqueta]]</label>
                <svg width="18" height="18" aria-hidden="true"><use href="#i-buscar" /></svg>
                <input type="search" class="entrada" id="manualBuscar" placeholder="[[manual_buscar_placeholder]]" />
            </div>

            <div class="chips" data-unico>
                <button type="button" class="chip" aria-pressed="true" data-filtro="todas">[[manual_todas]]</button>
<% if (VerSeccion("inicio")) { %>
                <button type="button" class="chip" aria-pressed="false" data-filtro="inicio">[[manual_sec_inicio]]</button>
<% } %>
<% if (VerSeccion("grabar")) { %>
                <button type="button" class="chip" aria-pressed="false" data-filtro="grabar">[[manual_sec_grabar]]</button>
<% } %>
<% if (VerSeccion("equipo")) { %>
                <button type="button" class="chip" aria-pressed="false" data-filtro="equipo">[[manual_sec_equipo]]</button>
<% } %>
<% if (VerSeccion("cuenta")) { %>
                <button type="button" class="chip" aria-pressed="false" data-filtro="cuenta">[[manual_sec_cuenta]]</button>
<% } %>
<% if (VerSeccion("sistema")) { %>
                <button type="button" class="chip" aria-pressed="false" data-filtro="sistema">[[manual_sec_sistema]]</button>
<% } %>
<% if (VerSeccion("faq")) { %>
                <button type="button" class="chip" aria-pressed="false" data-filtro="faq">[[manual_sec_faq]]</button>
<% } %>
            </div>
        </header>

<% if (VerSeccion("inicio")) { %>
        <section class="manual-grupo" data-grupo="inicio">
            <h2>[[manual_sec_inicio]]</h2>

            <div class="acordeon">

<% if (Ver("queesfalke")) { %>
                <div class="acordeon-item">
                    <h3 class="sin-margen">
                        <button type="button" class="acordeon-boton" aria-expanded="false" aria-controls="m-queesfalke">
                            <span>[[manual_queesfalke_t]]</span>
                            <svg class="signo" width="18" height="18" aria-hidden="true"><use href="#i-flecha-abajo" /></svg>
                        </button>
                    </h3>
                    <div class="acordeon-panel" id="m-queesfalke">
                        <div class="ayuda-texto"><%= GUI.AyudaRapida_GUI.Html(GUI.IdiomaActual_GUI.Texto("manual_queesfalke_c")) %></div>
                    </div>
                </div>
<% } %>

<% if (Ver("primerospasos")) { %>
                <div class="acordeon-item">
                    <h3 class="sin-margen">
                        <button type="button" class="acordeon-boton" aria-expanded="false" aria-controls="m-primerospasos">
                            <span>[[manual_primerospasos_t]]</span>
                            <svg class="signo" width="18" height="18" aria-hidden="true"><use href="#i-flecha-abajo" /></svg>
                        </button>
                    </h3>
                    <div class="acordeon-panel" id="m-primerospasos">
                        <div class="ayuda-texto"><%= GUI.AyudaRapida_GUI.Html(GUI.IdiomaActual_GUI.Texto("manual_primerospasos_c")) %></div>
                    </div>
                </div>
<% } %>

<% if (Ver("menu")) { %>
                <div class="acordeon-item">
                    <h3 class="sin-margen">
                        <button type="button" class="acordeon-boton" aria-expanded="false" aria-controls="m-menu">
                            <span>[[manual_menu_t]]</span>
                            <svg class="signo" width="18" height="18" aria-hidden="true"><use href="#i-flecha-abajo" /></svg>
                        </button>
                    </h3>
                    <div class="acordeon-panel" id="m-menu">
                        <div class="ayuda-texto"><%= GUI.AyudaRapida_GUI.Html(GUI.IdiomaActual_GUI.Texto("manual_menu_c")) %></div>
                    </div>
                </div>
<% } %>

<% if (Ver("roles")) { %>
                <div class="acordeon-item">
                    <h3 class="sin-margen">
                        <button type="button" class="acordeon-boton" aria-expanded="false" aria-controls="m-roles">
                            <span>[[manual_roles_t]]</span>
                            <svg class="signo" width="18" height="18" aria-hidden="true"><use href="#i-flecha-abajo" /></svg>
                        </button>
                    </h3>
                    <div class="acordeon-panel" id="m-roles">
                        <div class="ayuda-texto"><%= GUI.AyudaRapida_GUI.Html(GUI.IdiomaActual_GUI.Texto("manual_roles_c")) %></div>
                    </div>
                </div>
<% } %>

            </div>
        </section>
<% } %>

<% if (VerSeccion("grabar")) { %>
        <section class="manual-grupo" data-grupo="grabar">
            <h2>[[manual_sec_grabar]]</h2>

            <div class="acordeon">

<% if (Ver("instalar")) { %>
                <div class="acordeon-item">
                    <h3 class="sin-margen">
                        <button type="button" class="acordeon-boton" aria-expanded="false" aria-controls="m-instalar">
                            <span>[[manual_instalar_t]]</span>
                            <svg class="signo" width="18" height="18" aria-hidden="true"><use href="#i-flecha-abajo" /></svg>
                        </button>
                    </h3>
                    <div class="acordeon-panel" id="m-instalar">
                        <div class="ayuda-texto"><%= GUI.AyudaRapida_GUI.Html(GUI.IdiomaActual_GUI.Texto("manual_instalar_c")) %></div>
                    </div>
                </div>
<% } %>

<% if (Ver("calibrar")) { %>
                <div class="acordeon-item">
                    <h3 class="sin-margen">
                        <button type="button" class="acordeon-boton" aria-expanded="false" aria-controls="m-calibrar">
                            <span>[[manual_calibrar_t]]</span>
                            <svg class="signo" width="18" height="18" aria-hidden="true"><use href="#i-flecha-abajo" /></svg>
                        </button>
                    </h3>
                    <div class="acordeon-panel" id="m-calibrar">
                        <div class="ayuda-texto"><%= GUI.AyudaRapida_GUI.Html(GUI.IdiomaActual_GUI.Texto("manual_calibrar_c")) %></div>
                    </div>
                </div>
<% } %>

<% if (Ver("grabar")) { %>
                <div class="acordeon-item">
                    <h3 class="sin-margen">
                        <button type="button" class="acordeon-boton" aria-expanded="false" aria-controls="m-grabar">
                            <span>[[manual_grabar_t]]</span>
                            <svg class="signo" width="18" height="18" aria-hidden="true"><use href="#i-flecha-abajo" /></svg>
                        </button>
                    </h3>
                    <div class="acordeon-panel" id="m-grabar">
                        <div class="ayuda-texto"><%= GUI.AyudaRapida_GUI.Html(GUI.IdiomaActual_GUI.Texto("manual_grabar_c")) %></div>
                    </div>
                </div>
<% } %>

<% if (Ver("categorias")) { %>
                <div class="acordeon-item">
                    <h3 class="sin-margen">
                        <button type="button" class="acordeon-boton" aria-expanded="false" aria-controls="m-categorias">
                            <span>[[manual_categorias_t]]</span>
                            <svg class="signo" width="18" height="18" aria-hidden="true"><use href="#i-flecha-abajo" /></svg>
                        </button>
                    </h3>
                    <div class="acordeon-panel" id="m-categorias">
                        <div class="ayuda-texto"><%= GUI.AyudaRapida_GUI.Html(GUI.IdiomaActual_GUI.Texto("manual_categorias_c")) %></div>
                    </div>
                </div>
<% } %>

<% if (Ver("analizar")) { %>
                <div class="acordeon-item">
                    <h3 class="sin-margen">
                        <button type="button" class="acordeon-boton" aria-expanded="false" aria-controls="m-analizar">
                            <span>[[manual_analizar_t]]</span>
                            <svg class="signo" width="18" height="18" aria-hidden="true"><use href="#i-flecha-abajo" /></svg>
                        </button>
                    </h3>
                    <div class="acordeon-panel" id="m-analizar">
                        <div class="ayuda-texto"><%= GUI.AyudaRapida_GUI.Html(GUI.IdiomaActual_GUI.Texto("manual_analizar_c")) %></div>
                    </div>
                </div>
<% } %>

<% if (Ver("multiple")) { %>
                <div class="acordeon-item">
                    <h3 class="sin-margen">
                        <button type="button" class="acordeon-boton" aria-expanded="false" aria-controls="m-multiple">
                            <span>[[manual_multiple_t]]</span>
                            <svg class="signo" width="18" height="18" aria-hidden="true"><use href="#i-flecha-abajo" /></svg>
                        </button>
                    </h3>
                    <div class="acordeon-panel" id="m-multiple">
                        <div class="ayuda-texto"><%= GUI.AyudaRapida_GUI.Html(GUI.IdiomaActual_GUI.Texto("manual_multiple_c")) %></div>
                    </div>
                </div>
<% } %>

            </div>
        </section>
<% } %>

<% if (VerSeccion("equipo")) { %>
        <section class="manual-grupo" data-grupo="equipo">
            <h2>[[manual_sec_equipo]]</h2>

            <div class="acordeon">

<% if (Ver("usuarios")) { %>
                <div class="acordeon-item">
                    <h3 class="sin-margen">
                        <button type="button" class="acordeon-boton" aria-expanded="false" aria-controls="m-usuarios">
                            <span>[[manual_usuarios_t]]</span>
                            <svg class="signo" width="18" height="18" aria-hidden="true"><use href="#i-flecha-abajo" /></svg>
                        </button>
                    </h3>
                    <div class="acordeon-panel" id="m-usuarios">
                        <div class="ayuda-texto"><%= GUI.AyudaRapida_GUI.Html(GUI.IdiomaActual_GUI.Texto("manual_usuarios_c")) %></div>
                    </div>
                </div>
<% } %>

<% if (Ver("empresa")) { %>
                <div class="acordeon-item">
                    <h3 class="sin-margen">
                        <button type="button" class="acordeon-boton" aria-expanded="false" aria-controls="m-empresa">
                            <span>[[manual_empresa_t]]</span>
                            <svg class="signo" width="18" height="18" aria-hidden="true"><use href="#i-flecha-abajo" /></svg>
                        </button>
                    </h3>
                    <div class="acordeon-panel" id="m-empresa">
                        <div class="ayuda-texto"><%= GUI.AyudaRapida_GUI.Html(GUI.IdiomaActual_GUI.Texto("manual_empresa_c")) %></div>
                    </div>
                </div>
<% } %>

<% if (Ver("dispositivos")) { %>
                <div class="acordeon-item">
                    <h3 class="sin-margen">
                        <button type="button" class="acordeon-boton" aria-expanded="false" aria-controls="m-dispositivos">
                            <span>[[manual_dispositivos_t]]</span>
                            <svg class="signo" width="18" height="18" aria-hidden="true"><use href="#i-flecha-abajo" /></svg>
                        </button>
                    </h3>
                    <div class="acordeon-panel" id="m-dispositivos">
                        <div class="ayuda-texto"><%= GUI.AyudaRapida_GUI.Html(GUI.IdiomaActual_GUI.Texto("manual_dispositivos_c")) %></div>
                    </div>
                </div>
<% } %>

            </div>
        </section>
<% } %>

<% if (VerSeccion("cuenta")) { %>
        <section class="manual-grupo" data-grupo="cuenta">
            <h2>[[manual_sec_cuenta]]</h2>

            <div class="acordeon">

<% if (Ver("perfil")) { %>
                <div class="acordeon-item">
                    <h3 class="sin-margen">
                        <button type="button" class="acordeon-boton" aria-expanded="false" aria-controls="m-perfil">
                            <span>[[manual_perfil_t]]</span>
                            <svg class="signo" width="18" height="18" aria-hidden="true"><use href="#i-flecha-abajo" /></svg>
                        </button>
                    </h3>
                    <div class="acordeon-panel" id="m-perfil">
                        <div class="ayuda-texto"><%= GUI.AyudaRapida_GUI.Html(GUI.IdiomaActual_GUI.Texto("manual_perfil_c")) %></div>
                    </div>
                </div>
<% } %>

<% if (Ver("clave")) { %>
                <div class="acordeon-item">
                    <h3 class="sin-margen">
                        <button type="button" class="acordeon-boton" aria-expanded="false" aria-controls="m-clave">
                            <span>[[manual_clave_t]]</span>
                            <svg class="signo" width="18" height="18" aria-hidden="true"><use href="#i-flecha-abajo" /></svg>
                        </button>
                    </h3>
                    <div class="acordeon-panel" id="m-clave">
                        <div class="ayuda-texto"><%= GUI.AyudaRapida_GUI.Html(GUI.IdiomaActual_GUI.Texto("manual_clave_c")) %></div>
                    </div>
                </div>
<% } %>

<% if (Ver("resena")) { %>
                <div class="acordeon-item">
                    <h3 class="sin-margen">
                        <button type="button" class="acordeon-boton" aria-expanded="false" aria-controls="m-resena">
                            <span>[[manual_resena_t]]</span>
                            <svg class="signo" width="18" height="18" aria-hidden="true"><use href="#i-flecha-abajo" /></svg>
                        </button>
                    </h3>
                    <div class="acordeon-panel" id="m-resena">
                        <div class="ayuda-texto"><%= GUI.AyudaRapida_GUI.Html(GUI.IdiomaActual_GUI.Texto("manual_resena_c")) %></div>
                    </div>
                </div>
<% } %>

<% if (Ver("acceso")) { %>
                <div class="acordeon-item">
                    <h3 class="sin-margen">
                        <button type="button" class="acordeon-boton" aria-expanded="false" aria-controls="m-acceso">
                            <span>[[manual_acceso_t]]</span>
                            <svg class="signo" width="18" height="18" aria-hidden="true"><use href="#i-flecha-abajo" /></svg>
                        </button>
                    </h3>
                    <div class="acordeon-panel" id="m-acceso">
                        <div class="ayuda-texto"><%= GUI.AyudaRapida_GUI.Html(GUI.IdiomaActual_GUI.Texto("manual_acceso_c")) %></div>
                    </div>
                </div>
<% } %>

            </div>
        </section>
<% } %>

<% if (VerSeccion("sistema")) { %>
        <section class="manual-grupo" data-grupo="sistema">
            <h2>[[manual_sec_sistema]]</h2>

            <div class="acordeon">

<% if (Ver("bitacora")) { %>
                <div class="acordeon-item">
                    <h3 class="sin-margen">
                        <button type="button" class="acordeon-boton" aria-expanded="false" aria-controls="m-bitacora">
                            <span>[[manual_bitacora_t]]</span>
                            <svg class="signo" width="18" height="18" aria-hidden="true"><use href="#i-flecha-abajo" /></svg>
                        </button>
                    </h3>
                    <div class="acordeon-panel" id="m-bitacora">
                        <div class="ayuda-texto"><%= GUI.AyudaRapida_GUI.Html(GUI.IdiomaActual_GUI.Texto("manual_bitacora_c")) %></div>
                    </div>
                </div>
<% } %>

<% if (Ver("integridad")) { %>
                <div class="acordeon-item">
                    <h3 class="sin-margen">
                        <button type="button" class="acordeon-boton" aria-expanded="false" aria-controls="m-integridad">
                            <span>[[manual_integridad_t]]</span>
                            <svg class="signo" width="18" height="18" aria-hidden="true"><use href="#i-flecha-abajo" /></svg>
                        </button>
                    </h3>
                    <div class="acordeon-panel" id="m-integridad">
                        <div class="ayuda-texto"><%= GUI.AyudaRapida_GUI.Html(GUI.IdiomaActual_GUI.Texto("manual_integridad_c")) %></div>
                    </div>
                </div>
<% } %>

<% if (Ver("rolesperm")) { %>
                <div class="acordeon-item">
                    <h3 class="sin-margen">
                        <button type="button" class="acordeon-boton" aria-expanded="false" aria-controls="m-rolesperm">
                            <span>[[manual_rolesperm_t]]</span>
                            <svg class="signo" width="18" height="18" aria-hidden="true"><use href="#i-flecha-abajo" /></svg>
                        </button>
                    </h3>
                    <div class="acordeon-panel" id="m-rolesperm">
                        <div class="ayuda-texto"><%= GUI.AyudaRapida_GUI.Html(GUI.IdiomaActual_GUI.Texto("manual_rolesperm_c")) %></div>
                    </div>
                </div>
<% } %>

<% if (Ver("respaldos")) { %>
                <div class="acordeon-item">
                    <h3 class="sin-margen">
                        <button type="button" class="acordeon-boton" aria-expanded="false" aria-controls="m-respaldos">
                            <span>[[manual_respaldos_t]]</span>
                            <svg class="signo" width="18" height="18" aria-hidden="true"><use href="#i-flecha-abajo" /></svg>
                        </button>
                    </h3>
                    <div class="acordeon-panel" id="m-respaldos">
                        <div class="ayuda-texto"><%= GUI.AyudaRapida_GUI.Html(GUI.IdiomaActual_GUI.Texto("manual_respaldos_c")) %></div>
                    </div>
                </div>
<% } %>

<% if (Ver("idiomas")) { %>
                <div class="acordeon-item">
                    <h3 class="sin-margen">
                        <button type="button" class="acordeon-boton" aria-expanded="false" aria-controls="m-idiomas">
                            <span>[[manual_idiomas_t]]</span>
                            <svg class="signo" width="18" height="18" aria-hidden="true"><use href="#i-flecha-abajo" /></svg>
                        </button>
                    </h3>
                    <div class="acordeon-panel" id="m-idiomas">
                        <div class="ayuda-texto"><%= GUI.AyudaRapida_GUI.Html(GUI.IdiomaActual_GUI.Texto("manual_idiomas_c")) %></div>
                    </div>
                </div>
<% } %>

<% if (Ver("empresas")) { %>
                <div class="acordeon-item">
                    <h3 class="sin-margen">
                        <button type="button" class="acordeon-boton" aria-expanded="false" aria-controls="m-empresas">
                            <span>[[manual_empresas_t]]</span>
                            <svg class="signo" width="18" height="18" aria-hidden="true"><use href="#i-flecha-abajo" /></svg>
                        </button>
                    </h3>
                    <div class="acordeon-panel" id="m-empresas">
                        <div class="ayuda-texto"><%= GUI.AyudaRapida_GUI.Html(GUI.IdiomaActual_GUI.Texto("manual_empresas_c")) %></div>
                    </div>
                </div>
<% } %>

            </div>
        </section>
<% } %>

<% if (VerSeccion("faq")) { %>
        <section class="manual-grupo" data-grupo="faq">
            <h2>[[manual_sec_faq]]</h2>

            <div class="acordeon">

<% if (Ver("fmenu")) { %>
                <div class="acordeon-item">
                    <h3 class="sin-margen">
                        <button type="button" class="acordeon-boton" aria-expanded="false" aria-controls="m-fmenu">
                            <span>[[manual_fmenu_t]]</span>
                            <svg class="signo" width="18" height="18" aria-hidden="true"><use href="#i-flecha-abajo" /></svg>
                        </button>
                    </h3>
                    <div class="acordeon-panel" id="m-fmenu">
                        <div class="ayuda-texto"><%= GUI.AyudaRapida_GUI.Html(GUI.IdiomaActual_GUI.Texto("manual_fmenu_c")) %></div>
                    </div>
                </div>
<% } %>

<% if (Ver("fagente")) { %>
                <div class="acordeon-item">
                    <h3 class="sin-margen">
                        <button type="button" class="acordeon-boton" aria-expanded="false" aria-controls="m-fagente">
                            <span>[[manual_fagente_t]]</span>
                            <svg class="signo" width="18" height="18" aria-hidden="true"><use href="#i-flecha-abajo" /></svg>
                        </button>
                    </h3>
                    <div class="acordeon-panel" id="m-fagente">
                        <div class="ayuda-texto"><%= GUI.AyudaRapida_GUI.Html(GUI.IdiomaActual_GUI.Texto("manual_fagente_c")) %></div>
                    </div>
                </div>
<% } %>

<% if (Ver("fpunto")) { %>
                <div class="acordeon-item">
                    <h3 class="sin-margen">
                        <button type="button" class="acordeon-boton" aria-expanded="false" aria-controls="m-fpunto">
                            <span>[[manual_fpunto_t]]</span>
                            <svg class="signo" width="18" height="18" aria-hidden="true"><use href="#i-flecha-abajo" /></svg>
                        </button>
                    </h3>
                    <div class="acordeon-panel" id="m-fpunto">
                        <div class="ayuda-texto"><%= GUI.AyudaRapida_GUI.Html(GUI.IdiomaActual_GUI.Texto("manual_fpunto_c")) %></div>
                    </div>
                </div>
<% } %>

<% if (Ver("fcorreo")) { %>
                <div class="acordeon-item">
                    <h3 class="sin-margen">
                        <button type="button" class="acordeon-boton" aria-expanded="false" aria-controls="m-fcorreo">
                            <span>[[manual_fcorreo_t]]</span>
                            <svg class="signo" width="18" height="18" aria-hidden="true"><use href="#i-flecha-abajo" /></svg>
                        </button>
                    </h3>
                    <div class="acordeon-panel" id="m-fcorreo">
                        <div class="ayuda-texto"><%= GUI.AyudaRapida_GUI.Html(GUI.IdiomaActual_GUI.Texto("manual_fcorreo_c")) %></div>
                    </div>
                </div>
<% } %>

<% if (Ver("folvide")) { %>
                <div class="acordeon-item">
                    <h3 class="sin-margen">
                        <button type="button" class="acordeon-boton" aria-expanded="false" aria-controls="m-folvide">
                            <span>[[manual_folvide_t]]</span>
                            <svg class="signo" width="18" height="18" aria-hidden="true"><use href="#i-flecha-abajo" /></svg>
                        </button>
                    </h3>
                    <div class="acordeon-panel" id="m-folvide">
                        <div class="ayuda-texto"><%= GUI.AyudaRapida_GUI.Html(GUI.IdiomaActual_GUI.Texto("manual_folvide_c")) %></div>
                    </div>
                </div>
<% } %>

<% if (Ver("fbloqueada")) { %>
                <div class="acordeon-item">
                    <h3 class="sin-margen">
                        <button type="button" class="acordeon-boton" aria-expanded="false" aria-controls="m-fbloqueada">
                            <span>[[manual_fbloqueada_t]]</span>
                            <svg class="signo" width="18" height="18" aria-hidden="true"><use href="#i-flecha-abajo" /></svg>
                        </button>
                    </h3>
                    <div class="acordeon-panel" id="m-fbloqueada">
                        <div class="ayuda-texto"><%= GUI.AyudaRapida_GUI.Html(GUI.IdiomaActual_GUI.Texto("manual_fbloqueada_c")) %></div>
                    </div>
                </div>
<% } %>

<% if (Ver("fcategoria")) { %>
                <div class="acordeon-item">
                    <h3 class="sin-margen">
                        <button type="button" class="acordeon-boton" aria-expanded="false" aria-controls="m-fcategoria">
                            <span>[[manual_fcategoria_t]]</span>
                            <svg class="signo" width="18" height="18" aria-hidden="true"><use href="#i-flecha-abajo" /></svg>
                        </button>
                    </h3>
                    <div class="acordeon-panel" id="m-fcategoria">
                        <div class="ayuda-texto"><%= GUI.AyudaRapida_GUI.Html(GUI.IdiomaActual_GUI.Texto("manual_fcategoria_c")) %></div>
                    </div>
                </div>
<% } %>

<% if (Ver("fintegridad")) { %>
                <div class="acordeon-item">
                    <h3 class="sin-margen">
                        <button type="button" class="acordeon-boton" aria-expanded="false" aria-controls="m-fintegridad">
                            <span>[[manual_fintegridad_t]]</span>
                            <svg class="signo" width="18" height="18" aria-hidden="true"><use href="#i-flecha-abajo" /></svg>
                        </button>
                    </h3>
                    <div class="acordeon-panel" id="m-fintegridad">
                        <div class="ayuda-texto"><%= GUI.AyudaRapida_GUI.Html(GUI.IdiomaActual_GUI.Texto("manual_fintegridad_c")) %></div>
                    </div>
                </div>
<% } %>

            </div>
        </section>
<% } %>

        <p id="manualVacio" class="manual-pie" hidden>[[manual_sin_resultados]]</p>

        <p class="manual-pie texto-chico">[[manual_pie]]</p>

    </div>

</asp:Content>

<asp:Content ContentPlaceHolderID="scripts" runat="server">
    <script>
        (function () {
            "use strict";

            var buscador = document.getElementById("manualBuscar");
            var vacio = document.getElementById("manualVacio");
            var chips = document.querySelectorAll("[data-filtro]");
            var grupos = document.querySelectorAll(".manual-grupo");
            var seccionActiva = "todas";

            function normalizar(texto) {
                return texto.toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "");
            }

            function filtrar() {
                var texto = normalizar(buscador.value.trim());
                var visibles = 0;

                for (var g = 0; g < grupos.length; g++) {
                    var grupo = grupos[g];
                    var coincideSeccion = seccionActiva === "todas" || grupo.getAttribute("data-grupo") === seccionActiva;
                    var items = grupo.querySelectorAll(".acordeon-item");
                    var visiblesEnGrupo = 0;

                    for (var i = 0; i < items.length; i++) {
                        var coincideTexto = texto === "" || normalizar(items[i].textContent).indexOf(texto) !== -1;
                        var mostrar = coincideSeccion && coincideTexto;

                        items[i].hidden = !mostrar;

                        if (mostrar) visiblesEnGrupo++;
                    }

                    grupo.hidden = visiblesEnGrupo === 0;
                    visibles += visiblesEnGrupo;
                }

                vacio.hidden = visibles > 0;
            }

            for (var i = 0; i < chips.length; i++) {
                chips[i].addEventListener("click", function () {
                    seccionActiva = this.getAttribute("data-filtro");
                    filtrar();
                });
            }

            buscador.addEventListener("input", filtrar);
        })();
    </script>
</asp:Content>
