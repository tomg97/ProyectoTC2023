using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;
using CUL.Entidades;
using Microsoft.Reporting.WinForms;
using Newtonsoft.Json;
using Servicios.Metodos;
using System.Resources;
using Servicios.Idioma;

namespace ProyectoTC2023 {
    public partial class FrmReportes : Form {
        public FrmReportes() {
            InitializeComponent();
            actualizarIdioma();
        }
        private readonly string _connectionString = DAL.Metodos.DbConfig.Instance.ConnectionString;
        private void FrmReportes_Load(object sender, EventArgs e) {

            this.rvReportes.RefreshReport();
        }

        private void button1_Click(object sender, EventArgs e) {
            if (cbReportes.SelectedItem == null) {
                new Mensajeria().mostrarConfirmacion("Seleccione un reporte.", "Reporte", MessageBoxButtons.OK, MessageBoxIcon.Information);
                return;
            }

            LimpiarVistaReporte();

            if (cbReportes.SelectedItem.ToString() == "Reporte 2") {
                GenerarReporteProveedores();
                return;
            } else if (cbReportes.SelectedItem.ToString() == "Reporte Inteligente") {
                GenerarReporteInteligente();
                return;
            } else if (cbReportes.SelectedItem.ToString() == "Reporte 1") {
                GenerarReporteVentas();
                return;
            }
        }

        private void GenerarReporteVentas() {
            Encriptador encriptador = new Encriptador();
            DataSet ds = new DataSet();
            string query = "SELECT * FROM Venta";
            using(SqlConnection connection = new SqlConnection(_connectionString)) {
                SqlDataAdapter dataAdapter = new SqlDataAdapter(query, connection);
                dataAdapter.Fill(ds);
            }
            DataTable dt = ds.Tables[0];

            decimal montoTotal = 0m;

            foreach (DataRow row in dt.Rows) {
                string jsonVenta = row["productosVendidos"].ToString();
                List<Producto> productosInner = JsonConvert.DeserializeObject<List<Producto>>(jsonVenta);
                string mostrarProducto = string.Join(", ", productosInner.Select(p => $"{p.nombreProducto} cantidad: {p.cantidad}" ));
                row["productosVendidos"] = mostrarProducto;

                string montoEncriptado = row["monto"].ToString();
                string montoDesencriptado = encriptador.desencriptarReversible(montoEncriptado);
                string montoDesencriptadoConSigno = montoDesencriptado.Insert(0, "$");
                row["monto"] = montoDesencriptadoConSigno;

                if (!decimal.TryParse(montoDesencriptado, NumberStyles.Number, CultureInfo.InvariantCulture, out decimal monto)
                    && !decimal.TryParse(montoDesencriptado, NumberStyles.Number, CultureInfo.CurrentCulture, out monto)) {
                    throw new FormatException("El monto almacenado no tiene un formato numerico valido.");
                }

                montoTotal += monto;
            }

            string montoTotalConSigno = montoTotal.ToString();
            montoTotalConSigno = montoTotalConSigno.Insert(0, "$");

            ReportDataSource rds = new ReportDataSource("DataSet1", dt);
            
            ReportParameter montoTotalParam = new ReportParameter("MontoTotal", montoTotalConSigno);

            ReportParameterCollection rpc = new ReportParameterCollection();
            rpc.Add(montoTotalParam);

            rvReportes.LocalReport.DataSources.Clear();
            LoadReportDefinition("ProyectoTC2023.Reporte1.rdlc");
            rvReportes.LocalReport.DataSources.Add(rds);
            rvReportes.LocalReport.SetParameters(rpc);
            rvReportes.RefreshReport();
        }

