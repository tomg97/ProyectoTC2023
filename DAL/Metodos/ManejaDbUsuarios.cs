using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using CUL.Entidades;
using Servicios.Interfaces;
using Servicios.Metodos;

namespace DAL.Metodos {
    public class ManejaDbUsuarios : IDVDAL<Usuario> {
        private readonly string _connectionString = DbConfig.Instance.ConnectionString;
        private StoredProcedureHelper storedProcedureHelper = new StoredProcedureHelper();
        public int authUsuario(Usuario usuario) {
            int resultado = -1;

            using (SqlConnection connection = new SqlConnection(_connectionString)) {
                SqlCommand command = new SqlCommand("AutenticarUsuario", connection);
                command.CommandType = CommandType.StoredProcedure;
                command.Parameters.AddWithValue("@nomUsu", usuario.nomUsu);
                command.Parameters.AddWithValue("@pass", usuario.pass);
                command.Parameters.Add("@Result", SqlDbType.Int).Direction = ParameterDirection.Output;

                connection.Open();
                command.ExecuteNonQuery();
                resultado = Convert.ToInt32(command.Parameters["@Result"].Value);
            }
            return resultado;
        }
        public int lookupUsuario(string nomUsu) {
            int resultado = -1;
            try {
                using (SqlConnection connection = new SqlConnection(_connectionString)) {
                    SqlCommand command = new SqlCommand("LookupUsuario", connection);
                    command.CommandType = CommandType.StoredProcedure;
                    command.Parameters.AddWithValue("@nomUsu", nomUsu);
                    command.Parameters.Add("@Result", SqlDbType.Int).Direction = ParameterDirection.Output;

                    connection.Open();
                    command.ExecuteNonQuery();
                    resultado = Convert.ToInt32(command.Parameters["@Result"].Value);
                }
            } catch (Exception ex) {
                Console.WriteLine("An error occurred: " + ex.Message);
            }
            return resultado;
        }
        public Usuario devolverUsuarioNomUsu(string nomUsu) {
            // int resultado = -1;
            Usuario resultado = new Usuario();
            try {
                using (SqlConnection connection = new SqlConnection(_connectionString)) {
                    SqlCommand command = new SqlCommand("SELECT * FROM Usuarios WHERE nomUsu = @nomUsu", connection);

                    command.Parameters.AddWithValue("@nomUsu", nomUsu);

                    connection.Open();
                    SqlDataReader reader = command.ExecuteReader();
                    while (reader.Read()) {
                        resultado = storedProcedureHelper.crearObjetoDeDataReader<Usuario>(reader);
                    }
                    reader.Close();
                }
            } catch (Exception ex) {
                Console.WriteLine("An error occurred: " + ex.Message);
            }
            return resultado;
        }
        private Usuario devolverUsuarioDni(string dni) {
            // int resultado = -1;
            Usuario resultado = new Usuario();
            try {
                using (SqlConnection connection = new SqlConnection(_connectionString)) {
                    SqlCommand command = new SqlCommand("SELECT * FROM Usuarios WHERE dni = @dni", connection);

                    command.Parameters.AddWithValue("@dni", dni);

                    connection.Open();
                    SqlDataReader reader = command.ExecuteReader();
                    while (reader.Read()) {
                        resultado = storedProcedureHelper.crearObjetoDeDataReader<Usuario>(reader);
                    }
                    reader.Close();
                }
            } catch (Exception ex) {
                Console.WriteLine("An error occurred: " + ex.Message);
            }
            return resultado;
        }
        public string crearUsuario(Usuario usuario) {
            using (SqlConnection connection = new SqlConnection(_connectionString)) {
                SqlCommand command = new SqlCommand("CrearUsuario", connection);
                command.CommandType = CommandType.StoredProcedure;
                command.Parameters.AddWithValue("@nomUsu", usuario.nomUsu);
                command.Parameters.AddWithValue("@pass", usuario.pass);
                command.Parameters.AddWithValue("@nombre", usuario.nombre);
                command.Parameters.AddWithValue("@apellido", usuario.apellido);
                command.Parameters.AddWithValue("@email", usuario.email);
                command.Parameters.AddWithValue("@telefono", usuario.telefono);
                command.Parameters.AddWithValue("@dni", usuario.dni);
                command.Parameters.AddWithValue("@dvh", calcularDVH(usuario));
                connection.Open();
                command.ExecuteNonQuery();
            }
            actualizarDVV();
            return "Usuario ha sido creado.";
        }
        public int modificarNombreUsuario(string usuNuevo, Usuario usuViejo) {
            int resultado = -1;
            string usuViejoString = usuViejo.nomUsu;
            usuViejo.nomUsu = usuNuevo;
            using (SqlConnection connection = new SqlConnection(_connectionString)) {

                SqlCommand command = new SqlCommand("ModificarNombreUsuario", connection);
                command.CommandType = CommandType.StoredProcedure;
                command.Parameters.AddWithValue("@usuNuevo", usuNuevo);
                command.Parameters.AddWithValue("@usuViejo", usuViejoString);
                command.Parameters.AddWithValue("@dvh", calcularDVH(usuViejo));
                command.Parameters.Add("@Result", SqlDbType.Int).Direction = ParameterDirection.Output;

                connection.Open();
                command.ExecuteNonQuery();
                resultado = Convert.ToInt32(command.Parameters["@Result"].Value);
            }
            guardarPermisos(usuViejo);
            actualizarDVV();
            return resultado;
        }
        public List<Usuario> getUsuariosBloqueados() {
            List<Usuario> usuariosBloqueados = new List<Usuario>();
            try {
                using (SqlConnection connection = new SqlConnection(_connectionString)) {
                    SqlCommand command = new SqlCommand("GetUsuariosBloqueados", connection);
                    command.CommandType = CommandType.StoredProcedure;
                    connection.Open();
                    SqlDataReader reader = command.ExecuteReader();
                    while (reader.Read()) {
                        Usuario usuario = storedProcedureHelper.crearObjetoDeDataReader<Usuario>(reader);
                        usuariosBloqueados.Add(usuario);
                    }
                    reader.Close();
                }
            } catch (Exception ex) {
                Console.WriteLine("An error occurred: " + ex.Message);
            }
            return usuariosBloqueados;
        }
        public void desbloquearUsuario(string usuario) {
            try {
                using (SqlConnection connection = new SqlConnection(_connectionString)) {
                    SqlCommand command = new SqlCommand("DesbloquearUsuario", connection);
                    command.CommandType = CommandType.StoredProcedure;
                    command.Parameters.AddWithValue("@nomUsu", usuario);

                    connection.Open();
                    command.ExecuteNonQuery();
                }
            } catch (Exception ex) {
                Console.WriteLine("An error occurred: " + ex.Message);
            }
        }
        public int cambioContraseña(string passActual, string passNueva) {
            int resultado = -1;
            try {
                using (SqlConnection connection = new SqlConnection(_connectionString)) {
                    SqlCommand command = new SqlCommand("CambioContraseña", connection);
                    command.CommandType = CommandType.StoredProcedure;
                    Usuario usuario = devolverUsuarioNomUsu(SingletonSesion.getInstance.getUsuarioActual().nomUsu);
                    command.Parameters.AddWithValue("@nomUsu", usuario.nomUsu);
                    command.Parameters.AddWithValue("@pass", passActual);
                    command.Parameters.AddWithValue("@passNueva", passNueva);
                    usuario.pass = passNueva;
                    command.Parameters.AddWithValue("@dvh", calcularDVH(usuario)); 
                    command.Parameters.Add("@Result", SqlDbType.Int).Direction = ParameterDirection.Output;

                    connection.Open();
                    command.ExecuteNonQuery();
                    resultado = Convert.ToInt32(command.Parameters["@Result"].Value);
                    actualizarDVV();
                }
            } catch (Exception ex) {
                Console.WriteLine("An error occurred: " + ex.Message);
            }
            
            return resultado;
        }
        public List<Usuario> traerTodosUsuarios() {
            List<Usuario> usuarios = new List<Usuario>();
            try {
                using (SqlConnection connection = new SqlConnection(_connectionString)) {
                    SqlCommand command = new SqlCommand("TraerTodosUsuarios", connection);
                    command.CommandType = CommandType.StoredProcedure;
                    connection.Open();
                    SqlDataReader reader = command.ExecuteReader();
                    while (reader.Read()) {
                        Usuario usuario = storedProcedureHelper.crearObjetoDeDataReader<Usuario>(reader);
                        usuarios.Add(usuario);
                    }
                    reader.Close();
                }
            } catch (Exception ex) {
                Console.WriteLine("An error occurred: " + ex.Message);
            }
            return usuarios;
        }
        public void modificarUsuario(Usuario usuarioAModificar, string dni) {
            Usuario usuarioActual = new Usuario();
            usuarioActual = devolverUsuarioDni(dni);
            ManejaDbPerfil manejaPerfil = new ManejaDbPerfil();
            manejaPerfil.FillUserComponents(usuarioAModificar);
            usuarioAModificar.pass = usuarioActual.pass;
            using (SqlConnection connection = new SqlConnection(_connectionString)) {
                SqlCommand cmd = new SqlCommand(
                    $"UPDATE Usuarios SET nombre = '{usuarioAModificar.nombre}'," +
                    $"apellido = '{usuarioAModificar.apellido}'," +
                    $"telefono = {usuarioAModificar.telefono}," +
                    $"dni = '{usuarioAModificar.dni}'," +
                    $"nomUsu = '{usuarioAModificar.nomUsu}'," +
                    $"email = '{usuarioAModificar.email}', " +
                    $"dvh = '{calcularDVH(usuarioAModificar)}' " + 
                    $"WHERE dni = '{dni}' ", connection);
                connection.Open();
                cmd.ExecuteNonQuery();
            }
            string dvh = calcularDVH(usuarioAModificar);
            usuarioAModificar.permisos = usuarioActual.permisos;
            guardarPermisos(usuarioAModificar);   
            actualizarDVV(); 
        }
        public void guardarPermisos(Usuario usuario) {
            try {
                using (SqlConnection connection = new SqlConnection(_connectionString)) {
                    SqlCommand command = new SqlCommand("GuardarPerfilPaso1", connection);
                    command.CommandType = CommandType.StoredProcedure;
                    command.Parameters.AddWithValue("@nomUsu", usuario.nomUsu);
                    connection.Open();
                    command.ExecuteNonQuery();
                    foreach (var item in usuario.permisos) {
                        command = new SqlCommand("GuardarPerfilPaso2", connection);
                        command.CommandType = CommandType.StoredProcedure;
                        command.Parameters.AddWithValue("@nomUsu", usuario.nomUsu);
                        command.Parameters.AddWithValue("@idPermiso", item.id);
                        command.ExecuteNonQuery();
                    }
                }
                actualizarDVV();
            } catch (Exception ex) {
                Console.WriteLine("An error occurred: " + ex.Message);
            }
        }


