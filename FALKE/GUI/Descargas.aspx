<%@ Page Language="C#" MasterPageFile="~/App.master" AutoEventWireup="true" CodeFile="Descargas.aspx.cs" Inherits="GUI.Descargas" Title="[[descargas_titulo]]" %>

<asp:Content ContentPlaceHolderID="cabeza" runat="server">
    <style>

        .descarga-escena
        {
            position: relative;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            gap: 20px;
            min-height: calc(100vh - var(--alto-topbar) - 56px);
        }

        .descarga-escena > .aviso
        {
            width: 100%;
            max-width: 640px;
            margin: 0;
        }

        .descarga-tarjeta
        {
            width: 100%;
            max-width: 640px;
            margin: 0;
            padding: 36px 32px;
            text-align: center;
            border: 1px solid var(--borde);
            border-radius: var(--radio-lg);
            background: var(--superficie);
        }

        .descarga-icono
        {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 56px;
            height: 56px;
            margin-bottom: 14px;
            border-radius: var(--radio-full);
            background: var(--marca-dorado);
            color: var(--marca-azul);
        }

        .descarga-tarjeta h1
        {
            margin: 0 0 8px;
            font-size: 1.5rem;
        }

        .descarga-boton
        {
            margin-top: 22px;
        }

        .descarga-pasos
        {
            margin-top: 28px;
            padding-top: 22px;
            border-top: 1px solid var(--borde);
            text-align: left;
        }

        .descarga-pasos[hidden]
        {
            display: none;
        }

        .descarga-pasos h2
        {
            margin: 0 0 10px;
            font-size: 1.05rem;
        }

        .descarga-pasos ol
        {
            margin: 0;
            padding-left: 20px;
        }

        .descarga-pasos li
        {
            margin-bottom: 6px;
        }

        .descarga-estado
        {
            margin: 16px 0 0;
            text-align: left;
        }

        .descarga-admin
        {
            text-align: left;
        }

        .descarga-admin h2
        {
            margin: 0 0 8px;
            font-size: 1.15rem;
        }

        .descarga-subtitulo
        {
            margin: 18px 0 6px;
            font-size: 1rem;
        }

        .descarga-datos
        {
            display: grid;
            grid-template-columns: max-content 1fr;
            gap: 4px 16px;
            margin: 0 0 18px;
        }

        .descarga-datos dt
        {
            opacity: .7;
        }

        .descarga-datos dd
        {
            margin: 0;
            word-break: break-all;
        }
    </style>
</asp:Content>

<asp:Content ContentPlaceHolderID="cuerpo" runat="server">

    <div class="descarga-escena">

    <asp:Panel ID="pnlAviso" runat="server" CssClass="aviso" Visible="false" role="status">
        <svg width="20" height="20" aria-hidden="true"><use href="#i-info" /></svg>
        <p class="sin-margen"><asp:Literal ID="litAviso" runat="server" /></p>
    </asp:Panel>

    <div class="descarga-tarjeta">
        <span class="descarga-icono"><svg width="28" height="28" aria-hidden="true"><use href="#i-descarga" /></svg></span>
        <h1>[[descargas_bienvenida_titulo]]</h1>
        <p class="sin-margen">[[descargas_bienvenida_mensaje]]</p>
        <p class="texto-suave sin-margen mt-8"><asp:Literal ID="litIncluye" runat="server" /></p>
        <p class="texto-suave sin-margen">[[descargas_requisitos]]</p>

        <asp:PlaceHolder ID="phVerificado" runat="server" Visible="false">
            <button type="button" id="btnDescargaVerificada" class="btn btn-primario btn-grande descarga-boton">
                <svg width="18" height="18" aria-hidden="true"><use href="#i-descarga" /></svg>
                <span>[[descargas_descargar_todo]]</span>
            </button>
            <div id="descargaEstado" class="aviso descarga-estado" role="status" aria-live="polite" hidden>
                <p class="sin-margen" id="descargaEstadoTexto"></p>
            </div>
            <p class="texto-suave sin-margen mt-8"><asp:Literal ID="litFirma" runat="server" /></p>
            <p class="texto-suave sin-margen"><asp:Literal ID="litHuella" runat="server" /></p>
        </asp:PlaceHolder>

        <asp:LinkButton ID="btnTodo" runat="server" CssClass="btn btn-primario btn-grande descarga-boton" OnClick="btnTodo_Click" CausesValidation="false"
                        OnClientClick="document.getElementById('descargaPasos').hidden = false; return true;">
            <svg width="18" height="18" aria-hidden="true"><use href="#i-descarga" /></svg>
            <span>[[descargas_descargar_todo]]</span>
        </asp:LinkButton>

        <div class="descarga-pasos" id="descargaPasos" runat="server" ClientIDMode="Static" hidden="hidden">
            <h2>[[descargas_despues_de_descargar]]</h2>
            <ol>
                <li>[[descargas_paso_1]]</li>
                <li>[[descargas_paso_2]]</li>
                <li>[[descargas_paso_3]]</li>
                <li>[[descargas_paso_4]]</li>
            </ol>
        </div>
    </div>

    <asp:Panel ID="pnlPublicar" runat="server" CssClass="descarga-tarjeta descarga-admin">
        <h2>[[descargas_publicar_titulo]]</h2>
        <p class="texto-suave sin-margen">[[descargas_publicar_texto]]</p>

        <asp:Literal ID="litActual" runat="server" />

        <div class="campo">
            <label for="txtVersion">[[descargas_publicar_version]]</label>
            <asp:TextBox ID="txtVersion" runat="server" CssClass="entrada" MaxLength="30" ClientIDMode="Static" />
        </div>

        <div class="campo">
            <label for="fuInstalador">[[descargas_publicar_archivo]]</label>
            <asp:FileUpload ID="fuInstalador" runat="server" accept=".zip,application/zip" ClientIDMode="Static" />
        </div>

        <asp:LinkButton ID="btnPublicar" runat="server" CssClass="btn btn-primario" OnClick="btnPublicar_Click" CausesValidation="false">
            <span>[[descargas_publicar_boton]]</span>
        </asp:LinkButton>
    </asp:Panel>

    </div>

