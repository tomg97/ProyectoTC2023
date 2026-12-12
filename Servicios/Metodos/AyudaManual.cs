using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Text;
using System.Text.RegularExpressions;
using System.Windows.Forms;

namespace Servicios.Metodos {
    public static class AyudaManual {
        public const string NombreArchivo = "Manual_de_ayuda_ComercializAR.pdf";
        const int UmbralPaginasManualPantallas = 30;

        static readonly Dictionary<string, int> SeccionPorFormulario =
            new Dictionary<string, int>(StringComparer.Ordinal) {
                { "LoginForm", 1 },
                { "FormMain", 2 },
                { "AdminUsuarios", 3 },
                { "FrmPerfiles", 4 },
                { "AdminPerfiles", 4 },
                { "FrmBR", 5 },
                { "FrmBackupR", 5 },
                { "FrmBitacoraEventos", 6 },
                { "FrmControlCambios", 7 },
                { "FrmMaestro", 8 },
                { "FrmUsuarios", 9 },
                { "FrmVentas", 10 },
                { "FrmClientes", 11 },
                { "FrmFacturas", 12 },
                { "FrmDespacho", 13 },
                { "FrmCotizacion", 14 },
                { "FrmRegistroProveedor", 15 },
                { "FrmOrdenCompra", 16 },
                { "FrmPagoProveedor", 17 },
                { "FrmRecepcion", 18 },
                { "FrmReportes", 19 },
                { "FormDV", 20 },
            };

        static readonly Dictionary<int, int> PaginaPorSeccion = new Dictionary<int, int> {
            { 1, 5 }, { 2, 7 }, { 3, 10 }, { 4, 12 }, { 5, 14 },
            { 6, 16 }, { 7, 18 }, { 8, 19 }, { 9, 24 }, { 10, 26 },
            { 11, 28 }, { 12, 31 }, { 13, 33 }, { 14, 35 }, { 15, 37 },
            { 16, 39 }, { 17, 41 }, { 18, 43 }, { 19, 44 }, { 20, 46 },
        };

        static readonly Dictionary<int, string> EncabezadoPorSeccion = new Dictionary<int, string> {
            { 1, "1. Inicio de sesi\u00f3n" },
            { 2, "2. Ventana principal" },
            { 3, "3. Admin \u2013 Usuarios" },
            { 4, "4. Admin \u2013 Perfiles" },
            { 5, "5. Admin \u2013 Backup" },
            { 6, "6. Admin \u2013 Bit\u00e1cora" },
            { 7, "7. Admin \u2013 Control de cambios" },
            { 8, "8. Maestros" },
            { 9, "9. Usuario" },
            { 10, "10. Ventas \u2013 Selecci\u00f3n y carrito" },
            { 11, "11. Ventas \u2013 Cliente y pago" },
            { 12, "12. Ventas \u2013 Facturar" },
            { 13, "13. Ventas \u2013 Despachar" },
            { 14, "14. Compras \u2013 Solicitud de cotizaci\u00f3n" },
            { 15, "15. Compras \u2013 Registro de proveedor" },
            { 16, "16. Compras \u2013 Orden de compra" },
            { 17, "17. Compras \u2013 Pagar orden de compra" },
            { 18, "18. Compras \u2013 Recepci\u00f3n de productos" },
            { 19, "19. Reportes" },
            { 20, "20. D\u00edgito verificador" },
        };

        static readonly Dictionary<string, int> PaginaPorFormularioManualAgrupado =
            new Dictionary<string, int>(StringComparer.Ordinal) {
                { "LoginForm", 3 },
                { "FormMain", 4 },
                { "FrmVentas", 5 },
                { "FrmClientes", 5 },
                { "FrmFacturas", 5 },
                { "FrmDespacho", 5 },
                { "FrmCotizacion", 6 },
                { "FrmOrdenCompra", 6 },
                { "FrmPagoProveedor", 6 },
                { "FrmRecepcion", 6 },
                { "FrmRegistroProveedor", 6 },
                { "AdminUsuarios", 8 },
                { "FrmPerfiles", 8 },
                { "AdminPerfiles", 8 },
                { "FormDV", 8 },
                { "FrmMaestro", 9 },
                { "FrmBitacoraEventos", 10 },
                { "FrmControlCambios", 10 },
                { "FrmUsuarios", 11 },
                { "FrmReportes", 13 },
                { "FrmBR", 14 },
                { "FrmBackupR", 14 },
            };