        private void GenerarReporteProveedores() {
            DataTable ordenes = new DataTable();
            const string query = @"SELECT oc.cuitProveedor, p.nombre, oc.total
                                   FROM OrdenCompra oc
                                   INNER JOIN Proveedor p ON p.CUIT = oc.cuitProveedor";

            using (SqlConnection connection = new SqlConnection(_connectionString))
            using (SqlDataAdapter dataAdapter = new SqlDataAdapter(query, connection)) {
                dataAdapter.Fill(ordenes);
            }

            DataTable resumen = new DataTable();
            resumen.Columns.Add("CUIT", typeof(string));
            resumen.Columns.Add("NombreProveedor", typeof(string));
            resumen.Columns.Add("CantidadCompras", typeof(int));
            resumen.Columns.Add("TotalComprado", typeof(decimal));

            var proveedores = ordenes.AsEnumerable()
                .GroupBy(row => new {
                    CUIT = row["cuitProveedor"] == DBNull.Value ? "" : row["cuitProveedor"].ToString(),
                    Nombre = row["nombre"] == DBNull.Value ? "Proveedor sin nombre" : row["nombre"].ToString()
                })
                .Select(grupo => new {
                    grupo.Key.CUIT,
                    grupo.Key.Nombre,
                    Cantidad = grupo.Count(),
                    Total = grupo.Sum(row => {
                        string valor = row["total"] == DBNull.Value ? "0" : row["total"].ToString();
                        if (decimal.TryParse(valor, NumberStyles.Number, CultureInfo.InvariantCulture, out decimal monto)
                            || decimal.TryParse(valor, NumberStyles.Number, CultureInfo.CurrentCulture, out monto)) {
                            return monto;
                        }
                        return 0m;
                    })
                })
                .OrderByDescending(proveedor => proveedor.Cantidad)
                .ThenByDescending(proveedor => proveedor.Total)
                .ThenBy(proveedor => proveedor.Nombre);

            foreach (var proveedor in proveedores) {
                resumen.Rows.Add(proveedor.CUIT, proveedor.Nombre, proveedor.Cantidad, proveedor.Total);
            }

            ReportDataSource rds = new ReportDataSource("DataSetProveedorCompras", resumen);

            rvReportes.LocalReport.DataSources.Clear();
            LoadReportDefinition("ProyectoTC2023.Reporte2.rdlc");
            rvReportes.LocalReport.DataSources.Add(rds);
            rvReportes.LocalReport.SetParameters(new ReportParameterCollection());
            rvReportes.RefreshReport();
        }

