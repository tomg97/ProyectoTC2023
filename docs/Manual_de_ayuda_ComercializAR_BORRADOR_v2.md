# MANUAL DE AYUDA — ComercializAR (borrador editable v2.0)

Guía operativa organizada **por pantalla**. Los nombres en **negrita** coinciden con menús, botones y etiquetas de la aplicación WinForms (.NET Framework 4.7.2). Las opciones pueden estar ocultas según permisos del usuario.

**Importante:** Este borrador no reemplaza `Manual_de_ayuda_ComercializAR.pdf` ni `Manual_de_ayuda_ComercializAR.docx` existentes hasta que usted lo apruebe.

## Convenciones generales

- Requiere sesión: muchas acciones exigen haber usado **Login** (no basta **Continuar sin sesión**).
- Idioma: se define en el login con **Aplicar**; el menú **Admin → Idiomas** no abre pantalla (solo visibilidad por permiso).
- Ventanas hijas: casi todas las pantallas se abren dentro del área central de **ComercializAR** (MDI).

## Índice de pantallas

1. LoginForm — 2. FormMain — 3. FrmVentas — 4. FrmClientes — 5. FrmFacturas — 6. FrmDespacho — 7. FrmCotizacion — 8. FrmOrdenCompra — 9. FrmRegistroProveedor — 10. FrmPagoProveedor — 11. FrmRecepcion — 12. AdminUsuarios — 13. FrmPerfiles — 14–17. FrmMaestro — 18. FrmBitacoraEventos — 19. FrmControlCambios — 20. FrmUsuarios — 21. FrmReportes — 22. FrmBR — 23. FormDV — 24. Apéndice

## 1. Pantalla de inicio — LoginForm

**Acceso:** Al ejecutar la aplicación.

**Propósito:** Autenticación, sesión limitada o idioma.

**Elementos:** Nombre de Usuario, Contraseña, Idioma (Español / Inglés), **Login**, **Continuar sin sesión**, **Aplicar**.

### Acciones

- **Login:** Valida usuario y contraseña no vacíos. Si la autenticación es correcta abre **ComercializAR** y oculta el login; si no, muestra mensaje y permanece aquí.
- **Continuar sin sesión:** Abre **ComercializAR** sin autenticar; operaciones que exigen sesión fallarán o no estarán disponibles.
- **Aplicar:** Fija idioma **es-AR** (Español) o **en-US** (Inglés) según la lista.
- **Lista Idioma:** Tras cargar el formulario, al cambiar idioma puede mostrarse un mensaje informativo; la traducción efectiva requiere **Aplicar**.

## 2. Ventana principal — ComercializAR (FormMain)

**Acceso:** Tras login o continuar sin sesión.

**Propósito:** Menú principal y contenedor MDI.

**Elementos:** **Archivo**, **Admin**, **Maestros**, **Usuario**, **Ventas**, **Compras**, **Reportes**, **Ayuda**.

### Acciones (menú)

- **Archivo → Login:** Vuelve a la pantalla de login y cierra la ventana principal.
- **Archivo → Logout:** Cierra sesión, informa éxito, abre login y cierra ComercializAR.
- **Archivo → Salir:** Cierra la aplicación.
- **Admin → Usuarios:** Abre **Admin Usuarios**.
- **Admin → Perfiles:** Abre **FrmPerfiles**.
- **Admin → Idiomas:** Visible con permiso; sin pantalla asociada en código actual.
- **Admin → Backup:** Abre **FrmBR**.
- **Admin → Bitacora:** Abre bitácora de eventos.
- **Admin → Control Cambios:** Abre control de cambios.
- **Maestros → Productos / Clientes / Usuarios:** Abre **FrmMaestro** (Producto, Cliente, Usuarios). **Proveedores** está oculto en menú.
- **Usuario:** Abre **FrmUsuarios**.
- **Ventas → Seleccion Y Carrito / Facturar / Despachar:** Abre ventas, facturas o despacho.
- **Compras:** Abre cotización, orden, pago, recepción; **Registro Proveedor** existe como pantalla (ítem de menú oculto en código).
- **Reportes:** Abre **FrmReportes**.
- **Ayuda:** Abre `Manual_de_ayuda_ComercializAR.pdf` desde la carpeta del ejecutable con el visor predeterminado; si falta el archivo, muestra error.

