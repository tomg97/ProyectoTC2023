using BLL.Metodos;
using CUL.Entidades;
using System;
using System.Data;
using System.Text;
using System.Windows.Forms;
using System.Resources;
using Servicios.Idioma;
using Servicios.Metodos;

namespace ProyectoTC2023 {
    public partial class FrmControlCambios : Form {
        BitacoraBLL bitacoraBLL;
        DataTable cambios;
        Mensajeria mensajeria = new Mensajeria();

        public FrmControlCambios() {
            InitializeComponent();
            bitacoraBLL = new BitacoraBLL();
            cambios = bitacoraBLL.traerTodaBitacoraCambios();

            dataGridView1.AllowUserToAddRows = false;
            dataGridView1.AllowUserToDeleteRows = false;
            dataGridView1.AllowUserToResizeRows = false;
            dataGridView1.RowHeadersWidthSizeMode = DataGridViewRowHeadersWidthSizeMode.DisableResizing;
            dataGridView1.ColumnHeadersHeightSizeMode = DataGridViewColumnHeadersHeightSizeMode.DisableResizing;
            dataGridView1.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill;
            dataGridView1.ReadOnly = true;
            dataGridView1.SelectionMode = DataGridViewSelectionMode.FullRowSelect;

            DataGridViewButtonColumn restoreButton = new DataGridViewButtonColumn();
            restoreButton.Name = "restaurar";
            restoreButton.Text = "Restaurar";
            restoreButton.UseColumnTextForButtonValue = true;

            if (dataGridView1.Columns["restaurar"] == null) {
                dataGridView1.Columns.Insert(0, restoreButton);
            }

            actualizarIdioma();
            enlazarCambios();
        }

        private void enlazarCambios() {
            dataGridView1.DataSource = cambios;
            configurarColumnasGrilla();
        }

        private void recargarCambios() {
            cambios = bitacoraBLL.traerTodaBitacoraCambios();
            enlazarCambios();
        }

        private void configurarColumnasGrilla() {
            if (dataGridView1.Columns["restaurar"] == null) {
                return;
            }

            string[] ocultas = { "id", "pass", "dvh", "bloqueado", "idioma", "nomUsuVigente" };
            foreach (string col in ocultas) {
                if (dataGridView1.Columns[col] != null) {
                    dataGridView1.Columns[col].Visible = false;
                }
            }

            if (dataGridView1.Columns["tipoOperacion"] != null) {
                dataGridView1.Columns["tipoOperacion"].HeaderText = "Operación";
                dataGridView1.Columns["tipoOperacion"].DisplayIndex = 1;
            }
            if (dataGridView1.Columns["descripcion"] != null) {
                dataGridView1.Columns["descripcion"].HeaderText = "Qué se restaurará";
                dataGridView1.Columns["descripcion"].DisplayIndex = 2;
                dataGridView1.Columns["descripcion"].AutoSizeMode = DataGridViewAutoSizeColumnMode.Fill;
            }
            if (dataGridView1.Columns["fecha"] != null) {
                dataGridView1.Columns["fecha"].HeaderText = "Fecha del cambio";
                dataGridView1.Columns["fecha"].DisplayIndex = 3;
            }
            if (dataGridView1.Columns["dni"] != null) {
                dataGridView1.Columns["dni"].HeaderText = "DNI";
                dataGridView1.Columns["dni"].DisplayIndex = 4;
            }
            if (dataGridView1.Columns["nomUsu"] != null) {
                dataGridView1.Columns["nomUsu"].HeaderText = "Usuario";
            }
            if (dataGridView1.Columns["nombre"] != null) {
                dataGridView1.Columns["nombre"].HeaderText = "Nombre";
            }
            if (dataGridView1.Columns["apellido"] != null) {
                dataGridView1.Columns["apellido"].HeaderText = "Apellido";
            }
            if (dataGridView1.Columns["email"] != null) {
                dataGridView1.Columns["email"].HeaderText = "Email";
            }
            if (dataGridView1.Columns["telefono"] != null) {
                dataGridView1.Columns["telefono"].HeaderText = "Teléfono";
            }
        }

        private void btnBuscarCambios_Click(object sender, EventArgs e) {
            StringBuilder builder = new StringBuilder();
            if (txtNomUsu.Text.Length > 0) builder.Append($@"nomUsu = '{txtNomUsu.Text.Replace("'", "''")}'");
            if (txtDNI.Text.Length > 0) {
                builder.Append($@"{(builder.Length > 0 ? " AND " : "")}dni LIKE '{txtDNI.Text.Replace("'", "''")}%'");
            }
            if (txtNombre.Text.Length > 0) {
                builder.Append($@"{(builder.Length > 0 ? " AND " : "")}nombre LIKE '{txtNombre.Text.Replace("'", "''")}%'");
            }
            if (txtApellido.Text.Length > 0) {
                builder.Append($@"{(builder.Length > 0 ? " AND " : "")}apellido LIKE '{txtApellido.Text.Replace("'", "''")}%'");
            }

            if (builder.Length == 0) {
                enlazarCambios();
                return;
            }

            DataRow[] rows = cambios.Select(builder.ToString());
            dataGridView1.DataSource = (rows.Length > 0) ? rows.CopyToDataTable() : null;
            configurarColumnasGrilla();
        }

        private void FrmControlCambios_Load(object sender, EventArgs e) {
            enlazarCambios();
        }

        private void dataGridView1_CellClick(object sender, DataGridViewCellEventArgs e) {
            if (e.RowIndex < 0 || dataGridView1.Columns[e.ColumnIndex].Name != "restaurar") {
                return;
            }

            DataGridViewRow fila = dataGridView1.Rows[e.RowIndex];
            string descripcion = fila.Cells["descripcion"]?.Value?.ToString() ?? "versión anterior";
            string tipo = fila.Cells["tipoOperacion"]?.Value?.ToString() ?? "";

            string confirmacion = $"¿Confirma restaurar este cambio?\n\nOperación: {tipo}\n{descripcion}";
            if (DialogResult.OK != mensajeria.mostrarConfirmacion(confirmacion, "Restaurar usuario", MessageBoxButtons.OKCancel, MessageBoxIcon.Question)) {
                cambios = bitacoraBLL.traerTodaBitacoraCambios();
                return;
            }

            if (!int.TryParse(fila.Cells["id"]?.Value?.ToString(), out int idCambio)) {
                mensajeria.mostrarMensaje("No se pudo identificar el registro de cambio.");
                return;
            }

            string resultado = bitacoraBLL.restaurarCambioUsuario(idCambio);
            mensajeria.mostrarMensaje(resultado);
            recargarCambios();
        }

        public void actualizarIdioma() {
            string codigoIdioma = SingletonSesion.getInstance.getIdiomaActual();
            Traductor traductor = new Traductor("ProyectoTC2023.FrmControlCambios", typeof(FrmControlCambios), codigoIdioma);
            foreach (Control control in this.Controls) {
                traductor.ActualizarIdioma(control);
            }
            var _resourceManager = new ResourceManager("ProyectoTC2023.FrmControlCambios", typeof(FrmControlCambios).Assembly);
            this.Text = _resourceManager.GetString("FrmControlCambios");
        }
    }
}