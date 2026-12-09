<%@ Page Language="C#" MasterPageFile="~/App.master" AutoEventWireup="true" CodeFile="MiResena.aspx.cs" Inherits="GUI.MiResena" Title="[[app_mi_resena]]" %>

<asp:Content ContentPlaceHolderID="cabeza" runat="server">
    <style>

        .estado-resena
        {
            display: flex;
            align-items: center;
            gap: 10px;
            flex-wrap: wrap;
            margin-bottom: 16px;
        }

        .estrellas-fila
        {
            display: flex;
            align-items: center;
            gap: 16px;
            flex-wrap: wrap;
        }

        .estrellas
        {
            position: relative;
            width: 200px;
            height: 40px;
            flex: none;
            border-radius: var(--radio);
        }

        .estrellas:focus-within
        {
            outline: 2px solid var(--acento);
            outline-offset: 4px;
        }

        .estrellas-capa
        {
            position: absolute;
            top: 0;
            left: 0;
            height: 100%;
            display: flex;
            overflow: hidden;
            pointer-events: none;
        }

        .estrellas-capa svg
        {
            width: 40px;
            height: 40px;
            flex: none;
            fill: currentColor;
        }

        .estrellas-base
        {
            width: 100%;
            color: var(--borde-fuerte);
        }

        .estrellas-llenas
        {
            color: var(--marca-dorado);
            width: 0;
        }

        .estrellas-previa
        {
            color: var(--marca-dorado);
            opacity: .45;
            width: 0;
        }

        .estrellas
        {
            cursor: pointer;
            touch-action: pan-y;
            user-select: none;
            -webkit-user-select: none;
        }

        .estrellas input[type="range"]
        {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            margin: 0;
            padding: 0;
            opacity: 0;
            pointer-events: none;
            background: transparent;
            -webkit-appearance: none;
            appearance: none;
        }

        .estrellas input[type="range"]::-webkit-slider-runnable-track
        {
            height: 40px;
            background: transparent;
        }

        .estrellas input[type="range"]::-webkit-slider-thumb
        {
            -webkit-appearance: none;
            width: 0;
            height: 40px;
            border: 0;
        }

        .estrellas input[type="range"]::-moz-range-track
        {
            height: 40px;
            background: transparent;
        }

        .estrellas input[type="range"]::-moz-range-thumb
        {
            width: 0;
            height: 40px;
            border: 0;
        }

        .valor-estrellas
        {
            font-weight: 700;
            font-size: 1.05rem;
        }

        .contador-texto
        {
            text-align: right;
        }

        .vista-previa
        {
            padding: 14px 16px;
            border: 1px solid var(--borde);
            border-radius: var(--radio);
            background: var(--superficie-2);
        }

        .vista-previa.atenuada
        {
            opacity: .55;
        }

        .vista-previa .estrellas-mini
        {
            position: relative;
            width: 100px;
            height: 20px;
        }

        .vista-previa .estrellas-mini .estrellas-capa svg
        {
            width: 20px;
            height: 20px;
        }

        .vista-previa .vp-texto
        {
            margin: 10px 0;
            font-size: .92rem;
            overflow-wrap: anywhere;
            white-space: pre-line;
            display: -webkit-box;
            -webkit-box-orient: vertical;
            -webkit-line-clamp: 4;
            line-clamp: 4;
            overflow: hidden;
        }

        .tarjeta-resena
        {
            display: flex;
            flex-direction: column;
        }

        .campo-comentario
        {
            flex: 1;
            display: flex;
            flex-direction: column;
        }

        .campo-comentario textarea
        {
            flex: 1;
            min-height: 170px;
            resize: vertical;
        }

        .vista-previa .vp-texto.vacio
        {
            color: var(--texto-suave);
            font-style: italic;
        }

        .vista-previa .vp-autor
        {
            margin: 0;
            font-size: .82rem;
            font-weight: 600;
            color: var(--texto-suave);
        }

        .acciones-resena
        {
            display: flex;
            align-items: center;
            gap: 12px;
            flex-wrap: wrap;
            margin-top: 24px;
        }

    </style>
</asp:Content>