*Notas:* Si hay inconsistencias de dígito verificador al iniciar, puede abrirse **FormDV** (admin backup) o cerrarse la app con mensaje de error de arranque.

## 3. Ventas — Selección y carrito (FrmVentas)

**Acceso:** Ventas → Seleccion Y Carrito.

**Elementos:** **Existencias**, **Cantidad**, **Carrito**, **Asignar DNI de cliente a carrito**, **Seleccionar**, **Remover Selección**, **Vaciar**, **Realizar Pago**.

### Acciones

- **Seleccionar:** Requiere sesión. Elija fila en Existencias, cantidad numérica > 0 y ≤ stock; agrega al carrito. Errores: sin fila, cantidad inválida, sin sesión.
- **Remover Selección:** Quita fila seleccionada del carrito (sesión requerida).
- **Vaciar:** Vacía el carrito (sesión requerida).
- **Realizar Pago:** Requiere sesión, carrito con productos y DNI. Cliente existente → **FrmClientes** (pago); no existente → **FrmClientes** (alta). Si falta DNI o carrito vacío, informa.

## 4. Cliente — Registro y pago (FrmClientes)

**Acceso:** Desde **Realizar Pago** en ventas (no desde menú).

**Elementos:** Modo registro: **DNI**, **Nombre**, **Apellido**, **Domicilio**, **Telefono**, **Registro**. Modo pago: **Ingresar Datos Pago** (tipo, número, vencimiento, **CCV**, **Cuotas** si crédito), **Subtotal**, **Venta**.

### Acciones

- **Registro:** Alta de cliente con campos obligatorios; guarda y cierra.
- **Tipo tarjeta:** Si elige **Crédito** muestra cuotas y subtotal por cuota.
- **Cuotas:** Numérico, múltiplo de 3, entre 1 y 12; actualiza **Cada cuota**.
- **Venta:** Confirma pago y venta del carrito; al cerrar desde ventas se vacía carrito y refresca stock.

## 5. Facturar (FrmFacturas)

**Acceso:** Ventas → Facturar.

**Elementos:** **Ventas no facturadas**, **Facturar**.

### Acciones

- **Facturar:** Sesión requerida; seleccione venta y facture; muestra id y cierra ventana.

## 6. Despachar (FrmDespacho)

**Acceso:** Ventas → Despachar.

**Elementos:** **DNI Cliente**, **Id Factura**, **Seleccionar**, árbol **Visualizador facturas**, **Despachar**.

### Acciones

- **Seleccionar:** Carga árbol de facturas (sesión requerida).
- **Despachar:** Ingrese DNI e id de factura; registra despacho (carpeta Facturas despachadas).
- **Ctrl+C en árbol:** Copia texto del nodo seleccionado.

## 7. Solicitud de cotización (FrmCotizacion)

**Acceso:** Compras → Solicitud Cotizacion.

**Elementos:** Productos bajo stock, detalle, **Agregar**, **Modificar cantidad**, **Eliminar**, proveedores, **Añadir proveedor**, **Remover proveedor**, **Registro proveedor**, **Cancelar**, **Finalizar**.

### Acciones

- **Agregar:** Producto + cantidad en cuadro (debe ser > 5); no duplica producto.
- **Modificar cantidad / Eliminar:** Ajusta detalle seleccionado.
- **Añadir proveedor / Remover proveedor:** Asigna o quita proveedor del combo.
- **Registro proveedor:** Abre **FrmRegistroProveedor** modal y refresca combo.
- **Cancelar:** Limpia detalle y habilita combo.
- **Finalizar:** Exige proveedor y al menos un producto; guarda solicitud.

