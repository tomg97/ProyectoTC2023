# -*- coding: utf-8 -*-
"""Contenido del manual de ayuda de ComercializAR (borrador v3).

Marcas admitidas en los textos (las interpreta generar_manual_v3.py):
    [[texto]]    nombre tal como aparece en pantalla -> negrita
    `texto`      identificador, archivo o ruta -> fuente monoespaciada
    {ref:clave}  referencia a otra seccion -> "seccion N"

Cada seccion corresponde a una pantalla del sistema. Tipos de bloque:
    ("p", texto)                      parrafo
    ("h2", texto)                     subtitulo
    ("lista", [textos])               lista con vinetas
    ("pasos", [textos])               lista numerada
    ("captura", epigrafe)             recuadro reservado para una captura de pantalla
    ("campos", [(campo, descripcion)])
    ("acciones", [(accion, que hace)])   "que hace" puede ser una lista de parrafos
    ("tabla", encabezados, anchos_cm, filas)
    ("nota", texto) / ("importante", texto)
"""

SIN_SESION = "“No se detecta un usuario loggeado. Se debe ingresar al sistema”"

PORTADA = {
    "subtitulo": "Guía operativa pantalla por pantalla",
    "datos": [
        ("Versión", "2.0 (borrador para revisión)"),
        ("Aplicación", "ComercializAR, aplicación de escritorio para Windows (WinForms / .NET Framework 4.7.2)"),
        ("Alcance", "Inicio de sesión, administración, maestros, ventas, compras y reportes"),
        ("Destinatarios", "Usuarios operativos y administradores del sistema"),
    ],
}

INTRO = {
    "titulo": "Acerca de este manual",
    "bloques": [
        ("p", "Este manual explica cómo usar ComercializAR. Cada sección corresponde a una pantalla del sistema "
              "y describe todas las acciones que se pueden realizar en ella."),
        ("h2", "Cómo está organizada cada sección"),
        ("lista", [
            "Una ficha inicial indica cómo se llega a la pantalla, qué permiso se necesita para verla y el nombre "
            "del formulario en el código del proyecto.",
            "Una imagen de la pantalla.",
            "La tabla [[Campos]], cuando la pantalla tiene datos para completar.",
            "La tabla [[Acciones]], con una fila por cada botón u operación disponible.",
            "Notas y advertencias sobre el comportamiento de la pantalla.",
        ]),
        ("h2", "Convenciones"),
        ("tabla", ("Así se escribe", "Qué indica"), (5.0, 11.0), [
            ("[[Realizar Pago]]", "Nombre de un botón, menú, campo o grupo, tal como aparece en pantalla."),
            ("[[Admin]] → [[Usuarios]]", "Ruta de menú: abra el menú [[Admin]] y elija la opción [[Usuarios]]."),
            ("“Logout exitoso”", "Mensaje que muestra el sistema."),
            ("`ventas_select`", "Nombre de un permiso, de un archivo o de una carpeta."),
        ], ()),
        ("h2", "Conceptos generales"),
        ("tabla", ("Concepto", "Descripción"), (4.2, 11.8), [
            ("Sesión", "Para operar hay que ingresar con nombre de usuario y contraseña. Si se entra sin sesión, "
                       "las pantallas se pueden abrir pero las operaciones responden " + SIN_SESION + "."),
            ("Patentes y familias", "Una patente es un permiso individual, por ejemplo `ventas_facturar`. Una familia "
                                    "es un conjunto de patentes y de otras familias. A cada usuario se le asignan "
                                    "patentes, familias o ambas."),
            ("Menús según permisos", "Con la sesión iniciada, la ventana principal solo muestra las opciones de menú "
                                     "para las que el usuario tiene permiso."),
            ("Bloqueo de usuario", "Después de tres contraseñas incorrectas seguidas el usuario queda bloqueado, "
                                   "hasta que un administrador lo desbloquee."),
            ("Idioma", "La interfaz está disponible en español y en inglés. El idioma se elige en la pantalla de "
                       "inicio de sesión."),
            ("Bitácora", "El sistema registra los eventos relevantes (ingresos, ventas, cambios) con usuario, fecha, "
                         "módulo y criticidad."),
            ("Dígito verificador", "Control de integridad de los datos. Al iniciar, el sistema verifica que la base "
                                   "de datos no haya sido alterada por fuera de la aplicación."),
        ]),
        ("h2", "Circuito de ventas"),
        ("pasos", [
            "Arme el carrito y asigne el DNI del cliente en [[Ventas]] → [[Seleccion Y Carrito]] ({ref:ventas}).",
            "Registre al cliente, si es nuevo, y cargue los datos de pago ({ref:clientes}).",
            "Genere la factura en [[Ventas]] → [[Facturar]] ({ref:facturar}).",
            "Despache la factura en [[Ventas]] → [[Despachar]] ({ref:despachar}).",
        ]),
        ("h2", "Circuito de compras"),
        ("pasos", [
            "Cree la solicitud de cotización en [[Compras]] → [[Solicitud Cotizacion]] ({ref:cotizacion}). "
            "Si el proveedor no existe, regístrelo desde esa misma pantalla ({ref:proveedor}).",
            "Genere la orden de compra en [[Compras]] → [[Orden de Compra]] ({ref:orden}).",
            "Registre el pago en [[Compras]] → [[Pagar Orden Compra]] ({ref:pago}).",
            "Reciba la mercadería en [[Compras]] → [[Recepcion Productos]] ({ref:recepcion}).",
        ]),
    ],
}

