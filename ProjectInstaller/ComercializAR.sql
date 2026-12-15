/*
  ComercializAR - script de instalacion (sin datos operativos).
  Usuario inicial: admin.
*/

USE [ComercializAR]
GO
/****** Object:  Table [dbo].[Bitacora]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Bitacora](
	[contenido] [nvarchar](max) NOT NULL,
	[fecha] [datetime] NOT NULL,
	[usuario] [nvarchar](50) NOT NULL,
	[criticidad] [nvarchar](50) NOT NULL,
	[modulo] [nvarchar](50) NULL,
	[id] [int] IDENTITY(1,1) NOT NULL,
 CONSTRAINT [PK_Bitacora] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[CambiosUsuarios]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[CambiosUsuarios](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[nomUsu] [nvarchar](50) NOT NULL,
	[pass] [nvarchar](max) NULL,
	[bloqueado] [int] NULL,
	[idioma] [nvarchar](50) NULL,
	[nombre] [nvarchar](50) NULL,
	[apellido] [nvarchar](50) NULL,
	[email] [nvarchar](50) NULL,
	[telefono] [nvarchar](50) NULL,
	[dni] [nvarchar](50) NULL,
	[dvh] [nvarchar](max) NULL,
	[fecha] [varchar](50) NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Cliente]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Cliente](
	[id] [nvarchar](50) NOT NULL,
	[nombre] [nvarchar](50) NOT NULL,
	[apellido] [nvarchar](50) NOT NULL,
	[domicilio] [nvarchar](50) NOT NULL,
	[telefono] [nvarchar](50) NOT NULL,
	[dvh] [nvarchar](max) NULL,
 CONSTRAINT [PK_Cliente] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Cotizacion]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Cotizacion](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[fecha] [datetime] NULL,
	[idProveedor] [nvarchar](50) NULL,
	[productos] [nvarchar](max) NULL,
	[total] [nvarchar](50) NULL,
	[dvh] [nvarchar](max) NULL,
 CONSTRAINT [PK_Cotizacion] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[DVV]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[DVV](
	[nombreTabla] [nvarchar](max) NOT NULL,
	[DVV] [nvarchar](max) NOT NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Factura]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Factura](
	[id] [nvarchar](50) NOT NULL,
	[ventaJson] [nvarchar](max) NOT NULL,
	[despachada] [bit] NULL,
	[idCliente] [nvarchar](50) NULL,
 CONSTRAINT [PK_Factura] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[OrdenCompra]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[OrdenCompra](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[idCotizacion] [int] NOT NULL,
	[fecha] [datetime] NULL,
	[estado] [nvarchar](50) NULL,
	[total] [nvarchar](max) NULL,
	[productos] [nvarchar](max) NULL,
	[cuitProveedor] [nvarchar](50) NULL,
	[comentario] [nvarchar](max) NULL,
	[dvh] [nvarchar](max) NULL,
 CONSTRAINT [PK_OrdenCompra] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[PermisoPermiso]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[PermisoPermiso](
	[idPerfilPadre] [nvarchar](50) NOT NULL,
	[idPerfilHijo] [nvarchar](50) NOT NULL
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Permisos]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Permisos](
	[idPermiso] [int] NOT NULL,
	[nombre] [nvarchar](50) NOT NULL,
	[permiso] [nvarchar](50) NULL,
 CONSTRAINT [PK_Permiso] PRIMARY KEY CLUSTERED 
(
	[idPermiso] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Producto]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Producto](
	[nombreProducto] [nvarchar](50) NOT NULL,
	[id] [int] NOT NULL,
	[marcaProducto] [nvarchar](50) NOT NULL,
	[cantidad] [int] NOT NULL,
	[precio] [nvarchar](50) NOT NULL,
	[usuMod] [nvarchar](50) NULL,
	[dvh] [nvarchar](max) NULL,
 CONSTRAINT [PK_Producto] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Proveedor]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Proveedor](
	[CUIT] [nvarchar](50) NOT NULL,
	[email] [nvarchar](50) NULL,
	[nombre] [nvarchar](50) NULL,
	[telefono] [nvarchar](50) NULL,
	[banco] [nvarchar](50) NULL,
	[domicilio] [nvarchar](50) NULL,
	[dvh] [nvarchar](max) NULL,
 CONSTRAINT [PK_Proveedor] PRIMARY KEY CLUSTERED 
(
	[CUIT] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[UsuarioPermiso]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[UsuarioPermiso](
	[nomUsu] [nvarchar](50) NOT NULL,
	[idPermiso] [int] NOT NULL,
 CONSTRAINT [PK_UsuarioPermiso] PRIMARY KEY CLUSTERED 
(
	[nomUsu] ASC,
	[idPermiso] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Usuarios]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Usuarios](
	[nomUsu] [nvarchar](50) NOT NULL,
	[pass] [nvarchar](500) NOT NULL,
	[bloqueado] [int] NULL,
	[idioma] [nvarchar](50) NULL,
	[nombre] [nvarchar](50) NULL,
	[apellido] [nvarchar](50) NULL,
	[email] [nvarchar](50) NULL,
	[telefono] [nvarchar](50) NULL,
	[dni] [nvarchar](50) NULL,
	[dvh] [nvarchar](max) NULL,
 CONSTRAINT [PK_Usuarios] PRIMARY KEY CLUSTERED 
(
	[nomUsu] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Venta]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Venta](
	[productosVendidos] [nvarchar](max) NOT NULL,
	[id] [nvarchar](100) NOT NULL,
	[monto] [nvarchar](50) NOT NULL,
	[fecha] [nvarchar](50) NOT NULL,
	[clienteId] [nvarchar](50) NOT NULL,
	[facturada] [bit] NOT NULL,
	[dvh] [nvarchar](max) NULL,
 CONSTRAINT [PK_Venta] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
GO

ALTER TABLE [dbo].[Bitacora]  WITH CHECK ADD  CONSTRAINT [FK_Bitacora_Usuarios] FOREIGN KEY([usuario])
REFERENCES [dbo].[Usuarios] ([nomUsu])
ON UPDATE CASCADE
GO
ALTER TABLE [dbo].[Bitacora] CHECK CONSTRAINT [FK_Bitacora_Usuarios]
GO
ALTER TABLE [dbo].[Cotizacion]  WITH CHECK ADD  CONSTRAINT [FK_Proveedor_Cotizacion] FOREIGN KEY([idProveedor])
REFERENCES [dbo].[Proveedor] ([CUIT])
GO
ALTER TABLE [dbo].[Cotizacion] CHECK CONSTRAINT [FK_Proveedor_Cotizacion]
GO
ALTER TABLE [dbo].[Factura]  WITH CHECK ADD  CONSTRAINT [FK_Factura_Cliente] FOREIGN KEY([idCliente])
REFERENCES [dbo].[Cliente] ([id])
GO
ALTER TABLE [dbo].[Factura] CHECK CONSTRAINT [FK_Factura_Cliente]
GO
ALTER TABLE [dbo].[OrdenCompra]  WITH CHECK ADD  CONSTRAINT [FK_OrdenCompra_Cotizacion] FOREIGN KEY([idCotizacion])
REFERENCES [dbo].[Cotizacion] ([id])
GO
ALTER TABLE [dbo].[OrdenCompra] CHECK CONSTRAINT [FK_OrdenCompra_Cotizacion]
GO
ALTER TABLE [dbo].[OrdenCompra]  WITH CHECK ADD  CONSTRAINT [FK_OrdenCompra_Proveedor] FOREIGN KEY([cuitProveedor])
REFERENCES [dbo].[Proveedor] ([CUIT])
GO
ALTER TABLE [dbo].[OrdenCompra] CHECK CONSTRAINT [FK_OrdenCompra_Proveedor]
GO
ALTER TABLE [dbo].[Producto]  WITH CHECK ADD  CONSTRAINT [FK_Producto_Usuarios] FOREIGN KEY([usuMod])
REFERENCES [dbo].[Usuarios] ([nomUsu])
GO
ALTER TABLE [dbo].[Producto] CHECK CONSTRAINT [FK_Producto_Usuarios]
GO
ALTER TABLE [dbo].[UsuarioPermiso]  WITH CHECK ADD  CONSTRAINT [FK_UsuarioPermiso_Permiso] FOREIGN KEY([idPermiso])
REFERENCES [dbo].[Permisos] ([idPermiso])
GO
ALTER TABLE [dbo].[UsuarioPermiso] CHECK CONSTRAINT [FK_UsuarioPermiso_Permiso]
GO
ALTER TABLE [dbo].[UsuarioPermiso]  WITH CHECK ADD  CONSTRAINT [FK_UsuarioPermiso_Usuarios] FOREIGN KEY([nomUsu])
REFERENCES [dbo].[Usuarios] ([nomUsu])
ON UPDATE CASCADE
GO
ALTER TABLE [dbo].[UsuarioPermiso] CHECK CONSTRAINT [FK_UsuarioPermiso_Usuarios]
GO
ALTER TABLE [dbo].[Venta]  WITH CHECK ADD  CONSTRAINT [FK_Venta_Cliente] FOREIGN KEY([clienteId])
REFERENCES [dbo].[Cliente] ([id])
GO
ALTER TABLE [dbo].[Venta] CHECK CONSTRAINT [FK_Venta_Cliente]
GO
/****** Object:  StoredProcedure [dbo].[AñadirAStockPredefinido]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[AñadirAStockPredefinido]
	-- Add the parameters for the stored procedure here
	@cantidad int
AS
BEGIN
	update Producto
	set cantidad = @cantidad 
END
GO
/****** Object:  StoredProcedure [dbo].[AutenticarUsuario]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[AutenticarUsuario]
    @nomUsu VARCHAR(50),
    @pass VARCHAR(64),
	@Result INT OUTPUT
AS
BEGIN
  DECLARE @Counter INT;

  -- Check if the user exists in the table
  IF EXISTS(SELECT 1 FROM Usuarios WHERE nomUsu = @nomUsu)
  BEGIN
    -- Get the current counter value for the user
    SELECT @Counter = bloqueado FROM Usuarios WHERE nomUsu = @nomUsu;

    -- Check if the counter field is already at 3
    IF @Counter = 3
    BEGIN
      SET @Result = 0; -- User's counter field is already at 3
    END
    ELSE
    BEGIN
      -- Check if the password matches
      IF EXISTS(SELECT 1 FROM Usuarios WHERE nomUsu = @nomUsu AND pass = @pass)
      BEGIN
		SET @Counter = 0
		UPDATE Usuarios SET bloqueado = @Counter WHERE nomUsu = @nomUsu
        SET @Result = 3; -- User found and password matched
      END
      ELSE
      BEGIN
        SET @Counter = @Counter + 1; -- Increment the counter field
        SET @Result = 2; -- User found but password not matched
        -- Update the counter field in the table
        UPDATE Usuarios SET bloqueado = @Counter WHERE nomUsu = @nomUsu;
      END
    END
  END
  ELSE
  BEGIN
    SET @Result = 1; -- User not found
  END
END
GO
/****** Object:  StoredProcedure [dbo].[CambioContraseña]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[CambioContraseña] 
	@nomUsu VARCHAR(50),
	@pass VARCHAR(64),
	@passNueva VARCHAR(64),
	@dvh NVARCHAR(MAX),
	@Result INT OUTPUT
AS
BEGIN
	SET NOCOUNT ON;

	IF EXISTS(SELECT 1 FROM [dbo].[Usuarios] WHERE nomUsu = @nomUsu AND pass = @pass)
	BEGIN
		UPDATE [dbo].[Usuarios]
		SET pass = @passNueva,
			dvh  = @dvh
		WHERE nomUsu = @nomUsu;

		SET @Result = 1;
	END
	ELSE
	BEGIN 
		SET @Result = 0;
	END
END
GO
/****** Object:  StoredProcedure [dbo].[CrearCliente]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[CrearCliente]
    @id nVARCHAR(50),
    @nombre nVARCHAR(100),
    @apellido nVARCHAR(100),
    @domicilio nVARCHAR(200),
    @telefono nVARCHAR(200),
    @dvh nVARCHAR(MAX)
AS
BEGIN
    INSERT INTO Cliente (id, nombre, apellido, domicilio, telefono, dvh)
    VALUES (@id, @nombre, @apellido, @domicilio, @telefono, @dvh)
END
GO
/****** Object:  StoredProcedure [dbo].[CrearFactura]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[CrearFactura]
	-- Add the parameters for the stored procedure here
	@id nvarchar(100),
	@jsonVenta nvarchar(1000),
	@idCliente nvarchar(50)
AS
BEGIN
	INSERT into Factura (id, ventaJson, idCliente)
	VALUES (@id, @jsonVenta, @idCliente)
	update Venta
	set facturada = 1
	WHERE id = @id
END
GO
/****** Object:  StoredProcedure [dbo].[CrearUsuario]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[CrearUsuario]
  @nomUsu VARCHAR(50),
  @pass VARCHAR(500),
  @nombre VARCHAR(50),
  @apellido VARCHAR(50),
  @email VARCHAR(50),
  @telefono VARCHAR(50),
  @dni VARCHAR(50),
  @dvh VARCHAR(MAX)
AS
BEGIN
  SET NOCOUNT ON
  -- Insert the new user into the table
  INSERT INTO Usuarios (nomUsu, pass, bloqueado, nombre, apellido, email, telefono, dni, dvh)
  VALUES (@nomUsu, @pass, 0, @nombre, @apellido, @email, @telefono, @dni, @dvh);
END
GO
/****** Object:  StoredProcedure [dbo].[CrearVenta]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[CrearVenta]
	-- Add the parameters for the stored procedure here
	@productosVendidos nvarchar(max),
	@id nvarchar(100),
	@monto nvarchar(50),
	@fecha nvarchar(50),
	@idCliente nvarchar(50),
	@dvh nvarchar(max),
	@facturada bit
AS
BEGIN
	INSERT into Venta (productosVendidos, id, monto, fecha, clienteId, facturada, dvh)
	VALUES (@productosVendidos, @id, @monto, @fecha, @idCliente, @facturada, @dvh)
END
GO
/****** Object:  StoredProcedure [dbo].[DesbloquearUsuario]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[DesbloquearUsuario]
	@nomUsu VARCHAR(50)
AS
BEGIN
  SET NOCOUNT ON;
  Update Usuarios
  SET bloqueado = 0
  WHERE nomUsu = @nomUsu
END

GO
/****** Object:  StoredProcedure [dbo].[DespachoFactura]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[DespachoFactura]
    @id NVARCHAR(50),
	@idCliente NVARCHAR (50)
AS
BEGIN
    -- Check if the item exists and the "dispatched" field is not 1
    IF EXISTS (SELECT 1 FROM Factura WHERE id = @id AND idCliente = @idCliente AND despachada <> 1 OR despachada IS NULL)
    BEGIN
        -- Update the "dispatched" field to 1
		SELECT * from Factura WHERE id = @id;
        UPDATE Factura SET despachada = 1 WHERE id = @id;
        	
    END
    ELSE
    BEGIN
        SELECT 'Not found';
    END
END
GO
/****** Object:  StoredProcedure [dbo].[eliminarOrdenCompra]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[eliminarOrdenCompra]
    @idCotizacion INT
AS
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Delete dependent records from OrdenCompra table
        DELETE FROM dbo.OrdenCompra 
        WHERE idCotizacion = @idCotizacion;
        
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
/****** Object:  StoredProcedure [dbo].[eliminarSolicitudCotizacion]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[eliminarSolicitudCotizacion]
    @idCotizacion INT
AS
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Delete dependent records from OrdenCompra table
        DELETE FROM dbo.OrdenCompra 
        WHERE idCotizacion = @idCotizacion;
        
        -- Delete the Cotizacion record
        DELETE FROM dbo.Cotizacion 
        WHERE id = @idCotizacion;
        
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
/****** Object:  StoredProcedure [dbo].[GestionarPermisosUsuario]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- Procedimiento 4: Gestionar permisos de usuario
CREATE   PROCEDURE [dbo].[GestionarPermisosUsuario]
    @nomUsu NVARCHAR(50),
    @permisosIds NVARCHAR(MAX) = NULL, -- JSON array: [1,2,3]
    @accion VARCHAR(10) = 'GET' -- 'GET', 'SET'
AS
BEGIN
    SET NOCOUNT ON;
    
    IF @accion = 'SET'
    BEGIN
        BEGIN TRANSACTION;
        BEGIN TRY
            -- Eliminar permisos existentes
            DELETE FROM UsuarioPermiso WHERE nomUsu = @nomUsu;
            
            -- Insertar nuevos permisos
            IF @permisosIds IS NOT NULL AND @permisosIds != '[]'
            BEGIN
                INSERT INTO UsuarioPermiso (nomUsu, idPermiso)
                SELECT @nomUsu, value
                FROM OPENJSON(@permisosIds);
            END
            
            COMMIT TRANSACTION;
        END TRY
        BEGIN CATCH
            ROLLBACK TRANSACTION;
            THROW;
        END CATCH
    END
    ELSE -- GET
    BEGIN
        SELECT 
            p.idPermiso,
            p.nombre,
            p.permiso,
            CASE WHEN p.permiso IS NULL THEN 1 ELSE 0 END AS EsPerfil
        FROM UsuarioPermiso up
        INNER JOIN Permisos p ON up.idPermiso = p.idPermiso
        WHERE up.nomUsu = @nomUsu
        ORDER BY p.nombre;
    END
END

GO
/****** Object:  StoredProcedure [dbo].[getAllOrdenes]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[getAllOrdenes] 
	
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    -- Insert statements for procedure here
	SELECT * FROM OrdenCompra
END
GO
/****** Object:  StoredProcedure [dbo].[getAllProveedores]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[getAllProveedores] 
	
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    -- Insert statements for procedure here
	SELECT * FROM Proveedor
END
GO
/****** Object:  StoredProcedure [dbo].[getAllSolicitudesCotizacion]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[getAllSolicitudesCotizacion] 
	
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    -- Insert statements for procedure here
	SELECT * FROM Cotizacion
END
GO
/****** Object:  StoredProcedure [dbo].[getListaProductosEnStock]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[getListaProductosEnStock] 
AS
BEGIN
    -- Insert statements for procedure here
	SELECT * from Producto WHERE cantidad > 0;
END
GO
/****** Object:  StoredProcedure [dbo].[getProveedorByCUIT]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[getProveedorByCUIT] 
	@CUIT nvarchar(50)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    -- Insert statements for procedure here
	SELECT * FROM Proveedor WHERE CUIT = @CUIT;
END
GO
/****** Object:  StoredProcedure [dbo].[GetUsuariosBloqueados]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[GetUsuariosBloqueados]
AS
BEGIN
  SET NOCOUNT ON;

  SELECT nomUsu
  FROM Usuarios
  WHERE bloqueado = 3;
END

GO
/****** Object:  StoredProcedure [dbo].[GetVentasNoFacturadas]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[GetVentasNoFacturadas]
AS
BEGIN
	Select * from Venta
	where facturada = 0
END
GO
/****** Object:  StoredProcedure [dbo].[GuardarComponente]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[GuardarComponente]
    @nombre NVARCHAR(50),
	@permiso NVARCHAR(50)
AS
BEGIN
	DECLARE @ultimoId INT;
	SELECT @ultimoId = MAX(idPermiso) FROM Permisos
	DECLARE @nuevoId int = ISNULL(@ultimoId, 0) + 1;
	insert into Permisos (nombre,permiso, idPermiso) values (@nombre,@permiso, @nuevoId);  SELECT idPermiso AS LastID FROM Permisos WHERE idPermiso = @@Identity
END

GO
/****** Object:  StoredProcedure [dbo].[GuardarFamiliaPaso1]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[GuardarFamiliaPaso1]
    @id INT
AS
BEGIN
    delete from PermisoPermiso where idPerfilPadre=@id
END

GO
/****** Object:  StoredProcedure [dbo].[GuardarFamiliaPaso2]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[GuardarFamiliaPaso2]
    @idPadre INT,
	@idHijo INT
AS
BEGIN
    insert into PermisoPermiso (idPerfilPadre,idPerfilHijo) values (@idPadre,@idHijo)
END

GO
/****** Object:  StoredProcedure [dbo].[GuardarJerarquiaPerfil]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- Procedimiento 2: Guardar jerarquía completa de un perfil
CREATE   PROCEDURE [dbo].[GuardarJerarquiaPerfil]
    @idPerfil INT,
    @hijosIds NVARCHAR(MAX) -- JSON array: [1,2,3,4]
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;
    
    BEGIN TRY
        -- Eliminar relaciones existentes
        DELETE FROM PermisoPermiso WHERE idPerfilPadre = @idPerfil;
        
        -- Insertar nuevas relaciones si hay hijos
        IF @hijosIds IS NOT NULL AND @hijosIds != '[]'
        BEGIN
            INSERT INTO PermisoPermiso (idPerfilPadre, idPerfilHijo)
            SELECT @idPerfil, value
            FROM OPENJSON(@hijosIds);
        END
        
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END

GO
/****** Object:  StoredProcedure [dbo].[GuardarPerfilPaso1]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[GuardarPerfilPaso1]
    @nomUsu NVARCHAR(50)
AS
BEGIN
    delete from UsuarioPermiso where nomUsu=@nomUsu
END

GO
/****** Object:  StoredProcedure [dbo].[GuardarPerfilPaso2]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[GuardarPerfilPaso2]
    @nomUsu NVARCHAR(50),
	@idPermiso INT
AS
BEGIN
   insert into UsuarioPermiso (nomUsu, idPermiso) values (@nomUsu, @idPermiso)
END

GO
/****** Object:  StoredProcedure [dbo].[guardarSolicitudCotizacion]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[guardarSolicitudCotizacion] 
	@Fecha datetime,
	@IdProveedor nvarchar(50),
	@Productos nvarchar(max),
	@Total nvarchar(50),
	@dvh nvarchar(max)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    -- Insert statements for procedure here
	INSERT into Cotizacion(fecha, idProveedor, productos, total, dvh)
	VALUES (@Fecha, @IdProveedor, @Productos, @Total, @dvh)
END
GO
/****** Object:  StoredProcedure [dbo].[LookupCliente]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[LookupCliente] 
	@id VARCHAR(50),
	@Result INT OUTPUT
AS
BEGIN
    IF EXISTS(SELECT 1 FROM Cliente WHERE id = @id)
	BEGIN
		SET @Result = 1;
	END
	ELSE
	BEGIN
		SET @Result = 0;
	END
END
GO
/****** Object:  StoredProcedure [dbo].[lookupMensajesBitacora]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[lookupMensajesBitacora]
(
    @usuario VARCHAR(50) = NULL,
    @FromDate DATETIME = NULL,
    @ToDate DATETIME = NULL,
	@modulo VARCHAR(50) = NULL,
	@criticidad INT = NULL,
    @evento VARCHAR(50) = NULL
)
AS
BEGIN
	SET NOCOUNT ON;
    -- Start of the SELECT statement
    SELECT *
    FROM Bitacora -- Replace with your actual table name

    -- Check and apply filters based on parameters
    WHERE
        (@usuario IS NULL OR usuario = @usuario) AND
		(@modulo IS NULL OR modulo = @modulo) AND
		(@criticidad IS NULL OR criticidad = @criticidad) AND
        (
            (@FromDate IS NULL OR fecha >= @FromDate) AND
			(@ToDate IS NULL OR fecha <= @ToDate)
        ) AND
        (@evento IS NULL OR contenido = @evento)
		ORDER BY fecha DESC;

    -- End of the SELECT statement
END

GO
/****** Object:  StoredProcedure [dbo].[lookupMensajesBitacoraCambios]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Tom>
-- Create date: <17/11/2024,,>
-- Description:	<Trae los msj de la bitácora de cambios según parámetros,,>
-- =============================================
CREATE PROCEDURE [dbo].[lookupMensajesBitacoraCambios]
(
    @usuMod VARCHAR(50) = NULL,
    @FromDate DATETIME = NULL,
    @ToDate DATETIME = NULL,
	@idOp INT = NULL,
	@nombreProducto VARCHAR(50) = NULL,
	@activo INT = NULL,
	@marcaProducto VARCHAR(50) = NULL,
	@idProducto INT = NULL,
	@tipoOp VARCHAR(50) = NULL
)
AS
BEGIN
	SET NOCOUNT ON;
    -- Start of the SELECT statement
    SELECT *
    FROM ProductoHistorico -- Replace with your actual table name

    -- Check and apply filters based on parameters
    WHERE
        (@usuMod IS NULL OR usuMod = @usuMod) AND
		(@idOp IS NULL OR idOp = @idOp) AND
		(@idProducto IS NULL OR id = @idProducto) AND
		(@nombreProducto IS NULL OR nombreProducto = @nombreProducto) AND
		(@activo IS NULL OR activo = @activo) AND
		(@tipoOp IS NULL OR tipoOp = @tipoOp) AND
		(@marcaProducto IS NULL OR marcaProducto = @marcaProducto) AND

        (
            (@FromDate IS NULL OR fechaMod >= @FromDate) AND
			(@ToDate IS NULL OR fechaMod <= @ToDate)
        )
		ORDER BY activo DESC, fechaMod DESC;

    -- End of the SELECT statement
END
GO
/****** Object:  StoredProcedure [dbo].[LookupUsuario]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[LookupUsuario]
    @nomUsu VARCHAR(50),
	@Result INT OUTPUT
AS
BEGIN
    IF EXISTS(SELECT 1 FROM Usuarios WHERE nomUsu = @nomUsu)
	BEGIN
		SET @Result = 1;
	END
	ELSE
	BEGIN
		SET @Result = 0;
	END
END
GO
/****** Object:  StoredProcedure [dbo].[ModificarNombreUsuario]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[ModificarNombreUsuario]
  @usuViejo VARCHAR(50),
  @usuNuevo VARCHAR(50),
  @dvh NVARCHAR(MAX),
  @Result INT OUTPUT
AS
BEGIN
  SET NOCOUNT ON;
  -- Check if the new username already exists
  IF EXISTS(SELECT 1 FROM Usuarios WHERE nomUsu = @usuNuevo)
  BEGIN
    SET @Result = 0;
  END

  -- Update the username
  UPDATE Usuarios
  SET nomUsu = @usuNuevo, 
      dvh = @dvh
  WHERE nomUsu = @usuViejo;
  SET @Result = 1;
END
GO
/****** Object:  StoredProcedure [dbo].[ObtenerComponentesConJerarquia]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- Procedimiento 3: Obtener componentes con jerarquía
CREATE   PROCEDURE [dbo].[ObtenerComponentesConJerarquia]
    @idPerfil INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    IF @idPerfil IS NULL
    BEGIN
        -- Obtener todos los componentes raíz (sin jerarquía)
        SELECT 
            idPermiso,
            nombre,
            permiso,
            CASE WHEN permiso IS NULL THEN 1 ELSE 0 END AS EsPerfil
        FROM Permisos
        ORDER BY nombre;
    END
    ELSE
    BEGIN
        -- Obtener jerarquía recursiva de un perfil específico
        WITH JerarquiaRecursiva AS (
            -- Nivel base: hijos directos
            SELECT 
                pp.idPerfilPadre,
                pp.idPerfilHijo,
                p.nombre,
                p.permiso,
                1 AS Nivel
            FROM PermisoPermiso pp
            INNER JOIN Permisos p ON pp.idPerfilHijo = p.idPermiso
            WHERE pp.idPerfilPadre = @idPerfil
            
            UNION ALL
            
            -- Niveles recursivos
            SELECT 
                pp.idPerfilPadre,
                pp.idPerfilHijo,
                p.nombre,
                p.permiso,
                jr.Nivel + 1
            FROM PermisoPermiso pp
            INNER JOIN Permisos p ON pp.idPerfilHijo = p.idPermiso
            INNER JOIN JerarquiaRecursiva jr ON pp.idPerfilPadre = jr.idPerfilHijo
        )
        SELECT DISTINCT
            idPerfilPadre,
            idPerfilHijo AS idPermiso,
            nombre,
            permiso,
            Nivel,
            CASE WHEN permiso IS NULL THEN 1 ELSE 0 END AS EsPerfil
        FROM JerarquiaRecursiva
        ORDER BY Nivel, nombre;
    END
END

GO
/****** Object:  StoredProcedure [dbo].[pagarOrdenCompra]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[pagarOrdenCompra]
    @idOrdenCompra INT
AS
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Get the associated Cotizacion ID
        DECLARE @idCotizacion INT;
        
        SELECT @idCotizacion = idCotizacion
        FROM dbo.OrdenCompra
        WHERE id = @idOrdenCompra;
        
        -- If OrdenCompra exists, delete the associated Cotizacion
        IF @idCotizacion IS NOT NULL
        BEGIN
            DELETE FROM dbo.Cotizacion
            WHERE id = @idCotizacion;
        END
        
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
/****** Object:  StoredProcedure [dbo].[RemoverDeStock]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[RemoverDeStock]
	-- Add the parameters for the stored procedure here
	@Id Nvarchar(50),
	@Cantidad INT,
	@Usuario Nvarchar(50),
	@dvh NVARCHAR(MAX)
AS
BEGIN
	Update Producto
	set cantidad = cantidad - @Cantidad, usuMod = @Usuario, dvh = @dvh
	WHERE id = @Id
END
GO
/****** Object:  StoredProcedure [dbo].[TraerFamilias]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[TraerFamilias]
AS
BEGIN
	SELECT * FROM Permisos where permiso is NULL
END
GO
/****** Object:  StoredProcedure [dbo].[TraerPermisosByUsuario]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[TraerPermisosByUsuario]
    @nomUsu NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT p.*
    FROM UsuarioPermiso up
    INNER JOIN Permisos p ON up.idPermiso = p.idPermiso
    WHERE up.nomUsu = @nomUsu;
END

GO
/****** Object:  StoredProcedure [dbo].[TraerTodasPatentes]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[TraerTodasPatentes] 
AS
BEGIN
	SELECT * FROM Permisos p
	WHERE p.permiso IS NOT NULL;
END
GO
/****** Object:  StoredProcedure [dbo].[TraerTodosUsuarios]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[TraerTodosUsuarios]
AS
BEGIN
	SELECT * FROM Usuarios
END
GO
/****** Object:  StoredProcedure [dbo].[UpsertComponente]    Script Date: 23-Nov-26 4:01:35 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- Procedimiento 1: Guardar o actualizar un componente (perfil o permiso)
CREATE   PROCEDURE [dbo].[UpsertComponente]
    @idPermiso INT = NULL OUTPUT,
    @nombre NVARCHAR(50),
    @permiso NVARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    IF @idPermiso IS NULL OR @idPermiso = 0
    BEGIN
        -- Insertar nuevo componente
        INSERT INTO Permisos (nombre, permiso) 
        VALUES (@nombre, @permiso);
        SET @idPermiso = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        -- Actualizar componente existente
        UPDATE Permisos 
        SET nombre = @nombre, permiso = @permiso
        WHERE idPermiso = @idPermiso;
    END
    
    SELECT @idPermiso AS IdPermiso;
END

GO

-- Control de cambios
/*
  Control de cambios — alineado con db backup 24112026.sql

  CambiosUsuarios (backup): mismas columnas que Usuarios + id + fecha.
  Extensiones mínimas (no reemplazan el modelo original):
    - tipoOperacion, nomUsuVigente, descripcion → saber QUÉ deshacer y localizar el login actual
  CambiosUsuariosPermiso (interna, no visible en UI): copia de UsuarioPermiso solo
    cuando cambia el login o en baja (nunca se toca dbo.Permisos).

  Reglas:
    - Un solo pendiente por DNI.
    - Sin triggers en dbo.Permisos ni en dbo.UsuarioPermiso.
    - MODIFICACION/BAJA: guarda fila anterior de usuario.
    - Si cambia nomUsu: actualizar solo dbo.UsuarioPermiso (+ snapshot interno para rollback).
    - UPDATE ignorado si solo cambia bloqueado (login) o solo dvh (integridad).
    - Cambios en UsuarioPermiso vía la app (GuardarPerfil) no disparan este control.
    - DELETE: trigger INSTEAD OF en Usuarios.
*/
USE [ComercializAR];
GO

