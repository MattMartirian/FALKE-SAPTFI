<%@ Page Language="C#" MasterPageFile="~/Publico.master" AutoEventWireup="true" CodeFile="Contacto.aspx.cs" Inherits="GUI.Contacto" Title="[[contacto_titulo]]" %>

<asp:Content ContentPlaceHolderID="cabeza" runat="server">
    <style>

        .contacto
        {
            max-width: 680px;
            margin: 0 auto;
            padding: 56px 0 24px;
        }

        .contacto > p
        {
            color: var(--texto-suave);
            margin: 0 0 24px;
        }

        .contacto select.entrada
        {
            width: 100%;
        }

        .contacto-trampa
        {
            position: absolute;
            left: -9999px;
            width: 1px;
            height: 1px;
            overflow: hidden;
        }

        .contacto-pie
        {
            color: var(--texto-suave);
            margin-top: 18px;
        }

    </style>
</asp:Content>

<asp:Content ContentPlaceHolderID="cuerpo" runat="server">

    <div class="contenedor">
        <div class="contacto">

            <h1>[[contacto_titulo]]</h1>
            <p>[[contacto_bajada]]</p>

            <asp:Panel ID="avisoExito" runat="server" CssClass="aviso aviso-exito" role="status" Visible="false">
                <svg width="20" height="20" aria-hidden="true"><use href="#i-tilde" /></svg>
                <p class="sin-margen">[[contacto_exito]]</p>
            </asp:Panel>

            <asp:Panel ID="avisoError" runat="server" CssClass="aviso aviso-peligro" role="alert" Visible="false">
                <svg width="20" height="20" aria-hidden="true"><use href="#i-alerta" /></svg>
                <p class="sin-margen"><asp:Literal ID="litError" runat="server" /></p>
            </asp:Panel>

            <asp:Panel ID="pnlFormulario" runat="server">

                <div class="campo">
                    <label for="ctcMotivo">[[contacto_motivo]]</label>
                    <select id="ctcMotivo" name="ctcMotivo" class="entrada">
                        <option value="contratar" <%= Seleccionado("contratar") %>>[[contacto_motivo_contratar]]</option>
                        <option value="plan" <%= Seleccionado("plan") %>>[[contacto_motivo_plan]]</option>
                        <option value="soporte" <%= Seleccionado("soporte") %>>[[contacto_motivo_soporte]]</option>
                        <option value="otro" <%= Seleccionado("otro") %>>[[contacto_motivo_otro]]</option>
                    </select>
                </div>

                <div class="fila-campos">
                    <div class="campo">
                        <asp:Label runat="server" AssociatedControlID="txtNombre">[[contacto_nombre]]</asp:Label>
                        <asp:TextBox ID="txtNombre" runat="server" CssClass="entrada" MaxLength="60" autocomplete="given-name" />
                    </div>
                    <div class="campo">
                        <asp:Label runat="server" AssociatedControlID="txtApellido">[[contacto_apellido]]</asp:Label>
                        <asp:TextBox ID="txtApellido" runat="server" CssClass="entrada" MaxLength="60" autocomplete="family-name" />
                    </div>
                </div>

                <div class="campo">
                    <asp:Label runat="server" AssociatedControlID="txtEmpresa">[[contacto_empresa]]</asp:Label>
                    <asp:TextBox ID="txtEmpresa" runat="server" CssClass="entrada" MaxLength="100" autocomplete="organization" />
                </div>

                <div class="fila-campos">
                    <div class="campo">
                        <asp:Label runat="server" AssociatedControlID="txtEmail">[[contacto_email]]</asp:Label>
                        <asp:TextBox ID="txtEmail" runat="server" CssClass="entrada" TextMode="Email" MaxLength="120" autocomplete="email" />
                    </div>
                    <div class="campo">
                        <asp:Label runat="server" AssociatedControlID="txtTelefono">[[contacto_telefono]]</asp:Label>
                        <asp:TextBox ID="txtTelefono" runat="server" CssClass="entrada" TextMode="Phone" MaxLength="40" autocomplete="tel" />
                    </div>
                </div>

                <div class="campo">
                    <asp:Label runat="server" AssociatedControlID="txtMensaje">[[contacto_mensaje]]</asp:Label>
                    <asp:TextBox ID="txtMensaje" runat="server" CssClass="entrada" TextMode="MultiLine" Rows="6" MaxLength="2000" />
                </div>

                <div class="contacto-trampa" aria-hidden="true">
                    <input type="text" name="sitio_web" tabindex="-1" autocomplete="off" />
                </div>

                <label class="casilla-simple">
                    <asp:CheckBox ID="chkConsentimiento" runat="server" />
                    <span>[[contacto_consentimiento]]</span>
                </label>

                <div class="mt-16">
                    <asp:Button ID="btnEnviar" runat="server" CssClass="btn btn-primario btn-grande" Text="[[contacto_enviar]]" OnClick="btnEnviar_Click" />
                </div>

            </asp:Panel>

            <p class="contacto-pie texto-chico">[[contacto_otras_vias]]</p>

        </div>
    </div>

</asp:Content>