        private void GenerarReporteInteligente() {
            DataTable ventas = new DataTable();
            const string ventasQuery = "SELECT fecha, monto FROM Venta";

            using (SqlConnection connection = new SqlConnection(_connectionString))
            using (SqlDataAdapter dataAdapter = new SqlDataAdapter(ventasQuery, connection)) {
                dataAdapter.Fill(ventas);
            }

            DataTable compras = new DataTable();
            const string comprasQuery = "SELECT fecha, total FROM OrdenCompra";

            using (SqlConnection connection = new SqlConnection(_connectionString))
            using (SqlDataAdapter dataAdapter = new SqlDataAdapter(comprasQuery, connection)) {
                dataAdapter.Fill(compras);
            }

            Dictionary<string, decimal> ventasPorMes = new Dictionary<string, decimal>();
            Encriptador encriptador = new Encriptador();

            foreach (DataRow row in ventas.Rows) {
                if (!ObtenerMes(row["fecha"], out string mes)) {
                    continue;
                }

                string montoEncriptado = row["monto"] == DBNull.Value ? null : row["monto"].ToString();
                if (string.IsNullOrWhiteSpace(montoEncriptado)) {
                    continue;
                }

                try {
                    string montoDesencriptado = encriptador.desencriptarReversible(montoEncriptado);
                    if (ParsearMonto(montoDesencriptado, out decimal monto)) {
                        AnadirMontoMensual(ventasPorMes, mes, monto);
                    }
                } catch (FormatException) {
                    // Ignore rows with an invalid reversible-amount encoding.
                }
            }

            Dictionary<string, decimal> comprasPorMes = new Dictionary<string, decimal>();

            foreach (DataRow row in compras.Rows) {
                if (!ObtenerMes(row["fecha"], out string mes)) {
                    continue;
                }

                string valor = row["total"] == DBNull.Value ? null : row["total"].ToString();
                if (ParsearMonto(valor, out decimal monto)) {
                    AnadirMontoMensual(comprasPorMes, mes, monto);
                }
            }

            var analisis = ConstruirAnalisisInteligente(ventasPorMes, comprasPorMes);

            DataTable resumen = new DataTable();
            resumen.Columns.Add("Mes", typeof(string));
            resumen.Columns.Add("TotalVentas", typeof(decimal));
            resumen.Columns.Add("TotalCompras", typeof(decimal));
            resumen.Columns.Add("Balance", typeof(decimal));
            resumen.Columns.Add("VariacionVentas", typeof(string));
            resumen.Columns.Add("Interpretacion", typeof(string));
            resumen.Columns.Add("EsProyeccion", typeof(bool));

            foreach (FilaReporteInteligente fila in analisis.Filas) {
                resumen.Rows.Add(
                    fila.Mes,
                    fila.TotalVentas,
                    fila.TotalCompras,
                    fila.Balance,
                    fila.VariacionVentas,
                    fila.Interpretacion,
                    fila.EsProyeccion);
            }

            ReportDataSource rds = new ReportDataSource("DataSetReporteInteligente", resumen);

            ReportParameter resumenParam = new ReportParameter("ResumenEjecutivo", analisis.ResumenEjecutivo);

            rvReportes.LocalReport.DataSources.Clear();
            LoadReportDefinition("ProyectoTC2023.ReporteInteligente.rdlc");
            rvReportes.LocalReport.DataSources.Add(rds);
            rvReportes.LocalReport.SetParameters(new ReportParameterCollection { resumenParam });
            rvReportes.RefreshReport();
        }

        private static bool ParsearMonto(string valor, out decimal monto) {
            if (string.IsNullOrWhiteSpace(valor)) {
                monto = 0m;
                return false;
            }

            return decimal.TryParse(valor, NumberStyles.Number, CultureInfo.InvariantCulture, out monto)
                || decimal.TryParse(valor, NumberStyles.Number, CultureInfo.CurrentCulture, out monto);
        }

        private static bool ObtenerMes(object fechaValor, out string mes) {
            mes = null;
            if (fechaValor == null || fechaValor == DBNull.Value) {
                return false;
            }

            if (fechaValor is DateTime fechaDateTime) {
                mes = fechaDateTime.ToString("yyyy-MM");
                return true;
            }

            if (DateTime.TryParse(fechaValor.ToString(), CultureInfo.CurrentCulture,
                    DateTimeStyles.AllowWhiteSpaces, out DateTime fecha)) {
                mes = fecha.ToString("yyyy-MM");
                return true;
            }

            return false;
        }

        private static void AnadirMontoMensual(Dictionary<string, decimal> totals, string mes, decimal amount) {
            if (totals.ContainsKey(mes)) {
                totals[mes] += amount;
            } else {
                totals.Add(mes, amount);
            }
        }

        private const int MaxMesesParaRegresionInteligente = 6;

        private sealed class FilaReporteInteligente {
            public string Mes { get; set; }
            public decimal TotalVentas { get; set; }
            public decimal TotalCompras { get; set; }
            public decimal Balance { get; set; }
            public string VariacionVentas { get; set; }
            public string Interpretacion { get; set; }
            public bool EsProyeccion { get; set; }
        }