SECCIONES = [
    # ------------------------------------------------------------------ 1
    {
        "clave": "login",
        "titulo": "Inicio de sesión",
        "ficha": [
            ("Cómo se accede", "Se abre al iniciar la aplicación. También aparece al elegir [[Archivo]] → [[Login]] "
                               "o [[Archivo]] → [[Logout]] en la ventana principal."),
            ("Permiso requerido", "Ninguno."),
            ("Formulario", "`LoginForm`"),
        ],
        "bloques": [
            ("p", "Permite ingresar al sistema con un usuario y una contraseña, y elegir el idioma de la interfaz."),
            ("captura", "Pantalla de inicio de sesión"),
            ("h2", "Campos"),
            ("campos", [
                ("Nombre de Usuario", "Nombre de usuario asignado por el administrador."),
                ("Contraseña", "Contraseña del usuario."),
                ("Idioma", "Idioma de la interfaz: español o inglés."),
            ]),
            ("h2", "Acciones"),
            ("acciones", [
                ("Login", [
                    "Valida el usuario y la contraseña. Si son correctos, abre la ventana principal con los menús "
                    "que corresponden a los permisos del usuario.",
                    "Si falta completar algún campo, el sistema lo avisa. Si el ingreso falla, el mensaje indica "
                    "el motivo: “Usuario” (el usuario no existe), “Contraseña” (la contraseña es incorrecta), "
                    "“Bloqueado” (el usuario está bloqueado) o “Sesion previamente iniciada.”.",
                ]),
                ("Continuar sin sesión", "Abre la ventana principal sin identificar al usuario. Se muestran todos los "
                                         "menús, pero las operaciones que requieren sesión responden " + SIN_SESION + "."),
                ("Aplicar", "Aplica a la interfaz el idioma elegido en [[Idioma]]. Al elegir un valor en la lista, "
                            "el sistema muestra “Idioma seleccionado” seguido del idioma."),
            ]),
            ("importante", "Después de tres contraseñas incorrectas seguidas el usuario queda bloqueado. Un "
                           "administrador puede desbloquearlo desde [[Admin]] → [[Usuarios]] ({ref:admin_usuarios}). "
                           "El contador de intentos vuelve a cero con cada ingreso correcto."),
        ],
    },
    # ------------------------------------------------------------------ 2
    {
        "clave": "principal",
        "titulo": "Ventana principal",
        "ficha": [
            ("Cómo se accede", "Se abre después de [[Login]] o de [[Continuar sin sesión]]."),
            ("Permiso requerido", "Ninguno. Cada opción de menú tiene su propio permiso."),
            ("Formulario", "`FormMain`"),
        ],
        "bloques": [
            ("p", "Es la ventana que contiene a todas las demás. Las pantallas se abren dentro de ella y se pueden "
                  "tener varias abiertas al mismo tiempo. El título de la ventana es [[ComercializAR]]."),
            ("captura", "Ventana principal con la barra de menús"),
            ("h2", "Menú Archivo"),
            ("acciones", [
                ("Login", "Cierra la ventana principal y vuelve a la pantalla de inicio de sesión ({ref:login})."),
                ("Logout", "Cierra la sesión del usuario, muestra “Logout exitoso” y vuelve a la pantalla de inicio de "
                           "sesión. Si no hay una sesión iniciada, no hace nada."),
                ("Salir", "Cierra la aplicación."),
            ]),
            ("h2", "Resto de los menús"),
            ("p", "Con la sesión iniciada, cada opción se muestra solo si el usuario tiene el permiso indicado."),
            ("tabla", ("Menú", "Opción", "Permiso", "Qué abre"), (2.2, 3.9, 4.4, 5.5), [
                ("Admin", "Usuarios", "`admin_usuarios`", "Alta, cambio de nombre y desbloqueo de usuarios ({ref:admin_usuarios})."),
                ("Admin", "Idiomas", "`admin_idiomas`", "Sin función en esta versión: la opción no abre ninguna pantalla."),
                ("Admin", "Backup", "`admin_backup`", "Copia de seguridad y restauración ({ref:backup})."),
                ("Admin", "Bitacora", "`admin_bitacora`", "Bitácora de eventos ({ref:bitacora})."),
                ("Admin", "Control Cambios", "`admin_bitacora`", "Historial de cambios de usuarios ({ref:cambios})."),
                ("Maestros", "Productos", "`maestros_productos`", "Mantenimiento de productos ({ref:maestros})."),
                ("Maestros", "Clientes", "`maestros_clientes`", "Mantenimiento de clientes ({ref:maestros})."),
                ("Maestros", "Usuarios", "`maestros_usuarios`", "Mantenimiento de usuarios en maestro ({ref:maestros})."),
                ("Usuario", "—", "`usuario`", "Cambio de clave y asignación de permisos ({ref:usuario})."),
                ("Ventas", "Seleccion Y Carrito", "`ventas_select`", "Armado del carrito ({ref:ventas})."),
                ("Ventas", "Facturar", "`ventas_facturar`", "Facturación de ventas ({ref:facturar})."),
                ("Ventas", "Despachar", "`ventas_despachar`", "Despacho de facturas ({ref:despachar})."),
                ("Compras", "Solicitud Cotizacion", "`compras_solicitar`", "Solicitud de cotización ({ref:cotizacion})."),
                ("Compras", "Orden de Compra", "`compras_cotizar`", "Orden de compra ({ref:orden})."),
                ("Compras", "Registro Proveedor", "`compras_registroProveedor`", "Alta de proveedor ({ref:proveedor})."),
                ("Compras", "Pagar Orden Compra", "`compras_pagar`", "Pago de órdenes de compra ({ref:pago})."),
                ("Compras", "Recepcion Productos", "`compras_almacenista`", "Recepción de mercadería ({ref:recepcion})."),
                ("Reportes", "—", "`reportes`", "Reportes de ventas y compras ({ref:reportes})."),
                ("Ayuda", "—", "Ninguno", "Abre este manual en formato PDF desde el inicio."),
            ], (0, 1)),
            ("nota", "Con la sesión iniciada, el menú [[Admin]] solo se muestra si el usuario tiene al menos uno de: "
                     "`admin_usuarios`, `admin_idiomas`, `admin_backup` o `admin_bitacora`. "
                     "Cada opción de [[Admin]] se oculta por separado cuando falta su permiso (por ejemplo, "
                     "[[Usuarios]] requiere `admin_usuarios`)."),
            ("nota", "El menú [[Maestros]] aparece si el usuario tiene al menos uno de `maestros_productos`, "
                     "`maestros_clientes` o `maestros_usuarios`. En la versión actual, si el menú está visible "
                     "se listan las tres opciones aunque solo tenga uno de esos permisos. Ya no existe "
                     "[[Proveedores]] en [[Maestros]]; el alta de proveedores está en [[Compras]] → "
                     "[[Registro Proveedor]]."),
            ("nota", "Los menús [[Ventas]] y [[Compras]] se ocultan por completo cuando el usuario no tiene ninguno "
                     "de los permisos de ese grupo. Dentro de [[Compras]], cada subopción depende de su permiso "
                     "(`compras_solicitar`, `compras_cotizar`, `compras_registroProveedor`, `compras_pagar` o "
                     "`compras_almacenista`)."),
            ("nota", "Los permisos se cargan al abrir la ventana principal. Si le asignan permisos nuevos mientras "
                     "tiene la sesión abierta, cierre la sesión y vuelva a ingresar para verlos."),
            ("h2", "Ayuda"),
            ("p", "El menú [[Ayuda]] abre el archivo `Manual_de_ayuda_ComercializAR.pdf`, que debe estar en la misma "
                  "carpeta que el ejecutable. Si el archivo no está, el sistema muestra “No se encontró el manual de "
                  "ayuda” seguido de la ruta donde lo buscó."),
            ("p", "En cualquier pantalla del sistema puede presionar [[F1]] para abrir el manual directamente en la "
                  "sección que corresponde a esa pantalla (por ejemplo, en [[Ventas]] → [[Seleccion Y Carrito]] abre "
                  "la sección 10)."),
            ("h2", "Verificación de integridad al iniciar"),
            ("p", "Al abrirse, la ventana principal verifica la integridad de la base de datos. Si encuentra "
                  "inconsistencias y el usuario tiene el permiso `admin_backup`, abre la pantalla "
                  "[[Dígito Verificador]] ({ref:dv}). En cualquier otro caso muestra “Se ha detectado un error de "
                  "arranque. Por favor contacte al administrador.” y cierra la aplicación."),
        ],
    },
    # ------------------------------------------------------------------ 3
    {
        "clave": "admin_usuarios",
        "titulo": "Admin – Usuarios",
        "ficha": [
            ("Cómo se accede", "Menú [[Admin]] → [[Usuarios]]."),
            ("Permiso requerido", "`admin_usuarios`"),
            ("Formulario", "`AdminUsuarios`"),
        ],
        "bloques": [
            ("p", "Permite crear usuarios, cambiarles el nombre de usuario y desbloquear a los que quedaron "
                  "bloqueados. La pantalla está dividida en tres grupos."),
            ("captura", "Pantalla de administración de usuarios"),
            ("h2", "Grupo Crear Usuario"),
            ("campos", [
                ("DNI", "Documento del usuario."),
                ("Nombre", "Obligatorio."),
                ("Apellido", "Obligatorio."),
                ("Email", "Obligatorio."),
                ("Teléfono", "Opcional."),
                ("Contraseña", "Obligatoria. Es la contraseña inicial del usuario."),
            ]),
            ("acciones", [
                ("Crear", [
                    "Crea el usuario. El nombre de usuario lo genera el sistema con las primeras cuatro letras del "
                    "apellido, la primera letra del nombre y un número de tres cifras. Al terminar, el mensaje "
                    "informa el nombre generado: “El nombre de usuario es” seguido del nombre.",
                    "Si falta algún campo obligatorio, muestra “Uno o más campos están vacíos. Por favor, complete.”.",
                ]),
            ]),
            ("nota", "Anote el nombre de usuario que informa el mensaje: es el que la persona debe usar para ingresar."),
            ("h2", "Grupo Modificar Usuario"),
            ("acciones", [
                ("Verificar", "Busca el usuario escrito en [[Nombre Usuario]]. Si existe, muestra un segundo campo y "
                              "el botón [[Modificar]]. Si no existe, muestra “El nombre de usuario no existe.”."),
                ("Modificar", [
                    "Cambia el nombre de usuario. Escriba el nombre nuevo en el segundo campo y presione "
                    "[[Modificar]]. El sistema confirma con “Usuario … modificado”.",
                    "Si el nombre nuevo ya está en uso, muestra “Usuario … ya existe. Utilice uno distinto.”.",
                ]),
            ]),
            ("importante", "El segundo campo aparece rotulado [[Contraseña]], pero lo que se escribe ahí es el nuevo "
                           "nombre de usuario. Esta operación no cambia la contraseña. Para cambiar la clave, vea "
                           "la {ref:usuario}."),
            ("h2", "Grupo Desbloquear Usuarios"),
            ("acciones", [
                ("Desbloquear", "Desbloquea al usuario elegido en la lista y muestra “El usuario … ha sido "
                                "desbloqueado.”. La lista contiene los usuarios bloqueados al momento de abrir la "
                                "pantalla."),
            ]),
        ],
    },
    # ------------------------------------------------------------------ 4
    {
        "clave": "perfiles",
        "titulo": "Admin – Perfiles",
        "ficha": [
            ("Cómo se accede", "Menú [[Admin]] → [[Perfiles]]."),
            ("Permiso requerido", "`admin_perfiles`"),
            ("Formulario", "`FrmPerfiles`"),
        ],
        "bloques": [
            ("p", "Permite crear familias de permisos y definir qué patentes y qué otras familias contiene cada una. "
                  "Las familias se asignan después a los usuarios desde la pantalla [[Usuario]] ({ref:usuario})."),
            ("captura", "Pantalla de perfiles"),
            ("h2", "Acciones"),
            ("acciones", [
                ("Guardar (grupo Nueva)", "Crea una familia vacía con el nombre escrito en [[Nombre]] y muestra "
                                          "“Familia guardada correctamente”."),
                ("Configurar", "Carga en el árbol [[Configurar Familia]] la familia elegida en [[Todas las familias]], "
                               "con las patentes y familias que ya contiene. Es el primer paso para modificarla."),
                ("Agregar >> (grupo Patentes)", "Agrega al árbol la patente elegida en [[Todas las patentes]]. Si la "
                                                "familia ya la contiene, el sistema lo avisa."),
                ("Agregar >> (grupo Familias)", "Agrega al árbol la familia elegida en [[Todas las familias]], como "
                                                "parte de la familia que se está configurando. Si ya la contiene, "
                                                "el sistema lo avisa."),
                ("Guardar familia", "Guarda la composición que muestra el árbol. Muestra “Familia guardada "
                                    "correctamente” o “Error al guardar la familia”."),
            ]),
            ("h2", "Procedimiento para armar una familia"),
            ("pasos", [
                "Si la familia no existe, escriba el nombre en [[Nombre]] y presione [[Guardar]].",
                "Elija la familia en [[Todas las familias]] y presione [[Configurar]].",
                "Agregue las patentes y familias necesarias con los botones [[Agregar >>]].",
                "Presione [[Guardar familia]].",
            ]),
            ("nota", "Los botones [[Agregar >>]] no hacen nada si antes no se presionó [[Configurar]]. Esta pantalla "
                     "no permite quitar patentes ni familias de una familia ya armada."),
        ],
    },
    # ------------------------------------------------------------------ 5
    {
        "clave": "backup",
        "titulo": "Admin – Backup",
        "ficha": [
            ("Cómo se accede", "Menú [[Admin]] → [[Backup]]."),
            ("Permiso requerido", "`admin_backup`"),
            ("Formulario", "`FrmBR`"),
        ],
        "bloques": [
            ("p", "Permite generar una copia de seguridad de la base de datos y restaurar una copia anterior. "
                  "El título de la ventana es [[Backup Restore]]."),
            ("captura", "Pantalla de backup y restore"),
            ("h2", "Acciones"),
            ("acciones", [
                ("Realizar Backup", "Pide una carpeta de destino y genera allí un archivo con el formato "
                                    "`BAK_ddMMaa_HHmm.bak` (fecha y hora de la copia). Al terminar muestra “Backup "
                                    "exitoso. Guardado en la ubicación” seguido de la ruta."),
                ("Realizar Restore", "Pide un archivo `.bak` y restaura la base de datos a partir de él. Al terminar "
                                     "muestra “Restore exitoso. Importado de la ubicación” seguido de la ruta y cierra "
                                     "las demás pantallas abiertas."),
            ]),
            ("importante", "El restore reemplaza todos los datos actuales por los de la copia elegida. Los cambios "
                           "posteriores a esa copia se pierden."),
            ("nota", "Además de las copias manuales, el sistema genera una copia automática después de cada venta, "
                     "facturación y despacho, en la carpeta `C:\\Users\\Public\\Documents\\ComercializAR.bak`."),
        ],
    },
    # ------------------------------------------------------------------ 6
    {
        "clave": "bitacora",
        "titulo": "Admin – Bitácora",
        "ficha": [
            ("Cómo se accede", "Menú [[Admin]] → [[Bitacora]]."),
            ("Permiso requerido", "`admin_bitacora`"),
            ("Formulario", "`FrmBitacoraEventos`"),
        ],
        "bloques": [
            ("p", "Muestra los eventos registrados por el sistema y permite filtrarlos y exportarlos a PDF. "
                  "Al abrirse muestra la bitácora completa."),
            ("captura", "Pantalla de bitácora de eventos"),
            ("h2", "Filtros"),
            ("campos", [
                ("Nombre de usuario", "Usuario que generó el evento."),
                ("Modulo", "Módulo del sistema donde ocurrió: Admin, Maestros, Usuario, Ventas, Compras, Reportes, "
                           "Ayuda, BackupRestore, Clientes, Login, AdminUsuarios o Bitacora."),
                ("Criticidad", "Nivel de criticidad del evento, de 0 a 5."),
                ("Evento", "Tipo de evento. Incluye la opción [[Todos]]. Es la lista desplegable sin rótulo."),
                ("Desde / Hasta", "Rango de fechas. [[Desde]] no puede ser posterior a [[Hasta]]."),
                ("Nombre / Apellido", "Solo lectura. Muestran los datos del usuario del evento seleccionado."),
            ]),
            ("h2", "Acciones"),
            ("acciones", [
                ("Buscar", [
                    "Filtra la bitácora. Es obligatorio elegir un valor en la lista de eventos.",
                    "Con un evento en particular, aplica todos los filtros: usuario, módulo, criticidad, evento y "
                    "rango de fechas.",
                    "Con [[Todos]], muestra la bitácora completa y no tiene en cuenta los demás filtros.",
                ]),
                ("Limpiar", "Restablece los filtros ([[Desde]] pasa al día anterior y [[Hasta]] al día actual) y "
                            "vuelve a mostrar la bitácora completa."),
                ("Imprimir", "Pide un nombre y una ubicación, y guarda en un archivo PDF los eventos que se ven en la "
                             "lista. Al terminar muestra “El documento fue creado exitosamente en” seguido de la ruta."),
                ("Clic en una celda de Nombre de Usuario", "Completa [[Nombre]] y [[Apellido]] con los datos de ese usuario."),
                ("Clic en una celda de Contenido", "Muestra en un mensaje el contenido completo del evento."),
            ]),
        ],
    },
    # ------------------------------------------------------------------ 7
    {
        "clave": "cambios",
        "titulo": "Admin – Control de cambios",
        "ficha": [
            ("Cómo se accede", "Menú [[Admin]] → [[Control Cambios]]."),
            ("Permiso requerido", "`admin_bitacora`"),
            ("Formulario", "`FrmControlCambios`"),
        ],
        "bloques": [
            ("p", "Muestra el historial de cambios hechos sobre los datos de los usuarios y permite volver un usuario "
                  "a un estado anterior. Cada fila es una versión guardada de los datos de un usuario."),
            ("captura", "Pantalla de control de cambios"),
            ("h2", "Filtros"),
            ("campos", [
                ("Nombre Usuario", "Nombre de usuario exacto."),
                ("DNI", "Comienzo del número de documento."),
                ("Nombre", "Comienzo del nombre."),
                ("Apellido", "Comienzo del apellido."),
            ]),
            ("h2", "Acciones"),
            ("acciones", [
                ("Filtrar", "Aplica al historial los filtros completados."),
                ("restaurar (botón de cada fila)", "Pide confirmación con “Esta seguro que desea continuar”. Al "
                                                   "aceptar, el usuario identificado por el DNI de esa fila vuelve a "
                                                   "tener el nombre de usuario, nombre, apellido, email y teléfono "
                                                   "que figuran en ella."),
            ]),
            ("nota", "En la versión actual, después de presionar [[Filtrar]] la lista vuelve a mostrar el historial "
                     "completo, por lo que la fila buscada hay que ubicarla recorriendo la lista."),
        ],
    },
    # ------------------------------------------------------------------ 8
    {
        "clave": "maestros",
        "titulo": "Maestros",
        "ficha": [
            ("Cómo se accede", "Menú [[Maestros]] → [[Productos]], [[Clientes]], [[Proveedores]] o [[Usuarios]]."),
            ("Permiso requerido", "`maestros_productos`, `maestros_clientes` o `maestros_proveedores`, según la "
                                  "opción. [[Usuarios]] no tiene permiso propio."),
            ("Formulario", "`FrmMaestro`"),
        ],
        "bloques": [
            ("p", "Las cuatro opciones del menú abren la misma pantalla, que cambia las columnas y los campos según "
                  "el tipo de dato elegido. Desde ella se dan de alta, se modifican y se eliminan registros."),
            ("captura", "Pantalla de maestros"),
            ("h2", "Acciones comunes a todos los maestros"),
            ("acciones", [
                ("Añadir", "Agrega una fila vacía al final de la lista y muestra el botón [[Confirmar]]. Complete los "
                           "datos directamente en las celdas de la fila nueva."),
                ("Confirmar", "Guarda la fila nueva y vuelve a cargar la lista."),
                ("Modificar", "Prepara la modificación de la fila seleccionada. En el panel [[Editar]] se ven los "
                              "valores actuales y, al lado de cada uno, un campo para escribir el valor nuevo. "
                              "También muestra los botones [[Aplicar]] y [[Cancelar]]."),
                ("Aplicar", "Guarda los valores nuevos y vuelve a cargar la lista. Los campos que se dejan vacíos "
                            "conservan el valor actual."),
                ("Cancelar", "Descarta la modificación y muestra “Se canceló la modificación.”."),
                ("Eliminar", "Pide confirmación con “Desea eliminar el …, Id: …?”. Con [[Sí]] elimina el registro "
                             "seleccionado. Con [[No]] muestra “Se canceló la operación.”."),
                ("Salir", "Cierra la pantalla."),
            ]),
            ("importante", "[[Modificar]] y [[Eliminar]] requieren que la fila esté seleccionada completa. Para "
                           "seleccionarla, haga clic en el encabezado de la fila, que es el recuadro gris a la "
                           "izquierda de la primera columna."),
            ("nota", "Después de [[Eliminar]] la lista no se actualiza sola. Cierre la pantalla y vuelva a abrirla "
                     "para ver el resultado."),
            ("h2", "Productos"),
            ("captura", "Maestro de productos"),
            ("campos", [
                ("Nombre Producto", "Nombre del producto."),
                ("Marca Producto", "Marca."),
                ("Cantidad", "Existencias actuales."),
                ("Precio", "Precio unitario."),
                ("Id", "Identificador del producto. Debe ser único. Si se repite, el sistema muestra “El id de "
                       "Producto no es único. Ingrese uno nuevo.”."),
            ]),
            ("h2", "Clientes"),
            ("captura", "Maestro de clientes"),
            ("campos", [
                ("Nombre", "Nombre del cliente."),
                ("Apellido", "Apellido del cliente."),
                ("Domicilio", "Domicilio."),
                ("Teléfono", "Teléfono de contacto."),
                ("Id", "DNI del cliente."),
            ]),
            ("p", "El maestro de clientes agrega tres botones:"),
            ("acciones", [
                ("Serializar", "Guarda el cliente de la fila seleccionada en un archivo XML, con el nombre y la "
                               "ubicación que se elijan. Confirma con “El objeto fue serializado exitosamente.”. Si "
                               "no hay una fila seleccionada, muestra “Debe seleccionar una fila para serializar.”."),
                ("Desserializar", "Abre un archivo XML generado con [[Serializar]] y carga sus datos en el panel "
                                  "[[Editar]]. También muestra el botón [[Limpiar]]."),
                ("Limpiar", "Vacía los campos del panel [[Editar]] y vuelve a ocultarse."),
            ]),
            ("h2", "Usuarios"),
            ("captura", "Maestro de usuarios"),
            ("campos", [
                ("Nombre Usuario", "Nombre con el que el usuario ingresa al sistema."),
                ("Nombre", "Nombre de la persona."),
                ("Apellido", "Apellido de la persona."),
                ("DNI", "Documento. No se puede modificar una vez creado el usuario."),
                ("Email", "Correo electrónico."),
                ("Teléfono", "Teléfono de contacto."),
            ]),
            ("lista", [
                "Al presionar [[Confirmar]] en un alta, el sistema pide la contraseña del usuario nuevo en el cuadro "
                "[[Ingrese Contraseña]]. El valor propuesto es 1234.",
                "[[Eliminar]] borra al usuario según su nombre de usuario.",
            ]),
            ("nota", "Esta pantalla edita los datos personales de los usuarios. El desbloqueo se hace en [[Admin]] → "
                     "[[Usuarios]] ({ref:admin_usuarios}) y los permisos se asignan en [[Usuario]] ({ref:usuario})."),
            ("h2", "Proveedores"),
            ("p", "En esta versión la opción [[Proveedores]] abre la pantalla sin datos y sus botones no tienen "
                  "efecto. Los proveedores se dan de alta desde la solicitud de cotización ({ref:proveedor})."),
        ],
    },
    # ------------------------------------------------------------------ 9
    {
        "clave": "usuario",
        "titulo": "Usuario",
        "ficha": [
            ("Cómo se accede", "Menú [[Usuario]]."),
            ("Permiso requerido", "`usuario`"),
            ("Formulario", "`FrmUsuarios`"),
        ],
        "bloques": [
            ("p", "Reúne dos funciones: el cambio de clave del usuario que tiene la sesión iniciada y la asignación "
                  "de patentes y familias a cualquier usuario."),
            ("captura", "Pantalla de usuario"),
            ("h2", "Grupo Cambiar Clave"),
            ("campos", [
                ("Clave actual", "Contraseña vigente del usuario que tiene la sesión iniciada."),
                ("Clave nueva", "Contraseña que la reemplaza."),
            ]),
            ("acciones", [
                ("Cambiar Clave", "Cambia la contraseña del usuario que tiene la sesión iniciada. Muestra “Cambio "
                                  "Exitoso” o, si la clave actual no coincide, “Contraseña Equivocada”."),
            ]),
            ("h2", "Grupo Usuarios"),
            ("acciones", [
                ("Configurar", "Carga en el árbol los permisos del usuario elegido en [[Todos los usuarios]]. Es el "
                               "primer paso para modificarlos. Si no hay un usuario elegido, muestra “Seleccione un "
                               "usuario”."),
                ("Agregar >> (Agregar patentes)", "Agrega al usuario la patente elegida. Si ya la tiene, muestra “El "
                                                  "usuario ya tiene la patente indicada”."),
                ("Agregar >> (Agregar Familias)", "Agrega al usuario la familia elegida. Si ya la tiene, muestra “El "
                                                  "usuario ya tiene la familia indicada”."),
                ("Guardar cambios", "Guarda los permisos que muestra el árbol y confirma con “Usuario guardado "
                                    "correctamente”."),
            ]),
            ("nota", "Los permisos nuevos se aplican la próxima vez que ese usuario inicie sesión. Las familias se "
                     "arman en [[Admin]] → [[Perfiles]] ({ref:perfiles})."),
        ],
    },
    # ------------------------------------------------------------------ 10
    {
        "clave": "ventas",
        "titulo": "Ventas – Selección y carrito",
        "ficha": [
            ("Cómo se accede", "Menú [[Ventas]] → [[Seleccion Y Carrito]]."),
            ("Permiso requerido", "`ventas_select`"),
            ("Formulario", "`FrmVentas`"),
        ],
        "bloques": [
            ("p", "Es el primer paso de una venta. Permite elegir productos con existencias, armar el carrito e "
                  "indicar el cliente. Todas las acciones requieren una sesión iniciada."),
            ("captura", "Pantalla de selección de productos y carrito"),
            ("h2", "Campos"),
            ("campos", [
                ("Existencias", "Lista de productos con existencias mayores que cero."),
                ("Cantidad", "Unidades del producto seleccionado que se agregan al carrito."),
                ("Carrito", "Productos elegidos para la venta."),
                ("Asignar DNI de cliente a carrito", "DNI del cliente que realiza la compra."),
            ]),
            ("h2", "Acciones"),
            ("acciones", [
                ("Seleccionar", "Agrega al carrito el producto seleccionado en [[Existencias]], en la cantidad "
                                "indicada. La cantidad debe ser un número mayor que cero y no puede superar las "
                                "existencias del producto."),
                ("Remover Selección", "Quita del carrito el producto seleccionado. Si no hay una fila seleccionada, "
                                      "muestra “Se debe seleccionar una fila de la lista”. Si el carrito está vacío, "
                                      "muestra “No hay elementos en el carrito.”."),
                ("Vaciar", "Quita todos los productos del carrito."),
                ("Realizar Pago", [
                    "Continúa con la venta. Requiere al menos un producto en el carrito y un DNI cargado.",
                    "Si el cliente existe, muestra “Cliente encontrado, se procederá a introducir los datos de pago.” "
                    "y abre la pantalla de pago.",
                    "Si no existe, muestra “No se ha encontrado el cliente. Se procederá a la pantalla de alta de "
                    "cliente.” y abre el registro de cliente. Ambas pantallas se describen en la {ref:clientes}.",
                ]),
            ]),
            ("importante", "Cuando se cierra la pantalla de registro o la de pago, el carrito se vacía y el DNI se "
                           "borra. Por eso, después de registrar a un cliente nuevo hay que volver a armar el "
                           "carrito, cargar el DNI y presionar [[Realizar Pago]] otra vez."),
        ],
    },
    # ------------------------------------------------------------------ 11
    {
        "clave": "clientes",
        "titulo": "Ventas – Cliente y pago",
        "ficha": [
            ("Cómo se accede", "Se abre sola al presionar [[Realizar Pago]] en la pantalla de selección y carrito "
                               "({ref:ventas}). No tiene opción de menú."),
            ("Permiso requerido", "`ventas_select`, el mismo de la pantalla que la abre."),
            ("Formulario", "`FrmClientes`"),
        ],
        "bloques": [
            ("p", "La pantalla tiene dos modos. Si el DNI no corresponde a un cliente registrado, se abre en modo "
                  "registro. Si el cliente ya existe, se abre en modo pago."),
            ("h2", "Modo registro de cliente"),
            ("captura", "Registro de cliente"),
            ("campos", [
                ("DNI", "Viene cargado con el DNI ingresado en el carrito. No se puede modificar."),
                ("Nombre", "Obligatorio."),
                ("Apellido", "Obligatorio."),
                ("Domicilio", "Obligatorio."),
                ("Teléfono", "Obligatorio."),
            ]),
            ("acciones", [
                ("Registro", "Guarda el cliente, informa el resultado y cierra la pantalla."),
            ]),
            ("h2", "Modo pago"),
            ("captura", "Ingreso de datos de pago"),
            ("campos", [
                ("Subtotal", "Importe total del carrito. Solo lectura."),
                ("Tipo", "Tipo de tarjeta: débito o crédito."),
                ("Número Tarjeta", "Número de la tarjeta."),
                ("Mes Y Año expiración", "Vencimiento de la tarjeta, con dos dígitos para el mes y dos para el año."),
                ("CCV", "Código de seguridad de tres dígitos."),
                ("Cuotas", "Solo para crédito. Valores admitidos: 1, 3, 6, 9 o 12. [[Cada cuota]] muestra el importe "
                           "de cada una."),
            ]),
            ("acciones", [
                ("Venta", "Registra la venta, descuenta las existencias de los productos vendidos, muestra “La "
                          "transacción fue exitosa y será guardada” y cierra la pantalla."),
            ]),
            ("nota", "La venta registrada queda pendiente de facturación. Continúe en [[Ventas]] → [[Facturar]] "
                     "({ref:facturar})."),
        ],
    },
    # ------------------------------------------------------------------ 12
    {
        "clave": "facturar",
        "titulo": "Ventas – Facturar",
        "ficha": [
            ("Cómo se accede", "Menú [[Ventas]] → [[Facturar]]."),
            ("Permiso requerido", "`ventas_facturar`"),
            ("Formulario", "`FrmFacturas`"),
        ],
        "bloques": [
            ("p", "Muestra en [[Ventas no facturadas]] las ventas que todavía no tienen factura y permite generarla."),
            ("captura", "Pantalla de facturación"),
            ("h2", "Acciones"),
            ("acciones", [
                ("Facturar", [
                    "Genera la factura de la venta seleccionada. Requiere una sesión iniciada y una fila seleccionada.",
                    "El sistema pide una carpeta y guarda allí el archivo `Factura-<id>.json`. Después muestra “Se ha "
                    "generado una factura con id” seguido del número, y cierra la pantalla.",
                ]),
            ]),
            ("importante", "No cancele el cuadro de selección de carpeta. Si lo cancela, la venta queda marcada como "
                           "facturada pero el archivo no se guarda, y ese archivo es necesario para despachar."),
            ("nota", "Recuerde en qué carpeta guardó la factura: el despacho ({ref:despachar}) se hace a partir de "
                     "ese archivo."),
        ],
    },
    # ------------------------------------------------------------------ 13
    {
        "clave": "despachar",
        "titulo": "Ventas – Despachar",
        "ficha": [
            ("Cómo se accede", "Menú [[Ventas]] → [[Despachar]]."),
            ("Permiso requerido", "`ventas_despachar`"),
            ("Formulario", "`FrmDespacho`"),
        ],
        "bloques": [
            ("p", "Permite abrir el archivo de una factura, revisar su contenido y registrar el despacho de la "
                  "mercadería."),
            ("captura", "Pantalla de despacho"),
            ("h2", "Campos"),
            ("campos", [
                ("Visualizador facturas", "Árbol con el contenido de la factura abierta."),
                ("DNI Cliente", "DNI del cliente de la factura. Obligatorio."),
                ("Id Factura", "Número de la factura. Obligatorio."),
            ]),
            ("h2", "Acciones"),
            ("acciones", [
                ("Seleccionar", "Abre un cuadro para elegir el archivo `.json` de la factura y muestra su contenido en "
                                "[[Visualizador facturas]]."),
                ("Ctrl + C sobre el árbol", "Copia el texto del elemento seleccionado, para pegarlo en [[DNI Cliente]] "
                                            "o en [[Id Factura]]."),
                ("Despachar", "Registra el despacho de la factura y mueve el archivo a la subcarpeta [[Facturas "
                              "despachadas]], que se crea en la misma carpeta donde estaba. Confirma con “Se ha despachado la "
                              "factura … Podrá ser visualizada en la carpeta Facturas despachadas.”. Requiere una "
                              "sesión iniciada."),
            ]),
            ("h2", "Procedimiento"),
            ("pasos", [
                "Presione [[Seleccionar]] y elija el archivo de la factura.",
                "Complete [[DNI Cliente]] e [[Id Factura]] con los datos que muestra el árbol.",
                "Presione [[Despachar]].",
            ]),
            ("nota", "Use siempre [[Seleccionar]] antes de [[Despachar]]: el despacho trabaja sobre el archivo abierto."),
        ],
    },
    # ------------------------------------------------------------------ 14
    {
        "clave": "cotizacion",
        "titulo": "Compras – Solicitud de cotización",
        "ficha": [
            ("Cómo se accede", "Menú [[Compras]] → [[Solicitud Cotizacion]]."),
            ("Permiso requerido", "`compras_solicitar`"),
            ("Formulario", "`FrmCotizacion`"),
        ],
        "bloques": [
            ("p", "Es el primer paso de una compra. Permite armar un pedido de reposición con los productos de pocas "
                  "existencias y asignarlo a un proveedor."),
            ("captura", "Pantalla de solicitud de cotización"),
            ("h2", "Campos"),
            ("campos", [
                ("Productos bajos en existencias", "Productos que tienen entre 1 y 5 unidades. Los productos sin "
                                                   "existencias no aparecen en esta lista."),
                ("Detalle de solicitud", "Productos y cantidades que se van a pedir."),
                ("Proveedores", "Lista de proveedores registrados."),
            ]),
            ("h2", "Acciones"),
            ("acciones", [
                ("Agregar", "Pasa el producto seleccionado al detalle. El cuadro “Ingrese la cantidad deseada” "
                            "propone 10 unidades. La cantidad debe ser mayor que 5 y un mismo producto no se puede "
                            "agregar dos veces."),
                ("Modificar cantidad", "Cambia la cantidad del producto seleccionado en el detalle. La cantidad nueva "
                                       "debe ser de 5 unidades o más."),
                ("Eliminar", "Quita del detalle el producto seleccionado."),
                ("Añadir proveedor", "Asigna a la solicitud el proveedor elegido en [[Proveedores]]. El botón pasa a "
                                     "llamarse [[Remover proveedor]]."),
                ("Remover proveedor", "Quita el proveedor asignado, para poder elegir otro."),
                ("Registro proveedor", "Abre la pantalla de alta de proveedor ({ref:proveedor}). Al cerrarla, el "
                                       "proveedor nuevo aparece en la lista."),
                ("Cancelar", "Descarta el detalle armado."),
                ("Finalizar", "Guarda la solicitud y muestra “Solicitud de cotización guardada con éxito.”. Requiere "
                              "un proveedor asignado y al menos un producto en el detalle."),
            ]),
            ("nota", "Cada solicitud admite un solo proveedor. Para pedir cotización a otro proveedor, cree una "
                     "solicitud nueva."),
        ],
    },
    # ------------------------------------------------------------------ 15
    {
        "clave": "proveedor",
        "titulo": "Compras – Registro de proveedor",
        "ficha": [
            ("Cómo se accede", "Botón [[Registro proveedor]] de la solicitud de cotización ({ref:cotizacion}). "
                               "La opción de menú [[Compras]] → [[Registro Proveedor]] solo se muestra sin sesión."),
            ("Permiso requerido", "`compras_solicitar`, el mismo de la pantalla que la abre."),
            ("Formulario", "`FrmRegistroProveedor`"),
        ],
        "bloques": [
            ("p", "Permite dar de alta un proveedor. Todos los campos son obligatorios. El título de la ventana es "
                  "[[Registrar Proveedor]]."),
            ("captura", "Pantalla de registro de proveedor"),
            ("h2", "Campos"),
            ("campos", [
                ("CUIT", "Solo números, sin guiones."),
                ("Nombre", "Nombre o razón social."),
                ("Teléfono", "Teléfono de contacto."),
                ("Domicilio", "Domicilio del proveedor."),
                ("Email", "Correo electrónico."),
                ("Banco", "Banco con el que opera el proveedor."),
            ]),
            ("h2", "Acciones"),
            ("acciones", [
                ("Registrar", "Guarda el proveedor, muestra “Proveedor agregado con éxito.” y cierra la pantalla."),
                ("Cancelar", "Cierra la pantalla sin guardar."),
            ]),
        ],
    },
    # ------------------------------------------------------------------ 16
    {
        "clave": "orden",
        "titulo": "Compras – Orden de compra",
        "ficha": [
            ("Cómo se accede", "Menú [[Compras]] → [[Orden de Compra]]."),
            ("Permiso requerido", "`compras_cotizar`"),
            ("Formulario", "`FrmOrdenCompra`"),
        ],
        "bloques": [
            ("p", "Convierte una solicitud de cotización en una orden de compra. El grupo principal de la pantalla se "
                  "llama [[Generar orden de compra]]."),
            ("captura", "Pantalla de orden de compra"),
            ("h2", "Campos"),
            ("campos", [
                ("Cotizaciones", "Solicitudes de cotización guardadas, identificadas por su fecha."),
                ("Lista de productos", "Productos de la solicitud elegida, con cantidad y precio cotizado."),
                ("Subtotal", "Suma de los importes de la lista. Solo lectura."),
            ]),
            ("h2", "Acciones"),
            ("acciones", [
                ("Eliminar producto", "Quita de la solicitud el producto seleccionado. Si es el último que queda, el "
                                      "sistema pregunta “¿Desea eliminar la solicitud de cotización completa?”."),
                ("Generar Orden", "Genera la orden de compra en estado [[Pendiente]] y muestra “Orden de compra "
                                  "generada con éxito.”. Si la solicitud ya tiene una orden, el sistema pregunta si "
                                  "se la quiere reemplazar."),
            ]),
            ("nota", "El precio cotizado de cada línea es simulado: el sistema lo calcula a partir del precio del "
                     "producto y la cantidad, con una variación de entre el 95 % y el 120 %."),
        ],
    },
    # ------------------------------------------------------------------ 17
    {
        "clave": "pago",
        "titulo": "Compras – Pagar orden de compra",
        "ficha": [
            ("Cómo se accede", "Menú [[Compras]] → [[Pagar Orden Compra]]."),
            ("Permiso requerido", "`compras_pagar`"),
            ("Formulario", "`FrmPagoProveedor`"),
        ],
        "bloques": [
            ("p", "Registra el pago de una orden de compra pendiente."),
            ("captura", "Pantalla de pago de orden de compra"),
            ("h2", "Campos"),
            ("campos", [
                ("Órdenes sin pagar", "Órdenes de compra pendientes de pago, identificadas por su fecha."),
                ("Lista de productos", "Productos de la orden elegida."),
            ]),
            ("h2", "Acciones"),
            ("acciones", [
                ("Realizar Pago", "Pasa la orden elegida al estado [[Pagado]] y muestra “El pago de la orden de "
                                  "compra se ha registrado correctamente.”. Si no hay una orden elegida, muestra "
                                  "“Seleccione una orden de compra para realizar el pago.”."),
            ]),
        ],
    },
    # ------------------------------------------------------------------ 18
    {
        "clave": "recepcion",
        "titulo": "Compras – Recepción de productos",
        "ficha": [
            ("Cómo se accede", "Menú [[Compras]] → [[Recepcion Productos]]."),
            ("Permiso requerido", "`compras_almacenista`"),
            ("Formulario", "`FrmRecepcion`"),
        ],
        "bloques": [
            ("p", "Es el último paso de una compra. Muestra en [[Ordenes de compra pagas]] las órdenes pagadas que "
                  "todavía no se recibieron y permite ingresar la mercadería a las existencias."),
            ("captura", "Pantalla de recepción de productos"),
            ("h2", "Acciones"),
            ("acciones", [
                ("Recibir", "Pasa la orden seleccionada al estado [[Recibido]] y suma las cantidades compradas a las "
                            "existencias de cada producto. Confirma con “Orden de compra recibida y productos "
                            "actualizados correctamente.”."),
                ("Comentar", "Abre un cuadro para escribir una observación sobre la orden seleccionada y la guarda. "
                             "Confirma con “Comentario guardado correctamente.”."),
                ("Imprimir", "Sin función en esta versión: el botón está visible pero no realiza ninguna acción."),
            ]),
        ],
    },
    # ------------------------------------------------------------------ 19
    {
        "clave": "reportes",
        "titulo": "Reportes",
        "ficha": [
            ("Cómo se accede", "Menú [[Reportes]]."),
            ("Permiso requerido", "`reportes`"),
            ("Formulario", "`FrmReportes`"),
        ],
        "bloques": [
            ("p", "Genera reportes de ventas y de compras, y los muestra en un visor dentro de la misma pantalla."),
            ("captura", "Pantalla de reportes"),
            ("h2", "Reportes disponibles"),
            ("campos", [
                ("Reporte 1", "Ventas realizadas, con el total de cada una."),
                ("Reporte 2", "Compras por proveedor: CUIT, nombre, cantidad y total."),
                ("Reporte Inteligente", "Análisis mensual de ventas y compras con balance, variación, proyección "
                                        "aproximada del próximo período y un resumen con recomendaciones para la "
                                        "decisión ejecutiva."),
            ], ("Reporte", "Contenido")),
            ("h2", "Acciones"),
            ("acciones", [
                ("Enter", "Genera el reporte elegido en la lista y lo muestra en el visor. Si no hay un reporte "
                          "elegido, muestra “Seleccione un reporte.”."),
                ("Reset", "Vacía el visor y deja la lista sin selección."),
                ("Barra del visor", "Permite recorrer las páginas del reporte, cambiar el zoom, imprimirlo y "
                                    "exportarlo."),
            ]),
        ],
    },
    # ------------------------------------------------------------------ 20
    {
        "clave": "dv",
        "titulo": "Dígito verificador",
        "ficha": [
            ("Cómo se accede", "Se abre sola al iniciar, cuando el sistema detecta inconsistencias en la base de "
                               "datos. No tiene opción de menú."),
            ("Permiso requerido", "`admin_backup`"),
            ("Formulario", "`FormDV`"),
        ],
        "bloques": [
            ("p", "Avisa que los datos fueron modificados por fuera de la aplicación. Muestra el mensaje “Se ha "
                  "detectado una inconsistencia en la base de datos. Por favor realice un restore.” y la lista de "
                  "errores encontrados. El título de la ventana es [[Dígito Verificador]]."),
            ("captura", "Pantalla de dígito verificador"),
            ("h2", "Acciones"),
            ("acciones", [
                ("Recalcular", "Vuelve a calcular los dígitos verificadores con los datos actuales, muestra “Se han "
                               "recalculado los DV's correctamente.” y cierra la pantalla."),
            ]),
            ("h2", "Cómo resolver una inconsistencia"),
            ("lista", [
                "Si no confía en los datos actuales, restaure una copia de seguridad desde [[Admin]] → [[Backup]] "
                "({ref:backup}).",
                "Si revisó los datos y son correctos, presione [[Recalcular]].",
            ]),
            ("importante", "[[Recalcular]] da por válidos los datos tal como están. Úselo solo después de haber "
                           "revisado la lista de errores."),
            ("nota", "Los usuarios sin el permiso `admin_backup` no ven esta pantalla: reciben el mensaje “Se ha "
                     "detectado un error de arranque. Por favor contacte al administrador.” y la aplicación se cierra."),
        ],
    },
]