<asp:Content ContentPlaceHolderID="cuerpo" runat="server">

    <div class="pagina-cabecera">
        <div>
            <h1>[[app_mi_resena]]</h1>
            <p class="texto-suave sin-margen">[[resena_subtitulo]]</p>
        </div>
    </div>

    <asp:Panel ID="pnlAviso" runat="server" CssClass="aviso" Visible="false" role="status">
        <svg width="20" height="20" aria-hidden="true"><use href="#i-info" /></svg>
        <p class="sin-margen"><asp:Literal ID="litAviso" runat="server" /></p>
    </asp:Panel>

    <asp:PlaceHolder ID="phFormulario" runat="server">

        <div class="estado-resena">
            <asp:PlaceHolder ID="phPublicada" runat="server" Visible="false">
                <span class="badge badge-exito">[[resena_estado_publicada]]</span>
                <span class="texto-chico texto-suave"><asp:Literal ID="litUltimaActualizacion" runat="server" /></span>
            </asp:PlaceHolder>
            <asp:PlaceHolder ID="phSinPublicar" runat="server">
                <span class="badge badge-neutro">[[resena_estado_sin_etiqueta]]</span>
                <span class="texto-chico texto-suave">[[resena_estado_sin]]</span>
            </asp:PlaceHolder>
        </div>

        <div class="grid grid-2">

            <section class="tarjeta tarjeta-resena">
                <div class="tarjeta-cabecera">
                    <svg width="18" height="18" aria-hidden="true"><use href="#i-estrella" /></svg>
                    <span>[[resena_tarjeta_titulo]]</span>
                </div>

                <div class="campo">
                    <label for="rngPuntaje">[[resena_puntaje]]</label>
                    <div class="estrellas-fila">
                        <div class="estrellas" id="estrellasControl">
                            <div class="estrellas-capa estrellas-base" aria-hidden="true">
                                <svg viewBox="0 0 24 24"><path d="M12 3.2l2.7 5.6 6.1.8-4.5 4.2 1.1 6.1L12 17l-5.4 2.9 1.1-6.1L3.2 9.6l6.1-.8z" /></svg>
                                <svg viewBox="0 0 24 24"><path d="M12 3.2l2.7 5.6 6.1.8-4.5 4.2 1.1 6.1L12 17l-5.4 2.9 1.1-6.1L3.2 9.6l6.1-.8z" /></svg>
                                <svg viewBox="0 0 24 24"><path d="M12 3.2l2.7 5.6 6.1.8-4.5 4.2 1.1 6.1L12 17l-5.4 2.9 1.1-6.1L3.2 9.6l6.1-.8z" /></svg>
                                <svg viewBox="0 0 24 24"><path d="M12 3.2l2.7 5.6 6.1.8-4.5 4.2 1.1 6.1L12 17l-5.4 2.9 1.1-6.1L3.2 9.6l6.1-.8z" /></svg>
                                <svg viewBox="0 0 24 24"><path d="M12 3.2l2.7 5.6 6.1.8-4.5 4.2 1.1 6.1L12 17l-5.4 2.9 1.1-6.1L3.2 9.6l6.1-.8z" /></svg>
                            </div>
                            <div class="estrellas-capa estrellas-previa" id="estrellasPrevia" aria-hidden="true">
                                <svg viewBox="0 0 24 24"><path d="M12 3.2l2.7 5.6 6.1.8-4.5 4.2 1.1 6.1L12 17l-5.4 2.9 1.1-6.1L3.2 9.6l6.1-.8z" /></svg>
                                <svg viewBox="0 0 24 24"><path d="M12 3.2l2.7 5.6 6.1.8-4.5 4.2 1.1 6.1L12 17l-5.4 2.9 1.1-6.1L3.2 9.6l6.1-.8z" /></svg>
                                <svg viewBox="0 0 24 24"><path d="M12 3.2l2.7 5.6 6.1.8-4.5 4.2 1.1 6.1L12 17l-5.4 2.9 1.1-6.1L3.2 9.6l6.1-.8z" /></svg>
                                <svg viewBox="0 0 24 24"><path d="M12 3.2l2.7 5.6 6.1.8-4.5 4.2 1.1 6.1L12 17l-5.4 2.9 1.1-6.1L3.2 9.6l6.1-.8z" /></svg>
                                <svg viewBox="0 0 24 24"><path d="M12 3.2l2.7 5.6 6.1.8-4.5 4.2 1.1 6.1L12 17l-5.4 2.9 1.1-6.1L3.2 9.6l6.1-.8z" /></svg>
                            </div>
                            <div class="estrellas-capa estrellas-llenas" id="estrellasLlenas" aria-hidden="true">
                                <svg viewBox="0 0 24 24"><path d="M12 3.2l2.7 5.6 6.1.8-4.5 4.2 1.1 6.1L12 17l-5.4 2.9 1.1-6.1L3.2 9.6l6.1-.8z" /></svg>
                                <svg viewBox="0 0 24 24"><path d="M12 3.2l2.7 5.6 6.1.8-4.5 4.2 1.1 6.1L12 17l-5.4 2.9 1.1-6.1L3.2 9.6l6.1-.8z" /></svg>
                                <svg viewBox="0 0 24 24"><path d="M12 3.2l2.7 5.6 6.1.8-4.5 4.2 1.1 6.1L12 17l-5.4 2.9 1.1-6.1L3.2 9.6l6.1-.8z" /></svg>
                                <svg viewBox="0 0 24 24"><path d="M12 3.2l2.7 5.6 6.1.8-4.5 4.2 1.1 6.1L12 17l-5.4 2.9 1.1-6.1L3.2 9.6l6.1-.8z" /></svg>
                                <svg viewBox="0 0 24 24"><path d="M12 3.2l2.7 5.6 6.1.8-4.5 4.2 1.1 6.1L12 17l-5.4 2.9 1.1-6.1L3.2 9.6l6.1-.8z" /></svg>
                            </div>
                            <input type="range" id="rngPuntaje" runat="server" ClientIDMode="Static" min="0" max="5" step="0.5" value="0"
                                   aria-label="[[resena_puntaje_aria]]" aria-describedby="ayudaPuntaje" />
                        </div>
                        <span class="valor-estrellas" id="valorPuntaje" aria-hidden="true"></span>
                    </div>
                    <p class="ayuda" id="ayudaPuntaje">[[resena_puntaje_detalle]]</p>
                </div>

                <div class="campo campo-comentario">
                    <label for="txtResena">[[resena_texto]]</label>
                    <asp:TextBox ID="txtResena" runat="server" CssClass="entrada" TextMode="MultiLine" Rows="7" MaxLength="500" ClientIDMode="Static" />
                    <p class="ayuda sin-margen"><asp:Literal ID="litAyudaTexto" runat="server" /></p>
                    <p class="texto-chico texto-suave contador-texto sin-margen" id="contadorTexto"></p>
                </div>
            </section>

            <section class="tarjeta">
                <div class="tarjeta-cabecera">
                    <svg width="18" height="18" aria-hidden="true"><use href="#i-persona" /></svg>
                    <span>[[resena_datos_titulo]]</span>
                </div>

                <p class="texto-suave texto-chico">[[resena_datos_detalle]]</p>

                <label class="opcion">
                    <input type="checkbox" id="chkNombre" runat="server" ClientIDMode="Static" />
                    <span>
                        <span class="opcion-titulo">[[resena_mostrar_nombre]]</span>
                    </span>
                </label>

                <label class="opcion">
                    <input type="checkbox" id="chkEmpresa" runat="server" ClientIDMode="Static" />
                    <span>
                        <span class="opcion-titulo">[[resena_mostrar_empresa]]</span>
                    </span>
                </label>

                <h2 class="mt-24" style="font-size: 1rem;">[[resena_inicio_titulo]]</h2>

                <label class="opcion">
                    <input type="checkbox" id="chkInicio" runat="server" ClientIDMode="Static" />
                    <span>
                        <span class="opcion-titulo">[[resena_mostrar_inicio]]</span>
                    </span>
                </label>

                <h2 class="mt-24" style="font-size: 1rem;">[[resena_vista_previa_titulo]]</h2>

                <div class="vista-previa" id="vistaPrevia" runat="server" ClientIDMode="Static">
                    <div class="estrellas-mini" aria-hidden="true">
                        <div class="estrellas-capa estrellas-base">
                            <svg viewBox="0 0 24 24"><path d="M12 3.2l2.7 5.6 6.1.8-4.5 4.2 1.1 6.1L12 17l-5.4 2.9 1.1-6.1L3.2 9.6l6.1-.8z" /></svg>
                            <svg viewBox="0 0 24 24"><path d="M12 3.2l2.7 5.6 6.1.8-4.5 4.2 1.1 6.1L12 17l-5.4 2.9 1.1-6.1L3.2 9.6l6.1-.8z" /></svg>
                            <svg viewBox="0 0 24 24"><path d="M12 3.2l2.7 5.6 6.1.8-4.5 4.2 1.1 6.1L12 17l-5.4 2.9 1.1-6.1L3.2 9.6l6.1-.8z" /></svg>
                            <svg viewBox="0 0 24 24"><path d="M12 3.2l2.7 5.6 6.1.8-4.5 4.2 1.1 6.1L12 17l-5.4 2.9 1.1-6.1L3.2 9.6l6.1-.8z" /></svg>
                            <svg viewBox="0 0 24 24"><path d="M12 3.2l2.7 5.6 6.1.8-4.5 4.2 1.1 6.1L12 17l-5.4 2.9 1.1-6.1L3.2 9.6l6.1-.8z" /></svg>
                        </div>
                        <div class="estrellas-capa estrellas-llenas" id="vpLlenas">
                            <svg viewBox="0 0 24 24"><path d="M12 3.2l2.7 5.6 6.1.8-4.5 4.2 1.1 6.1L12 17l-5.4 2.9 1.1-6.1L3.2 9.6l6.1-.8z" /></svg>
                            <svg viewBox="0 0 24 24"><path d="M12 3.2l2.7 5.6 6.1.8-4.5 4.2 1.1 6.1L12 17l-5.4 2.9 1.1-6.1L3.2 9.6l6.1-.8z" /></svg>
                            <svg viewBox="0 0 24 24"><path d="M12 3.2l2.7 5.6 6.1.8-4.5 4.2 1.1 6.1L12 17l-5.4 2.9 1.1-6.1L3.2 9.6l6.1-.8z" /></svg>
                            <svg viewBox="0 0 24 24"><path d="M12 3.2l2.7 5.6 6.1.8-4.5 4.2 1.1 6.1L12 17l-5.4 2.9 1.1-6.1L3.2 9.6l6.1-.8z" /></svg>
                            <svg viewBox="0 0 24 24"><path d="M12 3.2l2.7 5.6 6.1.8-4.5 4.2 1.1 6.1L12 17l-5.4 2.9 1.1-6.1L3.2 9.6l6.1-.8z" /></svg>
                        </div>
                    </div>
                    <p class="vp-texto" id="vpTexto"></p>
                    <p class="vp-autor" id="vpAutor"></p>
                </div>
                <p class="ayuda mt-8 sin-margen" id="vpOculta" hidden>[[resena_vista_previa_oculta]]</p>
            </section>

        </div>

        <div class="acciones-resena">
            <asp:Button ID="btnGuardar" runat="server" CssClass="btn btn-primario" Text="[[resena_publicar]]" OnClick="btnGuardar_Click" CausesValidation="false" />
            <asp:PlaceHolder ID="phBorrar" runat="server" Visible="false">
                <button type="button" class="btn btn-peligro" data-abre-modal="modalBorrarResena">
                    <svg width="16" height="16" aria-hidden="true"><use href="#i-tacho" /></svg>
                    <span>[[resena_borrar]]</span>
                </button>
            </asp:PlaceHolder>
        </div>

        <div class="modal-fondo" id="modalBorrarResena" role="dialog" aria-modal="true" aria-labelledby="borrarResenaTitulo" hidden>
            <div class="modal">
                <div class="modal-cabecera">
                    <div>
                        <h2 id="borrarResenaTitulo">[[resena_borrar_titulo]]</h2>
                    </div>
                    <button type="button" class="modal-cerrar" data-cierra-modal aria-label="[[categorias_cerrar]]">
                        <svg width="18" height="18" aria-hidden="true"><use href="#i-cerrar" /></svg>
                    </button>
                </div>
                <div class="modal-cuerpo">
                    <div class="aviso aviso-peligro">
                        <svg width="20" height="20" aria-hidden="true"><use href="#i-alerta" /></svg>
                        <p class="sin-margen">[[resena_borrar_detalle]]</p>
                    </div>
                </div>
                <div class="modal-pie">
                    <button type="button" class="btn btn-secundario" data-cierra-modal>[[categorias_cancelar]]</button>
                    <asp:Button ID="btnBorrar" runat="server" CssClass="btn btn-peligro" Text="[[resena_borrar_confirmar]]" OnClick="btnBorrar_Click" CausesValidation="false" />
                </div>
            </div>
        </div>

    </asp:PlaceHolder>

    <script>
        (function () {
            var rango = document.getElementById("rngPuntaje");
            var llenas = document.getElementById("estrellasLlenas");
            var previa = document.getElementById("estrellasPrevia");
            var control = document.getElementById("estrellasControl");
            var valor = document.getElementById("valorPuntaje");
            var texto = document.getElementById("txtResena");
            var contador = document.getElementById("contadorTexto");
            var vista = document.getElementById("vistaPrevia");
            var vpLlenas = document.getElementById("vpLlenas");
            var vpTexto = document.getElementById("vpTexto");
            var vpAutor = document.getElementById("vpAutor");
            var vpOculta = document.getElementById("vpOculta");
            var chkNombre = document.getElementById("chkNombre");
            var chkEmpresa = document.getElementById("chkEmpresa");
            var chkInicio = document.getElementById("chkInicio");

            if (!rango) return;

            var cultura = "<%: GUI.IdiomaActual_GUI.Codigo %>";
            var plantillaValor = "[[js:resena_puntaje_valor]]";
            var plantillaContador = "[[js:resena_contador]]";
            var textoVacio = "[[js:resena_vista_previa_vacia]]";
            var textoAnonimo = "[[js:resena_anonimo]]";
            var maximo = 500;

            function formatear(numero) {
                try { return numero.toLocaleString(cultura, { minimumFractionDigits: 0, maximumFractionDigits: 1 }); }
                catch (e) { return String(numero); }
            }

            function valorDesde(evento) {
                var caja = control.getBoundingClientRect();
                var estrellas = (evento.clientX - caja.left) / caja.width * 5;

                estrellas = Math.min(5, Math.max(0, estrellas));

                return Math.ceil(estrellas * 2 - 1e-9) / 2;
            }

            function verPrevia(n) {
                var actual = parseFloat(rango.value);
                if (isNaN(actual)) actual = 0;

                // Lo ya elegido queda sólido; la diferencia (lo que se agregaría o se quitaría) se ve pálida.
                previa.style.width = (Math.max(n, actual) / 5 * 100) + "%";
                llenas.style.width = (Math.min(n, actual) / 5 * 100) + "%";
            }

            function ocultarPrevia() {
                previa.style.width = "0";
                pintarPuntaje();
            }

            function fijar(n) {
                rango.value = n;
                pintarPuntaje();
            }

            function pintarPuntaje() {
                var n = parseFloat(rango.value);
                if (isNaN(n)) n = 0;

                var etiqueta = plantillaValor.replace("{0}", formatear(n));

                llenas.style.width = (n / 5 * 100) + "%";
                valor.textContent = etiqueta;
                rango.setAttribute("aria-valuetext", etiqueta);

                pintarVista();
            }

            function pintarVista() {
                if (!vista) return;

                var n = parseFloat(rango.value);
                if (isNaN(n)) n = 0;

                var comentario = texto ? texto.value.trim() : "";
                var autor = [];

                if (chkNombre && chkNombre.checked && vista.getAttribute("data-nombre")) autor.push(vista.getAttribute("data-nombre"));
                if (chkEmpresa && chkEmpresa.checked && vista.getAttribute("data-empresa")) autor.push(vista.getAttribute("data-empresa"));

                vpLlenas.style.width = (n / 5 * 100) + "%";
                vpTexto.textContent = comentario.length > 0 ? comentario : textoVacio;
                vpTexto.className = comentario.length > 0 ? "vp-texto" : "vp-texto vacio";
                vpAutor.textContent = autor.length > 0 ? autor.join(" · ") : textoAnonimo;

                var visible = !chkInicio || chkInicio.checked;
                vista.className = visible ? "vista-previa" : "vista-previa atenuada";
                vpOculta.hidden = visible;
            }

            function pintarContador() {
                if (!texto || !contador) return;

                contador.textContent = plantillaContador.replace("{0}", texto.value.length).replace("{1}", maximo);
            }

            var presionado = false;

            control.addEventListener("pointermove", function (e) {
                var n = valorDesde(e);

                if (presionado) { fijar(n); }

                verPrevia(n);
            });

            control.addEventListener("pointerleave", function () {
                if (!presionado) ocultarPrevia();
            });

            control.addEventListener("pointerdown", function (e) {
                presionado = true;
                try { control.setPointerCapture(e.pointerId); } catch (x) { }
                fijar(valorDesde(e));
                rango.focus();
                e.preventDefault();
            });

            control.addEventListener("pointerup", function (e) {
                presionado = false;
                try { control.releasePointerCapture(e.pointerId); } catch (x) { }
                fijar(valorDesde(e));
                ocultarPrevia();
            });

            control.addEventListener("pointercancel", function () {
                presionado = false;
                ocultarPrevia();
            });

            rango.addEventListener("input", pintarPuntaje);
            rango.addEventListener("change", pintarPuntaje);

            if (texto) {
                texto.setAttribute("maxlength", maximo);
                texto.addEventListener("input", pintarContador);
                texto.addEventListener("input", pintarVista);
            }

            [chkNombre, chkEmpresa, chkInicio].forEach(function (c) { if (c) c.addEventListener("change", pintarVista); });

            pintarPuntaje();
            pintarContador();
        })();
    </script>

</asp:Content>