IF COL_LENGTH('dbo.CambiosUsuarios', 'tipoOperacion') IS NULL
    ALTER TABLE dbo.CambiosUsuarios ADD tipoOperacion NVARCHAR(20) NULL;
GO
IF COL_LENGTH('dbo.CambiosUsuarios', 'nomUsuVigente') IS NULL
    ALTER TABLE dbo.CambiosUsuarios ADD nomUsuVigente NVARCHAR(50) NULL;
GO
IF COL_LENGTH('dbo.CambiosUsuarios', 'descripcion') IS NULL
    ALTER TABLE dbo.CambiosUsuarios ADD descripcion NVARCHAR(500) NULL;
GO

/* El backup define id IDENTITY pero sin PK; la FK de CambiosUsuariosPermiso la requiere. */
IF NOT EXISTS (
    SELECT 1
    FROM sys.key_constraints
    WHERE parent_object_id = OBJECT_ID(N'dbo.CambiosUsuarios')
      AND type = N'PK'
)
BEGIN
    ALTER TABLE dbo.CambiosUsuarios
    ADD CONSTRAINT PK_CambiosUsuarios PRIMARY KEY CLUSTERED (id);
END;
GO

IF OBJECT_ID('dbo.CambiosUsuariosPermiso', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.CambiosUsuariosPermiso (
        idCambio INT NOT NULL,
        idPermiso INT NOT NULL,
        CONSTRAINT PK_CambiosUsuariosPermiso PRIMARY KEY (idCambio, idPermiso),
        CONSTRAINT FK_CambiosUsuariosPermiso_Cambio FOREIGN KEY (idCambio)
            REFERENCES dbo.CambiosUsuarios (id) ON DELETE CASCADE,
        CONSTRAINT FK_CambiosUsuariosPermiso_Permiso FOREIGN KEY (idPermiso)
            REFERENCES dbo.Permisos (idPermiso)
    );
END;
GO

IF OBJECT_ID('dbo.trg_Usuarios_CambiosUsuarios', 'TR') IS NOT NULL
    DROP TRIGGER dbo.trg_Usuarios_CambiosUsuarios;
GO
IF OBJECT_ID('dbo.trg_Usuarios_CambiosUsuarios_Delete', 'TR') IS NOT NULL
    DROP TRIGGER dbo.trg_Usuarios_CambiosUsuarios_Delete;
GO

/* INSERT y UPDATE (AFTER) */
CREATE TRIGGER dbo.trg_Usuarios_CambiosUsuarios
ON dbo.Usuarios
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF ISNULL(CAST(SESSION_CONTEXT(N'SkipCambiosUsuariosTrigger') AS int), 0) = 1
        RETURN;

  /* ---------- ALTA ---------- */
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        DELETE CU
        FROM dbo.CambiosUsuarios CU
        INNER JOIN inserted i ON CU.dni = i.dni;

        INSERT INTO dbo.CambiosUsuarios (
            nomUsu, pass, bloqueado, idioma, nombre, apellido, email, telefono, dni, dvh, fecha,
            tipoOperacion, nomUsuVigente, descripcion
        )
        SELECT
            i.nomUsu, i.pass, i.bloqueado, i.idioma, i.nombre, i.apellido, i.email, i.telefono, i.dni, i.dvh,
            CONVERT(varchar(50), SYSDATETIME(), 120),
            N'ALTA',
            i.nomUsu,
            N'Deshacer alta — login "' + ISNULL(i.nomUsu, N'') + N'", '
                + ISNULL(i.nombre, N'') + N' ' + ISNULL(i.apellido, N'') + N', DNI ' + ISNULL(i.dni, N'')
        FROM inserted i
        WHERE i.dni IS NOT NULL;
    END

    /* ---------- MODIFICACION ---------- */
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        DECLARE @mapMod TABLE (
            idCambio INT NOT NULL,
            nomUsuAnt NVARCHAR(50) NOT NULL,
            nomUsuVigente NVARCHAR(50) NOT NULL
        );

        DECLARE @pares TABLE (
            nomUsuAnt NVARCHAR(50) NOT NULL,
            passAnt NVARCHAR(MAX) NULL,
            bloqueadoAnt INT NULL,
            idiomaAnt NVARCHAR(50) NULL,
            nombreAnt NVARCHAR(50) NULL,
            apellidoAnt NVARCHAR(50) NULL,
            emailAnt NVARCHAR(50) NULL,
            telefonoAnt NVARCHAR(50) NULL,
            dniAnt NVARCHAR(50) NULL,
            dvhAnt NVARCHAR(MAX) NULL,
            nomUsuVigente NVARCHAR(50) NOT NULL,
            dniNuevo NVARCHAR(50) NULL
        );

        INSERT INTO @pares (
            nomUsuAnt, passAnt, bloqueadoAnt, idiomaAnt, nombreAnt, apellidoAnt,
            emailAnt, telefonoAnt, dniAnt, dvhAnt, nomUsuVigente, dniNuevo
        )
        SELECT
            d.nomUsu,
            d.pass,
            d.bloqueado,
            d.idioma,
            d.nombre,
            d.apellido,
            d.email,
            d.telefono,
            d.dni,
            d.dvh,
            i.nomUsu,
            i.dni
        FROM (
            SELECT *, ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS rn FROM deleted
        ) d
        INNER JOIN (
            SELECT *, ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS rn FROM inserted
        ) i ON d.rn = i.rn
        WHERE
            /* Ignorar login (solo bloqueado), recálculo DV (solo dvh), etc. */
            ISNULL(d.nomUsu, N'') <> ISNULL(i.nomUsu, N'')
            OR ISNULL(d.pass, N'') <> ISNULL(i.pass, N'')
            OR ISNULL(d.idioma, N'') <> ISNULL(i.idioma, N'')
            OR ISNULL(d.nombre, N'') <> ISNULL(i.nombre, N'')
            OR ISNULL(d.apellido, N'') <> ISNULL(i.apellido, N'')
            OR ISNULL(d.email, N'') <> ISNULL(i.email, N'')
            OR ISNULL(CAST(d.telefono AS NVARCHAR(50)), N'') <> ISNULL(CAST(i.telefono AS NVARCHAR(50)), N'')
            OR ISNULL(d.dni, N'') <> ISNULL(i.dni, N'');

        IF NOT EXISTS (SELECT 1 FROM @pares)
            RETURN;

        DELETE CU
        FROM dbo.CambiosUsuarios CU
        INNER JOIN @pares p ON CU.dni = p.dniAnt OR CU.dni = p.dniNuevo;

        INSERT INTO dbo.CambiosUsuarios (
            nomUsu, pass, bloqueado, idioma, nombre, apellido, email, telefono, dni, dvh, fecha,
            tipoOperacion, nomUsuVigente, descripcion
        )
        OUTPUT inserted.id, inserted.nomUsu, inserted.nomUsuVigente
            INTO @mapMod (idCambio, nomUsuAnt, nomUsuVigente)
        SELECT
            p.nomUsuAnt, p.passAnt, p.bloqueadoAnt, p.idiomaAnt, p.nombreAnt, p.apellidoAnt,
            p.emailAnt, p.telefonoAnt, p.dniAnt, p.dvhAnt,
            CONVERT(varchar(50), SYSDATETIME(), 120),
            N'MODIFICACION',
            p.nomUsuVigente,
            N'Restaurar datos anteriores — login guardado "' + ISNULL(p.nomUsuAnt, N'') + N'"'
                + CASE WHEN p.nomUsuAnt <> p.nomUsuVigente
                    THEN N' (login actual en sistema: "' + ISNULL(p.nomUsuVigente, N'') + N'")'
                    ELSE N''
                  END
                + N', ' + ISNULL(p.nombreAnt, N'') + N' ' + ISNULL(p.apellidoAnt, N'') + N', DNI '
                + ISNULL(p.dniAnt, N'')
        FROM @pares p
        WHERE p.dniAnt IS NOT NULL;

        /* Solo si cambió el login: propagar a UsuarioPermiso (tabla relacional; dbo.Permisos no se toca). */
        UPDATE up
        SET nomUsu = m.nomUsuVigente
        FROM dbo.UsuarioPermiso up
        INNER JOIN @mapMod m ON m.nomUsuAnt = up.nomUsu
        WHERE m.nomUsuAnt <> m.nomUsuVigente;

        /* Snapshot interno de vínculos solo cuando hubo cambio de login (rollback de renombre). */
        INSERT INTO dbo.CambiosUsuariosPermiso (idCambio, idPermiso)
        SELECT m.idCambio, up.idPermiso
        FROM @mapMod m
        INNER JOIN dbo.UsuarioPermiso up ON up.nomUsu = m.nomUsuVigente
        WHERE m.nomUsuAnt <> m.nomUsuVigente;
    END
END;
GO

/* DELETE: INSTEAD OF para capturar permisos antes de eliminarlos */
CREATE TRIGGER dbo.trg_Usuarios_CambiosUsuarios_Delete
ON dbo.Usuarios
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF ISNULL(CAST(SESSION_CONTEXT(N'SkipCambiosUsuariosTrigger') AS int), 0) = 1
    BEGIN
        DELETE up
        FROM dbo.UsuarioPermiso up
        INNER JOIN deleted d ON up.nomUsu = d.nomUsu;

        DELETE u
        FROM dbo.Usuarios u
        INNER JOIN deleted d ON u.nomUsu = d.nomUsu;
        RETURN;
    END

    DECLARE @mapBaja TABLE (idCambio INT NOT NULL, nomUsuAnt NVARCHAR(50) NOT NULL);

    DELETE CU
    FROM dbo.CambiosUsuarios CU
    INNER JOIN deleted d ON CU.dni = d.dni;

    INSERT INTO dbo.CambiosUsuarios (
        nomUsu, pass, bloqueado, idioma, nombre, apellido, email, telefono, dni, dvh, fecha,
        tipoOperacion, nomUsuVigente, descripcion
    )
    OUTPUT inserted.id, inserted.nomUsu INTO @mapBaja (idCambio, nomUsuAnt)
    SELECT
        d.nomUsu, d.pass, d.bloqueado, d.idioma, d.nombre, d.apellido, d.email, d.telefono, d.dni, d.dvh,
        CONVERT(varchar(50), SYSDATETIME(), 120),
        N'BAJA',
        NULL,
        N'Restaurar usuario eliminado — login "' + ISNULL(d.nomUsu, N'') + N'", '
            + ISNULL(d.nombre, N'') + N' ' + ISNULL(d.apellido, N'') + N', DNI ' + ISNULL(d.dni, N'')
    FROM deleted d
    WHERE d.dni IS NOT NULL;

    INSERT INTO dbo.CambiosUsuariosPermiso (idCambio, idPermiso)
    SELECT m.idCambio, up.idPermiso
    FROM @mapBaja m
    INNER JOIN dbo.UsuarioPermiso up ON up.nomUsu = m.nomUsuAnt;

    DELETE up
    FROM dbo.UsuarioPermiso up
    INNER JOIN deleted d ON up.nomUsu = d.nomUsu;

    DELETE u
    FROM dbo.Usuarios u
    INNER JOIN deleted d ON u.nomUsu = d.nomUsu;
END;
GO

IF OBJECT_ID('dbo.RestaurarUsuarioDesdeCambio', 'P') IS NOT NULL
    DROP PROCEDURE dbo.RestaurarUsuarioDesdeCambio;
GO

CREATE PROCEDURE dbo.RestaurarUsuarioDesdeCambio
    @idCambio INT,
    @Result INT OUTPUT,
    @Mensaje NVARCHAR(500) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;
    SET @Mensaje = N'';

    DECLARE
        @tipo NVARCHAR(20),
        @nomUsu NVARCHAR(50),
        @pass NVARCHAR(MAX),
        @bloqueado INT,
        @idioma NVARCHAR(50),
        @nombre NVARCHAR(50),
        @apellido NVARCHAR(50),
        @email NVARCHAR(50),
        @telefono NVARCHAR(50),
        @dni NVARCHAR(50),
        @dvh NVARCHAR(MAX),
        @nomUsuVigente NVARCHAR(50),
        @descripcion NVARCHAR(500),
        @loginFinal NVARCHAR(50);

    SELECT
        @tipo = tipoOperacion,
        @nomUsu = nomUsu,
        @pass = pass,
        @bloqueado = bloqueado,
        @idioma = idioma,
        @nombre = nombre,
        @apellido = apellido,
        @email = email,
        @telefono = telefono,
        @dni = dni,
        @dvh = dvh,
        @nomUsuVigente = nomUsuVigente,
        @descripcion = descripcion
    FROM dbo.CambiosUsuarios
    WHERE id = @idCambio;

    IF @tipo IS NULL
    BEGIN
        SET @Mensaje = N'No se encontró el registro de cambio.';
        RETURN;
    END

    BEGIN TRY
        EXEC sp_set_session_context @key = N'SkipCambiosUsuariosTrigger', @value = 1;

        IF @tipo = N'ALTA'
        BEGIN
            IF @nomUsuVigente IS NULL OR NOT EXISTS (SELECT 1 FROM dbo.Usuarios WHERE nomUsu = @nomUsuVigente)
            BEGIN
                SET @Mensaje = N'El usuario ya no existe; no hay alta que deshacer.';
                GOTO fin;
            END
            DELETE FROM dbo.UsuarioPermiso WHERE nomUsu = @nomUsuVigente;
            DELETE FROM dbo.Usuarios WHERE nomUsu = @nomUsuVigente;
            SET @Mensaje = N'Alta deshecha correctamente.';
        END
        ELSE IF @tipo = N'BAJA'
        BEGIN
            IF EXISTS (SELECT 1 FROM dbo.Usuarios WHERE nomUsu = @nomUsu)
            BEGIN
                SET @Mensaje = N'Ya existe un usuario con ese login; no se puede restaurar el eliminado.';
                GOTO fin;
            END
            IF @dni IS NOT NULL AND EXISTS (SELECT 1 FROM dbo.Usuarios WHERE dni = @dni)
            BEGIN
                SET @Mensaje = N'Ya existe un usuario con ese DNI; no se puede restaurar el eliminado.';
                GOTO fin;
            END

            INSERT INTO dbo.Usuarios (nomUsu, pass, bloqueado, idioma, nombre, apellido, email, telefono, dni, dvh)
            VALUES (@nomUsu, @pass, @bloqueado, @idioma, @nombre, @apellido, @email, @telefono, @dni, @dvh);

            SET @loginFinal = @nomUsu;
            DELETE FROM dbo.UsuarioPermiso WHERE nomUsu = @loginFinal;
            INSERT INTO dbo.UsuarioPermiso (nomUsu, idPermiso)
            SELECT @loginFinal, cp.idPermiso
            FROM dbo.CambiosUsuariosPermiso cp
            WHERE cp.idCambio = @idCambio;

            SET @Mensaje = N'Usuario restaurado correctamente.';
        END
        ELSE IF @tipo = N'MODIFICACION'
        BEGIN
            IF @nomUsuVigente IS NULL OR NOT EXISTS (SELECT 1 FROM dbo.Usuarios WHERE nomUsu = @nomUsuVigente)
            BEGIN
                SET @Mensaje = N'No se encontró el usuario actual en el sistema.';
                GOTO fin;
            END

            IF @nomUsu IS NOT NULL AND EXISTS (SELECT 1 FROM dbo.Usuarios WHERE nomUsu = @nomUsu AND nomUsu <> @nomUsuVigente)
            BEGIN
                SET @Mensaje = N'El login a restaurar ya está en uso por otro usuario.';
                GOTO fin;
            END

            UPDATE dbo.Usuarios
            SET
                nomUsu = @nomUsu,
                pass = @pass,
                bloqueado = @bloqueado,
                idioma = @idioma,
                nombre = @nombre,
                apellido = @apellido,
                email = @email,
                telefono = @telefono,
                dni = @dni,
                dvh = @dvh
            WHERE nomUsu = @nomUsuVigente;

            SET @loginFinal = @nomUsu;

            IF EXISTS (SELECT 1 FROM dbo.CambiosUsuariosPermiso WHERE idCambio = @idCambio)
            BEGIN
                DELETE FROM dbo.UsuarioPermiso WHERE nomUsu = @loginFinal;
                INSERT INTO dbo.UsuarioPermiso (nomUsu, idPermiso)
                SELECT @loginFinal, cp.idPermiso
                FROM dbo.CambiosUsuariosPermiso cp
                WHERE cp.idCambio = @idCambio;
            END

            SET @Mensaje = N'Usuario restaurado a la versión anterior.';
        END
        ELSE
        BEGIN
            SET @Mensaje = N'Tipo de operación no reconocido.';
            GOTO fin;
        END

        DELETE FROM dbo.CambiosUsuarios WHERE id = @idCambio;
        SET @Result = 1;
        IF @descripcion IS NOT NULL AND LEN(@descripcion) > 0
            SET @Mensaje = @Mensaje + N' ' + @descripcion;

        fin:
        EXEC sp_set_session_context @key = N'SkipCambiosUsuariosTrigger', @value = 0;
    END TRY
    BEGIN CATCH
        EXEC sp_set_session_context @key = N'SkipCambiosUsuariosTrigger', @value = 0;
        SET @Result = -1;
        SET @Mensaje = ERROR_MESSAGE();
    END CATCH
END;
GO

-- Datos iniciales minimos
USE [ComercializAR];
GO
INSERT [dbo].[Permisos] ([idPermiso], [nombre], [permiso]) VALUES (1, N'admin_usuarios', N'admin_usuarios');
INSERT [dbo].[Permisos] ([idPermiso], [nombre], [permiso]) VALUES (2, N'admin_perfiles', N'admin_perfiles');
INSERT [dbo].[Permisos] ([idPermiso], [nombre], [permiso]) VALUES (3, N'admin_idiomas', N'admin_idiomas');
INSERT [dbo].[Permisos] ([idPermiso], [nombre], [permiso]) VALUES (4, N'admin_backup', N'admin_backup');
INSERT [dbo].[Permisos] ([idPermiso], [nombre], [permiso]) VALUES (5, N'admin_bitacora', N'admin_bitacora');
INSERT [dbo].[Permisos] ([idPermiso], [nombre], [permiso]) VALUES (6, N'maestros_productos', N'maestros_productos');
INSERT [dbo].[Permisos] ([idPermiso], [nombre], [permiso]) VALUES (7, N'maestros_clientes', N'maestros_clientes')
INSERT [dbo].[Permisos] ([idPermiso], [nombre], [permiso]) VALUES (9, N'usuario', N'usuario');
INSERT [dbo].[Permisos] ([idPermiso], [nombre], [permiso]) VALUES (10, N'ventas_select', N'ventas_select');
INSERT [dbo].[Permisos] ([idPermiso], [nombre], [permiso]) VALUES (11, N'ventas_facturar', N'ventas_facturar');
INSERT [dbo].[Permisos] ([idPermiso], [nombre], [permiso]) VALUES (12, N'ventas_despachar', N'ventas_despachar');
INSERT [dbo].[Permisos] ([idPermiso], [nombre], [permiso]) VALUES (13, N'compras', N'compras');
INSERT [dbo].[Permisos] ([idPermiso], [nombre], [permiso]) VALUES (14, N'reportes', N'reportes');
INSERT [dbo].[Permisos] ([idPermiso], [nombre], [permiso]) VALUES (15, N'testFamilia', NULL);
INSERT [dbo].[Permisos] ([idPermiso], [nombre], [permiso]) VALUES (16, N'test2familia', NULL);
INSERT [dbo].[Permisos] ([idPermiso], [nombre], [permiso]) VALUES (17, N'compras_pagar', N'compras_pagar');
INSERT [dbo].[Permisos] ([idPermiso], [nombre], [permiso]) VALUES (18, N'compras_solicitar', N'compras_solicitar');
INSERT [dbo].[Permisos] ([idPermiso], [nombre], [permiso]) VALUES (19, N'cajero', NULL);
INSERT [dbo].[Permisos] ([idPermiso], [nombre], [permiso]) VALUES (20, N'admin', NULL);
INSERT [dbo].[Permisos] ([idPermiso], [nombre], [permiso]) VALUES (21, N'compras_cotizar', N'compras_cotizar');
INSERT [dbo].[Permisos] ([idPermiso], [nombre], [permiso]) VALUES (22, N'compras_almacenista', N'compras_almacenista');
INSERT [dbo].[Permisos] ([idPermiso], [nombre], [permiso]) VALUES (23, N'compras_registroProveedor', N'compras_registroProveedor');
INSERT [dbo].[Permisos] ([idPermiso], [nombre], [permiso]) VALUES (24, N'vendedor', NULL);
INSERT [dbo].[Permisos] ([idPermiso], [nombre], [permiso]) VALUES (25, N'despachador', NULL);
INSERT [dbo].[Permisos] ([idPermiso], [nombre], [permiso]) VALUES (26, N'ecompras', NULL);
INSERT [dbo].[Permisos] ([idPermiso], [nombre], [permiso]) VALUES (27, N'almacenista', NULL);
INSERT [dbo].[Permisos] ([idPermiso], [nombre], [permiso]) VALUES (28, N'supervisor', NULL);
GO
INSERT [dbo].[PermisoPermiso] ([idPerfilPadre], [idPerfilHijo]) VALUES (N'20', N'1');
INSERT [dbo].[PermisoPermiso] ([idPerfilPadre], [idPerfilHijo]) VALUES (N'20', N'2');
INSERT [dbo].[PermisoPermiso] ([idPerfilPadre], [idPerfilHijo]) VALUES (N'20', N'3');
INSERT [dbo].[PermisoPermiso] ([idPerfilPadre], [idPerfilHijo]) VALUES (N'20', N'4');
INSERT [dbo].[PermisoPermiso] ([idPerfilPadre], [idPerfilHijo]) VALUES (N'20', N'5');
INSERT [dbo].[PermisoPermiso] ([idPerfilPadre], [idPerfilHijo]) VALUES (N'20', N'6');
INSERT [dbo].[PermisoPermiso] ([idPerfilPadre], [idPerfilHijo]) VALUES (N'20', N'7');
INSERT [dbo].[PermisoPermiso] ([idPerfilPadre], [idPerfilHijo]) VALUES (N'20', N'9');
INSERT [dbo].[PermisoPermiso] ([idPerfilPadre], [idPerfilHijo]) VALUES (N'20', N'10');
INSERT [dbo].[PermisoPermiso] ([idPerfilPadre], [idPerfilHijo]) VALUES (N'20', N'11');
INSERT [dbo].[PermisoPermiso] ([idPerfilPadre], [idPerfilHijo]) VALUES (N'20', N'12');
INSERT [dbo].[PermisoPermiso] ([idPerfilPadre], [idPerfilHijo]) VALUES (N'20', N'13');
INSERT [dbo].[PermisoPermiso] ([idPerfilPadre], [idPerfilHijo]) VALUES (N'20', N'14');
INSERT [dbo].[PermisoPermiso] ([idPerfilPadre], [idPerfilHijo]) VALUES (N'20', N'17');
INSERT [dbo].[PermisoPermiso] ([idPerfilPadre], [idPerfilHijo]) VALUES (N'20', N'18');
INSERT [dbo].[PermisoPermiso] ([idPerfilPadre], [idPerfilHijo]) VALUES (N'20', N'21');
INSERT [dbo].[PermisoPermiso] ([idPerfilPadre], [idPerfilHijo]) VALUES (N'20', N'22');
INSERT [dbo].[PermisoPermiso] ([idPerfilPadre], [idPerfilHijo]) VALUES (N'20', N'23');
INSERT [dbo].[PermisoPermiso] ([idPerfilPadre], [idPerfilHijo]) VALUES (N'19', N'11');
INSERT [dbo].[PermisoPermiso] ([idPerfilPadre], [idPerfilHijo]) VALUES (N'24', N'10');
INSERT [dbo].[PermisoPermiso] ([idPerfilPadre], [idPerfilHijo]) VALUES (N'25', N'12');
INSERT [dbo].[PermisoPermiso] ([idPerfilPadre], [idPerfilHijo]) VALUES (N'26', N'18');
INSERT [dbo].[PermisoPermiso] ([idPerfilPadre], [idPerfilHijo]) VALUES (N'26', N'21');
INSERT [dbo].[PermisoPermiso] ([idPerfilPadre], [idPerfilHijo]) VALUES (N'26', N'23');
INSERT [dbo].[PermisoPermiso] ([idPerfilPadre], [idPerfilHijo]) VALUES (N'27', N'22');
INSERT [dbo].[PermisoPermiso] ([idPerfilPadre], [idPerfilHijo]) VALUES (N'28', N'18');
INSERT [dbo].[PermisoPermiso] ([idPerfilPadre], [idPerfilHijo]) VALUES (N'28', N'21');
INSERT [dbo].[PermisoPermiso] ([idPerfilPadre], [idPerfilHijo]) VALUES (N'28', N'22');
INSERT [dbo].[PermisoPermiso] ([idPerfilPadre], [idPerfilHijo]) VALUES (N'28', N'23');

GO
EXEC sp_set_session_context @key = N'SkipCambiosUsuariosTrigger', @value = 1;
INSERT [dbo].[Usuarios] ([nomUsu], [pass], [bloqueado], [idioma], [nombre], [apellido], [email], [telefono], [dni], [dvh]) VALUES (N'admin', N'8c6976e5b5410415bde908bd4dee15dfb167a9c873fc4bb8a81f6f2ab448a918', 0, NULL, NULL, NULL, NULL, NULL, NULL, N'0458568a9dadf9e83b83f3b6c8a5d0bccd8246e64b7984d1c0cc09bb05d83e8e');
INSERT [dbo].[UsuarioPermiso] ([nomUsu], [idPermiso]) VALUES (N'admin', 20);
EXEC sp_set_session_context @key = N'SkipCambiosUsuariosTrigger', @value = 0;
GO
INSERT [dbo].[Producto] ([nombreProducto], [id], [marcaProducto], [cantidad], [precio], [usuMod], [dvh]) VALUES (N'Core i5 13600K', 1, N'Intel', 10, N'100000', N'admin', N'd6bbfe74b6780ad7a995c4c9d25cc38a7d2984614d967ddb44f2f2b0545ee301');
INSERT [dbo].[Producto] ([nombreProducto], [id], [marcaProducto], [cantidad], [precio], [usuMod], [dvh]) VALUES (N'Core i5 13600', 2, N'Intel', 10, N'90000', N'admin', N'aa5baeb57ec7a7610bc845d3f6e02d1f17621b5dd189624ce6009e547d0859b3');
INSERT [dbo].[Producto] ([nombreProducto], [id], [marcaProducto], [cantidad], [precio], [usuMod], [dvh]) VALUES (N'Core i5 13500', 3, N'Intel', 12, N'80000', N'admin', N'723a56ae4e73956bda67b35e2d6cf8dd75faf5ca51d67e88ee8e18960e6a51c1');
INSERT [dbo].[Producto] ([nombreProducto], [id], [marcaProducto], [cantidad], [precio], [usuMod], [dvh]) VALUES (N'Core i7 13700K', 4, N'Intel', 10, N'120000', N'admin', N'9bf4724e30e111c353c6195e7e063fc86cfdb0965d3b0836e9776ddfedc01820');
INSERT [dbo].[Producto] ([nombreProducto], [id], [marcaProducto], [cantidad], [precio], [usuMod], [dvh]) VALUES (N'Core i7 13700', 5, N'Intel', 10, N'110000', N'admin', N'51acc33ff7e04470e0391e408784080f7e64be91a4ceb46d9daabe7bf0916408');
INSERT [dbo].[Producto] ([nombreProducto], [id], [marcaProducto], [cantidad], [precio], [usuMod], [dvh]) VALUES (N'Ryzen 7 9800x3d', 6, N'AMD', 10, N'600000', N'admin', N'd1f279be990e7c2b76256bc94522e60127290c0a91d8867c23e9bfbcc2ac4335');
GO
INSERT [dbo].[DVV] ([nombreTabla], [DVV]) VALUES (N'Usuarios', N'aeea9f3f4bda1106b8b9bb1bf863f311ca5fdd8c78cb205eb8ca0486b569f538');
INSERT [dbo].[DVV] ([nombreTabla], [DVV]) VALUES (N'Producto', N'73ef25078b1223b0d4b223760537ac86e9f7bfd25af44b9caa9d77d9524a8178');
INSERT [dbo].[DVV] ([nombreTabla], [DVV]) VALUES (N'Cliente', N'');
INSERT [dbo].[DVV] ([nombreTabla], [DVV]) VALUES (N'Venta', N'');
INSERT [dbo].[DVV] ([nombreTabla], [DVV]) VALUES (N'Cotizacion', N'');
INSERT [dbo].[DVV] ([nombreTabla], [DVV]) VALUES (N'OrdenCompra', N'');
INSERT [dbo].[DVV] ([nombreTabla], [DVV]) VALUES (N'Proveedor', N'');
GO