        static readonly Dictionary<string, string> EncabezadoManualAgrupado =
            new Dictionary<string, string>(StringComparer.Ordinal) {
                { "LoginForm", "1. Ingreso y configuraci\u00f3n inicial" },
                { "FormMain", "2. Navegaci\u00f3n y permisos" },
                { "FrmVentas", "3. Ventas" },
                { "FrmClientes", "3. Ventas" },
                { "FrmFacturas", "3. Ventas" },
                { "FrmDespacho", "3. Ventas" },
                { "FrmCotizacion", "4. Compras" },
                { "FrmOrdenCompra", "4. Compras" },
                { "FrmPagoProveedor", "4. Compras" },
                { "FrmRecepcion", "4. Compras" },
                { "FrmRegistroProveedor", "4. Compras" },
                { "AdminUsuarios", "5. Administraci\u00f3n" },
                { "FrmPerfiles", "5. Administraci\u00f3n" },
                { "AdminPerfiles", "5. Administraci\u00f3n" },
                { "FormDV", "5. Administraci\u00f3n" },
                { "FrmMaestro", "6. Maestros" },
                { "FrmBitacoraEventos", "7. Bit\u00e1coras y control de cambios" },
                { "FrmControlCambios", "7. Bit\u00e1coras y control de cambios" },
                { "FrmUsuarios", "8. Usuario y perfil personal" },
                { "FrmReportes", "9. Reportes" },
                { "FrmBR", "10. Backup y restauraci\u00f3n" },
                { "FrmBackupR", "10. Backup y restauraci\u00f3n" },
            };

        static readonly Mensajeria mensajeria = new Mensajeria();

        public static string RutaManual =>
            Path.Combine(AppDomain.CurrentDomain.BaseDirectory, NombreArchivo);

        public static void AbrirManualCompleto() {
            string ruta = RutaManual;
            if (!File.Exists(ruta)) {
                mensajeria.mostrarMensaje("No se encontr\u00f3 el manual de ayuda: " + ruta);
                return;
            }

            try {
                ProcessStartInfo startInfo = new ProcessStartInfo {
                    FileName = "explorer.exe",
                    Arguments = "\"" + ruta + "\"",
                    UseShellExecute = false
                };
                Process.Start(startInfo);
            } catch (Exception ex) {
                mensajeria.mostrarMensaje("No se pudo abrir el manual de ayuda: " + ex.Message);
            }
        }

        public static void AbrirParaFormularioActivo() {
            AbrirParaFormulario(null);
        }

        public static void AbrirParaFormulario(Form origen) {
            Form modulo = ResolverFormularioModulo(origen);
            string nombreFormulario = modulo != null ? modulo.GetType().Name : "FormMain";
            string ruta = RutaManual;
            if (!File.Exists(ruta)) {
                mensajeria.mostrarMensaje("No se encontr\u00f3 el manual de ayuda: " + ruta);
                return;
            }

            int pagina;
            string encabezado;
            if (EsManualPantallaPorPantalla(ruta)) {
                int seccion = 2;
                if (SeccionPorFormulario.TryGetValue(nombreFormulario, out int encontrada)) {
                    seccion = encontrada;
                }

                pagina = PaginaPorSeccion.ContainsKey(seccion) ? PaginaPorSeccion[seccion] : 1;
                EncabezadoPorSeccion.TryGetValue(seccion, out encabezado);
            } else {
                pagina = PaginaPorFormularioManualAgrupado.ContainsKey(nombreFormulario)
                    ? PaginaPorFormularioManualAgrupado[nombreFormulario]
                    : 4;
                EncabezadoManualAgrupado.TryGetValue(nombreFormulario, out encabezado);
            }

            AbrirEnPagina(ruta, pagina, encabezado);
        }

