using CUL.Entidades;
using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using Servicios.Metodos;
using System.Collections;
using static System.Windows.Forms.VisualStyles.VisualStyleElement;
using System.Runtime.InteropServices;
using System.Security.Cryptography;
using System.Runtime.Remoting.Messaging;
using System.Windows.Forms;
using System.Reflection;

namespace DAL.Metodos {
    public class ManejaDbBitacora {
        private readonly string _connectionString = DbConfig.Instance.ConnectionString;
        private StoredProcedureHelper storedProcedureHelper = new StoredProcedureHelper();

        public List<MensajeEvento> lookupMensajesBitacoraEventos(Dictionary<string, string> parametros) {
            List<MensajeEvento> resultado = new List<MensajeEvento>();
            try {
                using (SqlConnection connection = new SqlConnection(_connectionString)) {
                    SqlCommand command = new SqlCommand("lookupMensajesBitacora", connection);
                    command.CommandType = CommandType.StoredProcedure;
                    foreach (KeyValuePair<string, string> entry in parametros) {
                        command.Parameters.AddWithValue(entry.Key, string.IsNullOrEmpty(entry.Value) ? (object)DBNull.Value : entry.Value);
                    }
                    connection.Open();
                    SqlDataReader reader = command.ExecuteReader();
                    if (reader.HasRows) {
                        while (reader.Read()) {
                            MensajeEvento mensaje = new MensajeEvento();
                            mensaje.id = reader.GetInt32(reader.GetOrdinal("id")).ToString();
                            mensaje.contenido = parsearEvento(reader.GetString(reader.GetOrdinal("contenido")));
                            mensaje.usuario = reader.GetString(reader.GetOrdinal("usuario"));
                            mensaje.fecha = reader.GetDateTime(reader.GetOrdinal("fecha"));
                            mensaje.modulo = parsearModulo(reader.GetString(reader.GetOrdinal("modulo")));
                            mensaje.criticidad = Convert.ToInt32(reader.GetValue(reader.GetOrdinal("criticidad")));

                            resultado.Add(mensaje);
                        }
                    }
                    reader.Close();
                }
            } catch (Exception ex) {
                Console.WriteLine("An error occurred: " + ex.Message);
            }
            return resultado;
        }
        public DataTable lookupMensajesBitacoraCambios() {
            DataTable resultado = new DataTable();
            try {
                using (SqlConnection connection = new SqlConnection(_connectionString)) {
                    connection.Open();
                    const string sql = @"
                        SELECT id, tipoOperacion, descripcion, fecha, dni, nomUsu, nombre, apellido,
                               email, telefono, nomUsuVigente, bloqueado, idioma, pass, dvh
                        FROM CambiosUsuarios
                        ORDER BY TRY_CONVERT(datetime, fecha, 120) DESC, id DESC";
                    SqlDataAdapter adapter = new SqlDataAdapter(sql, connection);
                    adapter.Fill(resultado);
                }
            } catch (Exception ex) {
                Console.WriteLine("An error occurred: " + ex.Message);
            }
            return resultado;
        }

        public (bool ok, string mensaje) restaurarCambioUsuario(int idCambio) {
            try {
                using (SqlConnection connection = new SqlConnection(_connectionString)) {
                    SqlCommand command = new SqlCommand("RestaurarUsuarioDesdeCambio", connection);
                    command.CommandType = CommandType.StoredProcedure;
                    command.Parameters.AddWithValue("@idCambio", idCambio);
                    SqlParameter resultParam = new SqlParameter("@Result", SqlDbType.Int) {
                        Direction = ParameterDirection.Output
                    };
                    SqlParameter mensajeParam = new SqlParameter("@Mensaje", SqlDbType.NVarChar, 500) {
                        Direction = ParameterDirection.Output
                    };
                    command.Parameters.Add(resultParam);
                    command.Parameters.Add(mensajeParam);
                    connection.Open();
                    command.ExecuteNonQuery();
                    int codigo = resultParam.Value != DBNull.Value ? Convert.ToInt32(resultParam.Value) : 0;
                    string mensaje = mensajeParam.Value != DBNull.Value ? mensajeParam.Value.ToString() : string.Empty;
                    return (codigo == 1, mensaje);
                }
            } catch (Exception ex) {
                return (false, ex.Message);
            }
        }

        public void crearEntradaBitacora(MensajeEvento mensaje) {
            try {
                using (SqlConnection connection = new SqlConnection(_connectionString)) {
                    SqlCommand command = new SqlCommand("INSERT INTO Bitacora (contenido, fecha, usuario, criticidad, modulo) VALUES (@contenido, @fecha, @usuario, @criticidad, @modulo)", connection);
                    command.Parameters.AddWithValue("@contenido", mensaje.contenido);
                    command.Parameters.AddWithValue("@fecha", mensaje.fecha);
                    command.Parameters.AddWithValue("@usuario", mensaje.usuario);
                    command.Parameters.AddWithValue("@criticidad", mensaje.criticidad);
                    command.Parameters.AddWithValue("@modulo", mensaje.modulo.ToString());

                    connection.Open();
                    command.ExecuteNonQuery();
                }
            } catch (Exception ex) {
                Console.WriteLine("An error occurred: " + ex.Message);
            }
        }

        public List<MensajeEvento> traerTodaBitacoraEventos() {
            List<MensajeEvento> list = new List<MensajeEvento>();
            using (SqlConnection connection = new SqlConnection(_connectionString)) {
                SqlCommand command = new SqlCommand("SELECT * FROM Bitacora ORDER BY fecha DESC", connection);

                connection.Open();
                SqlDataReader reader = command.ExecuteReader();
                while (reader.Read()) {
                    MensajeEvento mensaje = new MensajeEvento {
                        id = reader.GetInt32(reader.GetOrdinal("id")).ToString(),
                        contenido = parsearEvento(reader.GetString(reader.GetOrdinal("contenido"))),
                        usuario = reader.GetString(reader.GetOrdinal("usuario")),
                        fecha = reader.GetDateTime(reader.GetOrdinal("fecha")),
                        modulo = parsearModulo(reader.GetString(reader.GetOrdinal("modulo"))),
                        criticidad = Convert.ToInt32(reader.GetValue(reader.GetOrdinal("criticidad")))
                    };
                    list.Add(mensaje);
               }
                reader.Close();
            }            
            return list;
        }

        static private Modulo parsearModulo(string moduloIn) {
            if(Enum.TryParse(moduloIn, true, out Modulo moduloOut)){
                return moduloOut;
            } else {
                throw new ArgumentException($"Valor de módulo inválido: {moduloIn}");
            }
        }
        static private EventoEnum parsearEvento(string eventoIn) {
            if (Enum.TryParse(eventoIn, true, out EventoEnum eventoOut)) {
                return eventoOut;
            } else {
                throw new ArgumentException($"Valor de evento inválido: {eventoIn}");
            }
        }    
    }
}