        private static (List<FilaReporteInteligente> Filas, string ResumenEjecutivo) ConstruirAnalisisInteligente(
            Dictionary<string, decimal> ventasPorMes,
            Dictionary<string, decimal> comprasPorMes) {

            HashSet<string> meses = new HashSet<string>(ventasPorMes.Keys);
            meses.UnionWith(comprasPorMes.Keys);

            if (meses.Count == 0) {
                return (new List<FilaReporteInteligente>(),
                    "No hay datos de ventas ni de compras para generar un análisis predictivo.");
            }

            List<string> cronologicos = meses.OrderBy(m => m).ToList();
            List<FilaReporteInteligente> filas = new List<FilaReporteInteligente>();
            decimal ventasMesAnterior = 0m;
            bool hayMesAnterior = false;

            foreach (string mes in cronologicos) {
                decimal ventas = MontoMensual(ventasPorMes, mes);
                decimal compras = MontoMensual(comprasPorMes, mes);
                decimal balance = ventas - compras;
                string variacion = FormatearVariacionVentasInteligente(hayMesAnterior, ventasMesAnterior, ventas);

                filas.Add(new FilaReporteInteligente {
                    Mes = mes,
                    TotalVentas = ventas,
                    TotalCompras = compras,
                    Balance = balance,
                    VariacionVentas = variacion,
                    Interpretacion = InterpretarMesHistoricoInteligente(ventas, compras, balance, variacion),
                    EsProyeccion = false
                });

                ventasMesAnterior = ventas;
                hayMesAnterior = true;
            }

            List<decimal> ventasSerie = cronologicos.Select(m => MontoMensual(ventasPorMes, m)).ToList();
            List<decimal> comprasSerie = cronologicos.Select(m => MontoMensual(comprasPorMes, m)).ToList();
            int mesesRegresion = Math.Min(MaxMesesParaRegresionInteligente, cronologicos.Count);
            List<decimal> ventasRecientes = ventasSerie.Skip(ventasSerie.Count - mesesRegresion).ToList();
            List<decimal> comprasRecientes = comprasSerie.Skip(comprasSerie.Count - mesesRegresion).ToList();

            decimal ventasProy = ProyectarSiguienteMesInteligente(ventasRecientes);
            decimal comprasProy = ProyectarSiguienteMesInteligente(comprasRecientes);
            decimal balanceProy = ventasProy - comprasProy;
            string mesProyectado = SiguienteMesCalendarioInteligente(cronologicos[cronologicos.Count - 1]);

            List<FilaReporteInteligente> salida = new List<FilaReporteInteligente> {
                new FilaReporteInteligente {
                    Mes = mesProyectado + " (estimado)",
                    TotalVentas = ventasProy,
                    TotalCompras = comprasProy,
                    Balance = balanceProy,
                    VariacionVentas = FormatearVariacionVentasInteligente(true, ventasSerie[ventasSerie.Count - 1], ventasProy),
                    Interpretacion = InterpretarProyeccionInteligente(ventasProy, comprasProy, balanceProy, mesesRegresion),
                    EsProyeccion = true
                }
            };

            for (int i = filas.Count - 1; i >= 0; i--) {
                salida.Add(filas[i]);
            }

            string resumen = ArmarResumenEjecutivoInteligente(
                mesProyectado, ventasProy, comprasProy, balanceProy,
                ventasRecientes, comprasRecientes, cronologicos.Count, mesesRegresion);

            return (salida, resumen);
        }

        private static decimal MontoMensual(Dictionary<string, decimal> mapa, string mes) {
            return mapa.ContainsKey(mes) ? mapa[mes] : 0m;
        }

        private static string SiguienteMesCalendarioInteligente(string yyyyMm) {
            if (!DateTime.TryParseExact(yyyyMm + "-01", "yyyy-MM-dd", CultureInfo.InvariantCulture,
                    DateTimeStyles.None, out DateTime fecha)) {
                return yyyyMm;
            }

            return fecha.AddMonths(1).ToString("yyyy-MM", CultureInfo.InvariantCulture);
        }