        static Form ResolverFormularioModulo(Form origen) {
            if (origen == null) {
                return ObtenerFormularioModuloDesdeActivo();
            }

            if (origen.MdiParent != null) {
                return origen;
            }

            if (origen.IsMdiContainer && origen.ActiveMdiChild != null) {
                return origen.ActiveMdiChild;
            }

            return origen;
        }

        static Form ObtenerFormularioModuloDesdeActivo() {
            Form activo = Form.ActiveForm;
            if (activo == null) {
                return null;
            }

            if (activo.IsMdiContainer && activo.ActiveMdiChild != null) {
                return activo.ActiveMdiChild;
            }

            return activo;
        }

        static bool EsManualPantallaPorPantalla(string ruta) {
            return ObtenerCantidadPaginasPdf(ruta) >= UmbralPaginasManualPantallas;
        }

        static int ObtenerCantidadPaginasPdf(string ruta) {
            try {
                string contenido = Encoding.ASCII.GetString(File.ReadAllBytes(ruta));
                MatchCollection coincidencias = Regex.Matches(
                    contenido, @"/Type\s*/Pages\b[\s\S]*?/Count\s+(\d+)");
                int maximo = 0;
                foreach (Match coincidencia in coincidencias) {
                    int valor = int.Parse(coincidencia.Groups[1].Value);
                    if (valor > maximo) {
                        maximo = valor;
                    }
                }

                return maximo;
            } catch {
                return 0;
            }
        }

        static void AbrirEnPagina(string ruta, int pagina, string encabezadoBusqueda) {
            string urlConPagina = ConstruirUrlConPagina(ruta, pagina);

            if (IntentarAbrirConSumatra(ruta, pagina)) {
                return;
            }

            if (IntentarAbrirConAdobe(ruta, pagina, encabezadoBusqueda)) {
                return;
            }

            if (IntentarAbrirConFoxit(ruta, pagina, encabezadoBusqueda)) {
                return;
            }

            if (IntentarAbrirConNavegadorPdf(urlConPagina)) {
                return;
            }

            if (IntentarAbrirUrl(urlConPagina)) {
                return;
            }

            if (IntentarAbrirConVisorPredeterminado(ruta, pagina, encabezadoBusqueda)) {
                return;
            }

            AbrirManualCompleto();
        }

        static string ConstruirUrlConPagina(string ruta, int pagina) {
            return new Uri(ruta).AbsoluteUri + "#page=" + pagina;
        }