</asp:Content>

<asp:Content ContentPlaceHolderID="scripts" runat="server">
    <script>
        (function () {
            "use strict";

            var boton = document.getElementById("btnDescargaVerificada");

            if (!boton) return;

            var estado = document.getElementById("descargaEstado");
            var textoEstado = document.getElementById("descargaEstadoTexto");
            var pasos = document.getElementById("descargaPasos");

            var T = {
                bajando: "[[js:descargas_bajando]]",
                verificando: "[[js:descargas_verificando]]",
                ok: "[[js:descargas_firma_ok]]",
                version: "[[js:descargas_etiqueta_version]]",
                falla: "[[js:descargas_firma_falla]]",
                sinSoporte: "[[js:descargas_sin_soporte]]",
                error: "[[js:descargas_error_verificar]]"
            };

            var ALGORITMO = { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" };

            function mostrar(texto, variante) {
                textoEstado.textContent = texto;
                estado.className = "aviso descarga-estado" + (variante ? " " + variante : "");
                estado.hidden = false;
            }

            function aBytes(base64) {
                var binario = atob(base64);
                var bytes = new Uint8Array(binario.length);

                for (var i = 0; i < binario.length; i++) bytes[i] = binario.charCodeAt(i);

                return bytes;
            }

            function aHex(buffer) {
                return Array.prototype.map.call(new Uint8Array(buffer), function (b) {
                    return ("0" + b.toString(16)).slice(-2);
                }).join("");
            }

            function pedir(url) {
                return fetch(url, { cache: "no-store", credentials: "same-origin" }).then(function (respuesta) {
                    if (!respuesta.ok) throw new Error("http");

                    return respuesta;
                });
            }

            function guardar(datos, nombre) {
                var url = URL.createObjectURL(new Blob([datos], { type: "application/zip" }));
                var enlace = document.createElement("a");

                enlace.href = url;
                enlace.download = nombre;
                document.body.appendChild(enlace);
                enlace.click();
                document.body.removeChild(enlace);

                setTimeout(function () { URL.revokeObjectURL(url); }, 60000);
            }

            boton.addEventListener("click", function () {
                if (!window.crypto || !window.crypto.subtle || !window.fetch) {
                    mostrar(T.sinSoporte, "aviso-peligro");
                    return;
                }

                var base = window.location.pathname;
                var meta = null;

                boton.disabled = true;
                mostrar(T.bajando, "");

                pedir(base + "?recurso=firma")
                    .then(function (respuesta) { return respuesta.json(); })
                    .then(function (m) {
                        if (!m || !m.firmado) throw new Error("sinfirma");

                        meta = m;

                        return pedir(base + "?recurso=zip");
                    })
                    .then(function (respuesta) { return respuesta.arrayBuffer(); })
                    .then(function (datos) {
                        mostrar(T.verificando, "");

                        return window.crypto.subtle.importKey("jwk", meta.clave, ALGORITMO, false, ["verify"])
                            .then(function (clave) {
                                return window.crypto.subtle.verify(ALGORITMO.name, clave, aBytes(meta.firma), datos);
                            })
                            .then(function (valida) {
                                if (!valida) throw new Error("firma");

                                return window.crypto.subtle.digest("SHA-256", datos);
                            })
                            .then(function (hash) {
                                if (aHex(hash) !== meta.sha256) throw new Error("firma");

                                guardar(datos, "FALKE_SW.zip");
                                mostrar(T.ok + " " + T.version + " " + meta.version + ". SHA-256: " + meta.sha256.substring(0, 16) + "...", "aviso-exito");

                                if (pasos) pasos.hidden = false;
                            });
                    })
                    .catch(function (error) {
                        mostrar(error && error.message === "firma" ? T.falla : T.error, "aviso-peligro");
                    })
                    .then(function () { boton.disabled = false; });
            });
        })();
    </script>
</asp:Content>