        private static decimal ProyectarSiguienteMesInteligente(IReadOnlyList<decimal> serie) {
            if (serie == null || serie.Count == 0) {
                return 0m;
            }

            if (serie.Count == 1) {
                return Math.Round(serie[0], 2);
            }

            int n = serie.Count;
            decimal sumX = 0m;
            decimal sumY = 0m;
            decimal sumXy = 0m;
            decimal sumX2 = 0m;

            for (int i = 0; i < n; i++) {
                sumX += i;
                sumY += serie[i];
                sumXy += i * serie[i];
                sumX2 += i * i;
            }

            decimal denominador = n * sumX2 - sumX * sumX;
            if (denominador == 0m) {
                return Math.Round(serie[n - 1], 2);
            }

            decimal pendiente = (n * sumXy - sumX * sumY) / denominador;
            decimal intercepto = (sumY - pendiente * sumX) / n;
            decimal proyectado = intercepto + pendiente * n;
            if (proyectado < 0m) {
                proyectado = 0m;
            }

            return Math.Round(proyectado, 2);
        }

        private static string FormatearVariacionVentasInteligente(bool hayReferencia, decimal referencia, decimal actual) {
            if (!hayReferencia || referencia <= 0m) {
                return "—";
            }

            decimal pct = (actual - referencia) / referencia * 100m;
            string signo = pct > 0m ? "+" : "";
            return signo + pct.ToString("0.#", CultureInfo.InvariantCulture) + "%";
        }

        private static string InterpretarMesHistoricoInteligente(decimal ventas, decimal compras, decimal balance, string variacionVentas) {
            List<string> partes = new List<string>();

            if (balance > 0m) {
                partes.Add("Superávit operativo en el mes.");
            } else if (balance < 0m) {
                partes.Add("Déficit: las compras superaron a las ventas.");
            } else {
                partes.Add("Ventas y compras equilibradas.");
            }

            if (ventas > 0m && compras > 0m) {
                decimal ratioCompras = compras / ventas * 100m;
                partes.Add(string.Format(CultureInfo.InvariantCulture,
                    "Las compras representaron el {0:0.#}% de las ventas.", ratioCompras));
            }

            if (variacionVentas != "—") {
                partes.Add("Variación de ventas vs. mes anterior: " + variacionVentas + ".");
            }

            return string.Join(" ", partes);
        }

        private static string InterpretarProyeccionInteligente(decimal ventasProy, decimal comprasProy, decimal balanceProy, int mesesUsados) {
            List<string> partes = new List<string> {
                string.Format(CultureInfo.InvariantCulture,
                    "Proyección aproximada (regresión lineal sobre los últimos {0} mes(es) con datos).", mesesUsados)
            };

            if (balanceProy < 0m) {
                partes.Add("Se anticipa balance negativo: conviene revisar órdenes de compra y política de stock.");
            } else if (balanceProy > 0m) {
                partes.Add("Se anticipa superávit: hay margen para invertir en reposición o campañas comerciales.");
            } else {
                partes.Add("Se anticipa equilibrio entre ingresos por venta y egresos por compra.");
            }

            if (ventasProy > 0m && comprasProy > ventasProy * 1.05m) {
                partes.Add("Las compras proyectadas podrían superar ventas: evalúe diferir compras no críticas.");
            }

            return string.Join(" ", partes);
        }