## 8. Orden de compra (FrmOrdenCompra)

**Acceso:** Compras → Orden de Compra.

**Elementos:** **Cotizaciones**, grilla, **Subtotal**, **Eliminar producto**, **Generar Orden**.

### Acciones

- **Cotizaciones:** Carga detalle y subtotal con variación de precio simulada.
- **Eliminar producto:** Quita línea o, si es la última, ofrece borrar la cotización completa.
- **Generar Orden:** Crea orden **Pendiente**; si ya existe, ofrece reemplazar.

## 9. Registro proveedor (FrmRegistroProveedor)

**Acceso:** Desde compras o desde cotización.

**Elementos:** **CUIT**, **Nombre**, **Teléfono**, **Domicilio**, **Email**, **Banco**, **Registrar**, **Cancelar**.

### Acciones

- **Registrar:** Todos los campos; CUIT numérico; guarda y cierra.
- **Cancelar:** Cierra sin guardar.

## 10. Pago proveedor (FrmPagoProveedor)

**Acceso:** Compras → Pagar Orden Compra.

**Elementos:** **Órdenes sin pagar**, grilla, **Realizar Pago**.

### Acciones

- **Combo órdenes:** Muestra detalle de la orden elegida.
- **Realizar Pago:** Marca orden como **Pagado**.

## 11. Recepción (FrmRecepcion)

**Acceso:** Compras → Recepcion Productos.

**Elementos:** Órdenes pagas, **Recibir**, **Comentar**, **Imprimir** (visible).

### Acciones

- **Recibir:** Marca **Recibido** y suma stock de productos.
- **Comentar:** Cuadro de texto; guarda comentario en la orden.
- **Imprimir:** Botón sin manejador en código actual (sin efecto).

## 12. Admin usuarios (AdminUsuarios)

**Acceso:** Admin → Usuarios.

**Elementos:** **Crear Usuario** (DNI, Nombre, Apellido, Email, Teléfono, Contraseña, **Crear**), **Modificar Usuario** (**Verificar**, contraseña, **Modificar**), **Desbloquear**.

### Acciones

- **Crear:** Sesión requerida; genera nombre de usuario automático y muestra resultado.
- **Verificar:** Busca usuario a modificar; si existe habilita cambio de contraseña.
- **Modificar:** Actualiza contraseña del usuario verificado.
- **Desbloquear:** Desbloquea usuario seleccionado en lista de bloqueados.

## 13. Perfiles (FrmPerfiles)

**Acceso:** Admin → Perfiles.

**Elementos:** Familias, patentes, **Agregar >>**, **Configurar**, árbol, **Nueva** + **Guardar**, **Guardar familia**.

### Acciones

- **Configurar:** Carga familia seleccionada en el árbol.
- **Agregar >> (patente/familia):** Añade componente si no estaba asignado.
- **Guardar (nueva familia):** Crea familia por nombre.
- **Guardar familia:** Persiste configuración del árbol.

## 14. Maestro — Productos (FrmMaestro)

**Acceso:** Maestros → Productos.

**Elementos:** Grilla, **Añadir**, **Confirmar**, **Modificar**, **Aplicar**, **Eliminar**, **Cancelar**, **Salir**, **Limpiar**, campos de producto.

### Acciones

- **Añadir / Confirmar:** Nueva fila en grilla y guardado.
- **Modificar / Aplicar:** Edición en panel lateral.
- **Eliminar:** Confirmación y baja.
- **Cancelar / Limpiar / Salir:** Cancelar edición, limpiar campos o cerrar.

## 15. Maestro — Clientes (FrmMaestro)

**Acceso:** Maestros → Clientes.

Misma lógica ABM que productos; además **Serializar** y **Desserializar** (XML del registro seleccionado).