ANEXO = {
    "titulo": "Mensajes frecuentes y solución de problemas",
    "bloques": [
        ("tabla", ("Mensaje o situación", "Qué significa y qué hacer"), (6.0, 10.0), [
            (SIN_SESION, "Se entró con [[Continuar sin sesión]]. Elija [[Archivo]] → [[Login]] e ingrese con "
                         "usuario y contraseña."),
            ("“Bloqueado”", "El usuario superó los tres intentos fallidos. Un administrador debe desbloquearlo en "
                            "[[Admin]] → [[Usuarios]] ({ref:admin_usuarios})."),
            ("“Sesion previamente iniciada.”", "Ya hay una sesión abierta en la aplicación. Cierre la sesión con "
                                               "[[Archivo]] → [[Logout]] antes de ingresar con otro usuario."),
            ("No aparece un menú o una opción", "El usuario no tiene el permiso correspondiente. Un administrador "
                                                "puede asignarlo en [[Usuario]] ({ref:usuario}). El cambio se ve en "
                                                "el siguiente inicio de sesión."),
            ("“Se ha detectado un error de arranque. Por favor contacte al administrador.”",
             "La verificación de integridad encontró inconsistencias. Debe ingresar un usuario con el permiso "
             "`admin_backup` para resolverlas ({ref:dv})."),
            ("“No se encontró el manual de ayuda”", "Falta el archivo `Manual_de_ayuda_ComercializAR.pdf` en la "
                                                    "carpeta del ejecutable. Copie el archivo a esa carpeta."),
            ("[[Modificar]] o [[Eliminar]] no responden en Maestros", "La fila no está seleccionada completa. Haga "
                                                                      "clic en el encabezado de la fila, a la "
                                                                      "izquierda de la primera columna ({ref:maestros})."),
            ("El carrito se vació después de registrar al cliente", "Es el comportamiento normal. Vuelva a armar el "
                                                                    "carrito, cargue el DNI y presione [[Realizar "
                                                                    "Pago]] ({ref:ventas})."),
            ("No encuentro la factura para despachar", "El archivo `Factura-<id>.json` está en la carpeta que se "
                                                       "eligió al facturar. Las facturas ya despachadas están en la "
                                                       "subcarpeta [[Facturas despachadas]] ({ref:despachar})."),
            ("Un producto sin existencias no aparece en la solicitud de cotización",
             "La lista solo muestra productos que tienen entre 1 y 5 unidades. Actualice la cantidad del producto "
             "en [[Maestros]] → [[Productos]] ({ref:maestros})."),
        ], ()),
    ],
}