        private static string ArmarResumenEjecutivoInteligente(
            string mesProyectado,
            decimal ventasProy,
            decimal comprasProy,
            decimal balanceProy,
            IReadOnlyList<decimal> ventasRecientes,
            IReadOnlyList<decimal> comprasRecientes,
            int totalMesesHistoricos,
            int mesesRegresion) {

            StringBuilder sb = new StringBuilder();
            sb.AppendLine("Análisis predictivo aproximado a partir de ventas facturadas y órdenes de compra registradas.");
            sb.AppendLine();
            sb.AppendFormat(CultureInfo.CurrentCulture,
                "Próximo período estimado ({0}): ventas ~{1:C}, compras ~{2:C}, balance ~{3:C}.",
                mesProyectado, ventasProy, comprasProy, balanceProy);
            sb.AppendLine();
            sb.AppendLine("Tendencia reciente de ventas: " + DescribirTendenciaInteligente(ventasRecientes) + ".");
            sb.AppendLine("Tendencia reciente de compras: " + DescribirTendenciaInteligente(comprasRecientes) + ".");
            sb.AppendLine();
            sb.AppendLine("Recomendación para decisión ejecutiva: " +
                RecomendacionEjecutivaInteligente(ventasProy, comprasProy, balanceProy, ventasRecientes));
            sb.AppendLine();
            sb.AppendFormat(CultureInfo.InvariantCulture,
                "Confianza del modelo: basada en {0} mes(es) histórico(s); la regresión usó {1} mes(es). Los montos son orientativos, no presupuesto cerrado.",
                totalMesesHistoricos, mesesRegresion);

            return sb.ToString().TrimEnd();
        }

        private static string DescribirTendenciaInteligente(IReadOnlyList<decimal> serie) {
            if (serie == null || serie.Count < 2) {
                return "insuficientes datos (use el último mes como referencia)";
            }

            decimal primero = serie[0];
            decimal ultimo = serie[serie.Count - 1];
            if (primero <= 0m && ultimo <= 0m) {
                return "sin actividad registrada";
            }

            if (ultimo > primero * 1.05m) {
                return "al alza";
            }

            if (ultimo < primero * 0.95m) {
                return "a la baja";
            }

            return "estable";
        }

        private static string RecomendacionEjecutivaInteligente(
            decimal ventasProy,
            decimal comprasProy,
            decimal balanceProy,
            IReadOnlyList<decimal> ventasRecientes) {

            if (balanceProy < 0m) {
                return "Priorice contener el gasto en compras, negociar condiciones con proveedores y reforzar canales de venta hasta recuperar margen positivo.";
            }

            if (ventasProy > 0m && comprasProy > ventasProy) {
                return "Ajuste el plan de compras al ritmo de ventas proyectado para evitar sobrestock y deterioro de caja.";
            }

            if (DescribirTendenciaInteligente(ventasRecientes) == "al alza" && balanceProy > 0m) {
                return "La demanda parece crecer: asegure disponibilidad de productos críticos sin exceder el balance proyectado.";
            }

            if (balanceProy > 0m) {
                return "Mantenga disciplina en compras y considere reinvertir parte del superávit proyectado en rotación de mercadería o promoción.";
            }

            return "Monitoree mensualmente ventas vs. compras y actualice este reporte antes de comprometer órdenes de gran volumen.";
        }

        private void LoadReportDefinition(string resourceName) {
            Stream reportStream = typeof(FrmReportes).Assembly.GetManifestResourceStream(resourceName);
            if (reportStream == null) {
                throw new InvalidOperationException("No se encontró el reporte embebido: " + resourceName);
            }

            using (reportStream) {
                rvReportes.LocalReport.LoadReportDefinition(reportStream);
            }
        }

        private void rvReportes_Load(object sender, EventArgs e) {

        }

        private void cbReportes_SelectedIndexChanged(object sender, EventArgs e) {
            LimpiarVistaReporte();
        }

        private void btnReset_Click(object sender, EventArgs e) {
            cbReportes.SelectedIndex = -1;
            LimpiarVistaReporte();
        }

        private void LimpiarVistaReporte() {
            rvReportes.Reset();
        }

        public void actualizarIdioma() {
            string codigoIdioma = SingletonSesion.getInstance.getIdiomaActual();
            Traductor traductor = new Traductor("ProyectoTC2023.FrmReportes", typeof(FrmReportes), codigoIdioma);
            foreach (Control control in this.Controls) {
                traductor.ActualizarIdioma(control);
            }
            var _resourceManager = new ResourceManager("ProyectoTC2023.FrmReportes", typeof(FrmReportes).Assembly);
            this.Text = _resourceManager.GetString("FrmReportes");
        }
    }
}