## 16. Maestro — Usuarios (FrmMaestro)

**Acceso:** Maestros → Usuarios.

ABM en grilla; al confirmar alta pide contraseña en cuadro emergente. Serializar/deserializar disponibles en código.

## 17. Maestro — Proveedores (FrmMaestro)

Ítem de menú oculto; ABM incompleto en UI — usar **Registro proveedor**.

## 18. Bitácora de eventos (FrmBitacoraEventos)

**Acceso:** Admin → Bitacora.

**Elementos:** Filtros (usuario, módulo, criticidad, evento, fechas), **Buscar**, **Limpiar**, **Imprimir**, grilla.

### Acciones

- **Buscar:** Lista todo o filtra según criterios.
- **Limpiar:** Restaura filtros y datos iniciales.
- **Imprimir:** Exporta grilla actual a PDF (elige ruta).
- **Clic Nombre de Usuario:** Muestra nombre y apellido.
- **Clic Contenido:** Muestra detalle del evento.

## 19. Control de cambios (FrmControlCambios)

**Acceso:** Admin → Control Cambios.

**Elementos:** Filtros por usuario/DNI/nombre/apellido, **Filtrar**, columna **restaurar**.

### Acciones

- **Filtrar:** Acota el historial mostrado.
- **restaurar:** Confirma y restaura datos del usuario de esa fila.

## 20. Usuario (FrmUsuarios)

**Acceso:** Menú **Usuario**.

**Elementos:** **Cambiar Clave**, **Configurar**, familias/patentes, **Agregar >>**, **Guardar cambios**.

### Acciones

- **Cambiar Clave:** Clave actual y nueva (sesión requerida).
- **Configurar:** Muestra permisos del usuario elegido en combo.
- **Agregar >> / Guardar cambios:** Edita y guarda permisos del usuario.

## 21. Reportes (FrmReportes)

**Acceso:** Reportes.

**Elementos:** **Reporte 1**, **Reporte 2**, **Reporte Inteligente**, **Enter**, **Reset**, visor.

### Acciones

- **Enter:** Genera reporte seleccionado (ventas / proveedores / inteligente).
- **Reset:** Limpia selección y visor.
- **Cambio en combo:** Limpia visor previo.

## 22. Backup (FrmBR)

**Acceso:** Admin → Backup.

### Acciones

- **Realizar Backup:** Elige carpeta; genera .bak y registra operación.
- **Realizar Restore:** Elige .bak; restaura y cierra ventanas hijas (salvo principal/login).

## 23. Integridad DV (FormDV)

**Acceso:** Automático si hay errores DV al iniciar (admin backup).

### Acciones

- **Recalcular:** Recalcula DV, actualiza grilla y cierra si tiene éxito.

## 24. Apéndice — Problemas frecuentes

- **Menú no visible:** Revisar permisos en Admin → Perfiles / Usuarios.
- **Login fallido:** Credenciales o usuario bloqueado (desbloquear en Admin).
- **Carrito:** Sesión, selección de fila, cantidad y stock.
- **Ayuda PDF:** Archivo debe copiarse al compilar junto al .exe.
- **Manual anterior vs. código:** El manual viejo agrupaba por proceso; este borrador sigue **una sección por pantalla** y corrige errores (p. ej. **Ayuda** solo abre PDF; **Realizar Pago** en ventas; **Control Cambios** está en **Admin**, no en Ayuda).

## Referencia rápida — Menú principal

| Menú | Opciones |
|------|----------|
| Ventas | Seleccion Y Carrito, Facturar, Despachar |
| Compras | Solicitud Cotizacion, Orden de Compra, Pagar Orden Compra, Recepcion Productos |
| Maestros | Productos, Clientes, Usuarios |
| Admin | Usuarios, Perfiles, Backup, Bitacora, Control Cambios |
| Otros | Usuario, Reportes, Ayuda (PDF) |