        public string calcularDVH(Usuario usuario) {
            StringBuilder sb = new StringBuilder();
            sb.Append(usuario.nomUsu);
            sb.Append(usuario.pass);
            sb.Append(usuario.nombre);
            sb.Append(usuario.apellido);
            sb.Append(usuario.email);
            sb.Append(usuario.telefono);
            sb.Append(usuario.dni);

            return ServicioDV.obtenerDV(sb.ToString());
        }

        public string calcularDVV(List<Usuario> lista) {
            return lista.Aggregate<Usuario, String>("", (a, b) => ServicioDV.obtenerDV(a + b.dvh));
        }

        public void actualizarDVV() {
            try {
                using (SqlConnection connection = new SqlConnection(_connectionString)) {
                    SqlCommand command = new SqlCommand("UPDATE DVV SET dvv = @dvv WHERE nombreTabla = 'Usuarios'", connection);
                    command.Parameters.AddWithValue("@dvv", calcularDVV(traerTodosUsuarios()));
                    connection.Open();
                    command.ExecuteNonQuery();
                }

            } catch (Exception ex) {
                Console.WriteLine("An error occurred: " + ex.Message);
            }
        }

        public void actualizarTodosDV() {
            List<Usuario> usuarios = traerTodosUsuarios();

            using (SqlConnection connection = new SqlConnection(_connectionString)) {
                SqlCommand command = new SqlCommand("UPDATE Usuarios SET dvh = @dvh WHERE nomUsu = @nomUsu", connection);
                command.Parameters.Add("@dvh", SqlDbType.VarChar);
                command.Parameters.Add("@nomUsu", SqlDbType.VarChar);

                connection.Open();

                foreach (var u in usuarios) {
                    u.dvh = calcularDVH(u);
                    command.Parameters["@dvh"].Value = u.dvh;
                    command.Parameters["@nomUsu"].Value = u.nomUsu;
                    command.ExecuteNonQuery();
                }
            }
        }

        public string obtenerDVV() {
            String dvv = "";
            try {                
                using (SqlConnection connection = new SqlConnection(_connectionString)) {
                    SqlCommand command = new SqlCommand("SELECT dvv FROM DVV WHERE nombreTabla = 'Usuarios'", connection);
                    connection.Open();
                    dvv = command.ExecuteScalar().ToString();
                }
            } catch (Exception ex) {
                Console.WriteLine("An error occurred: " + ex.Message);
            }
            return dvv;
        }
    }
}