        static bool IntentarAbrirConSumatra(string ruta, int pagina) {
            string[] candidatos = {
                Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
                    "SumatraPDF", "SumatraPDF.exe"),
                Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFiles),
                    "SumatraPDF", "SumatraPDF.exe"),
            };

            string argumentos = "-page " + pagina + " \"" + ruta + "\"";
            return IntentarIniciarAlguno(candidatos, argumentos);
        }

        static bool IntentarAbrirConAdobe(string ruta, int pagina, string encabezadoBusqueda) {
            string[] candidatos = {
                Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFilesX86),
                    "Adobe", "Acrobat Reader DC", "Reader", "AcroRd32.exe"),
                Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFiles),
                    "Adobe", "Acrobat Reader DC", "Reader", "AcroRd32.exe"),
                Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFiles),
                    "Adobe", "Acrobat Reader DC", "Reader", "AcroRd64.exe"),
                Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFilesX86),
                    "Adobe", "Acrobat Reader DC", "Reader", "AcroRd64.exe"),
                Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFiles),
                    "Adobe", "Acrobat Reader", "Reader", "AcroRd64.exe"),
                Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFiles),
                    "Adobe", "Acrobat DC", "Acrobat", "Acrobat.exe"),
                Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFilesX86),
                    "Adobe", "Acrobat DC", "Acrobat", "Acrobat.exe"),
            };

            string argumentosPagina = "/A \"page=" + pagina + "\" \"" + ruta + "\"";
            if (IntentarIniciarAlguno(candidatos, argumentosPagina)) {
                return true;
            }

            argumentosPagina = "/s /o /A \"page=" + pagina + "\" \"" + ruta + "\"";
            if (IntentarIniciarAlguno(candidatos, argumentosPagina)) {
                return true;
            }

            if (string.IsNullOrEmpty(encabezadoBusqueda)) {
                return false;
            }

            string textoBusqueda = encabezadoBusqueda.Replace("\"", string.Empty);
            string argumentosBusqueda = "/A \"search=" + textoBusqueda + "\" \"" + ruta + "\"";
            return IntentarIniciarAlguno(candidatos, argumentosBusqueda);
        }

        static bool IntentarAbrirConFoxit(string ruta, int pagina, string encabezadoBusqueda) {
            string[] candidatos = {
                Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFilesX86),
                    "Foxit Software", "Foxit PDF Reader", "FoxitPDFReader.exe"),
                Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFiles),
                    "Foxit Software", "Foxit PDF Reader", "FoxitPDFReader.exe"),
                Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFilesX86),
                    "Foxit Software", "Foxit Reader", "FoxitReader.exe"),
            };

            string argumentosPagina = "/p " + pagina + " \"" + ruta + "\"";
            if (IntentarIniciarAlguno(candidatos, argumentosPagina)) {
                return true;
            }

            string argumentosAdobe = "/A \"page=" + pagina + "\" \"" + ruta + "\"";
            if (IntentarIniciarAlguno(candidatos, argumentosAdobe)) {
                return true;
            }

            if (string.IsNullOrEmpty(encabezadoBusqueda)) {
                return false;
            }

            string textoBusqueda = encabezadoBusqueda.Replace("\"", string.Empty);
            string argumentosBusqueda = "/A \"search=" + textoBusqueda + "\" \"" + ruta + "\"";
            return IntentarIniciarAlguno(candidatos, argumentosBusqueda);
        }

        static bool IntentarAbrirConNavegadorPdf(string urlConPagina) {
            string[] ejecutables = {
                Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFilesX86),
                    "Microsoft", "Edge", "Application", "msedge.exe"),
                Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFiles),
                    "Microsoft", "Edge", "Application", "msedge.exe"),
                Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFiles),
                    "Google", "Chrome", "Application", "chrome.exe"),
                Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFilesX86),
                    "Google", "Chrome", "Application", "chrome.exe"),
            };

            string argumentos = "--new-window \"" + urlConPagina + "\"";
            return IntentarIniciarAlguno(ejecutables, argumentos);
        }

        static bool IntentarIniciarAlguno(string[] ejecutables, string argumentos) {
            foreach (string ejecutable in ejecutables) {
                if (!File.Exists(ejecutable)) {
                    continue;
                }

                if (IntentarIniciarProceso(ejecutable, argumentos)) {
                    return true;
                }
            }

            return false;
        }

        static bool IntentarIniciarProceso(string ejecutable, string argumentos) {
            try {
                ProcessStartInfo startInfo = new ProcessStartInfo {
                    FileName = ejecutable,
                    Arguments = argumentos,
                    UseShellExecute = false
                };
                Process.Start(startInfo);
                return true;
            } catch {
                return false;
            }
        }

        static bool IntentarAbrirUrl(string url) {
            try {
                Process.Start(new ProcessStartInfo(url) { UseShellExecute = true });
                return true;
            } catch {
                return false;
            }
        }

        static bool IntentarAbrirConVisorPredeterminado(string ruta, int pagina, string encabezadoBusqueda) {
            try {
                ProcessStartInfo startInfo = new ProcessStartInfo {
                    FileName = ruta,
                    UseShellExecute = true
                };
                Process.Start(startInfo);
                if (!string.IsNullOrEmpty(encabezadoBusqueda)) {
                    mensajeria.mostrarMensaje(
                        "Se abrió el manual; si no salta a la sección correcta, busque en el índice: "
                        + encabezadoBusqueda.Replace("\"", string.Empty) + " (página " + pagina + ").");
                }

                return true;
            } catch {
                return false;
            }
        }
    }
}