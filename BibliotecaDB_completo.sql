-- ============================================================
-- BibliotecaDB — Script completo de creación y datos de prueba
-- Versión corregida y compatible con BibliotecaWeb Java
-- ============================================================

IF DB_ID('BibliotecaDB') IS NULL
    CREATE DATABASE BibliotecaDB;
GO

USE BibliotecaDB;
GO

-- ============================================================
-- TABLA: Usuario (personal con acceso al sistema)
-- ============================================================
IF OBJECT_ID('dbo.Usuario', 'U') IS NULL
CREATE TABLE dbo.Usuario (
    idUsuario     INT           PRIMARY KEY IDENTITY(1,1),
    nombreUsuario VARCHAR(50)   NOT NULL UNIQUE,
    clave         VARCHAR(255)  NOT NULL,
    rol           VARCHAR(20)   NOT NULL,
    estado        INT           NOT NULL DEFAULT 1
);
GO

-- ============================================================
-- TABLA: CategoriaLibro
-- ============================================================
IF OBJECT_ID('dbo.CategoriaLibro', 'U') IS NULL
CREATE TABLE dbo.CategoriaLibro (
    idCategoria     INT          PRIMARY KEY IDENTITY(1,1),
    nombreCategoria VARCHAR(100) NOT NULL,
    descripcion     VARCHAR(255)
);
GO

-- ============================================================
-- TABLA: Libro
-- ============================================================
IF OBJECT_ID('dbo.Libro', 'U') IS NULL
CREATE TABLE dbo.Libro (
    idLibro         INT          PRIMARY KEY IDENTITY(1,1),
    titulo          VARCHAR(200) NOT NULL,
    autor           VARCHAR(150) NOT NULL,
    isbn            VARCHAR(20),
    anioPublicacion INT,
    stock           INT          NOT NULL DEFAULT 1,
    idCategoria     INT          NOT NULL,
    estado          BIT          NOT NULL DEFAULT 1,
    CONSTRAINT FK_Libro_Categoria FOREIGN KEY (idCategoria)
        REFERENCES dbo.CategoriaLibro(idCategoria)
);
GO

-- ============================================================
-- TABLA: Socio_Biblioteca
-- ============================================================
IF OBJECT_ID('dbo.Socio_Biblioteca', 'U') IS NULL
CREATE TABLE dbo.Socio_Biblioteca (
    id_socio_biblioteca INT          PRIMARY KEY IDENTITY(1,1),
    nombres             VARCHAR(100) NOT NULL,
    apellidos           VARCHAR(100) NOT NULL,
    dni                 CHAR(8)      NOT NULL UNIQUE,
    telefono            VARCHAR(15),
    correo              VARCHAR(100),
    direccion           VARCHAR(200),
    estado              BIT          NOT NULL DEFAULT 1
);
GO

-- ============================================================
-- TABLA: Prestamo
-- ============================================================
IF OBJECT_ID('dbo.Prestamo', 'U') IS NULL
CREATE TABLE dbo.Prestamo (
    idPrestamo                  INT          PRIMARY KEY IDENTITY(1,1),
    idSocio                     INT          NOT NULL,
    idUsuario                   INT          NOT NULL,
    fechaSalida                 DATETIME     NOT NULL DEFAULT GETDATE(),
    fechaDevolucionEstimada     DATE         NOT NULL,
    fechaDevolucionReal         DATETIME     NULL,
    estado                      VARCHAR(20)  NOT NULL DEFAULT 'ACTIVO',
    CONSTRAINT FK_Prestamo_Socio   FOREIGN KEY (idSocio)   REFERENCES dbo.Socio_Biblioteca(id_socio_biblioteca),
    CONSTRAINT FK_Prestamo_Usuario FOREIGN KEY (idUsuario) REFERENCES dbo.Usuario(idUsuario)
);
GO

-- ============================================================
-- TABLA: DetallePrestamo
-- ============================================================
IF OBJECT_ID('dbo.DetallePrestamo', 'U') IS NULL
CREATE TABLE dbo.DetallePrestamo (
    idDetalle  INT PRIMARY KEY IDENTITY(1,1),
    idPrestamo INT NOT NULL,
    idLibro    INT NOT NULL,
    cantidad   INT NOT NULL DEFAULT 1,
    CONSTRAINT FK_Detalle_Prestamo FOREIGN KEY (idPrestamo) REFERENCES dbo.Prestamo(idPrestamo),
    CONSTRAINT FK_Detalle_Libro    FOREIGN KEY (idLibro)    REFERENCES dbo.Libro(idLibro)
);
GO

-- ============================================================
-- STORED PROCEDURES — USUARIO
-- ============================================================

CREATE OR ALTER PROCEDURE sp_InsertarUsuario
    @user VARCHAR(50),
    @pass VARCHAR(255),
    @rol  VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.Usuario (nombreUsuario, clave, rol, estado)
    VALUES (@user, @pass, @rol, 1);
END;
GO

CREATE OR ALTER PROCEDURE sp_ActualizarUsuario
    @id   INT,
    @user VARCHAR(50),
    @pass VARCHAR(255),
    @rol  VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Usuario
    SET nombreUsuario = @user,
        clave         = @pass,
        rol           = @rol
    WHERE idUsuario = @id;
END;
GO

CREATE OR ALTER PROCEDURE sp_EliminarUsuario
    @id INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Usuario SET estado = 0 WHERE idUsuario = @id;
END;
GO

CREATE OR ALTER PROCEDURE sp_ListarUsuarios
AS
BEGIN
    SET NOCOUNT ON;
    SELECT idUsuario, nombreUsuario, rol, estado
    FROM dbo.Usuario
    WHERE estado = 1
    ORDER BY nombreUsuario ASC;
END;
GO

CREATE OR ALTER PROCEDURE sp_ObtenerUsuarioPorId
    @id INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT idUsuario, nombreUsuario, clave, rol, estado
    FROM dbo.Usuario
    WHERE idUsuario = @id;
END;
GO

-- ============================================================
-- STORED PROCEDURES — CATEGORÍA Y LIBRO
-- ============================================================

CREATE OR ALTER PROCEDURE sp_ListarCategorias
AS
BEGIN
    SET NOCOUNT ON;
    SELECT idCategoria, nombreCategoria FROM dbo.CategoriaLibro ORDER BY nombreCategoria ASC;
END;
GO

CREATE OR ALTER PROCEDURE sp_ListarLibros
AS
BEGIN
    SET NOCOUNT ON;
    SELECT L.idLibro, L.titulo, L.autor, L.isbn, L.anioPublicacion, L.stock,
           C.nombreCategoria, L.estado
    FROM dbo.Libro L
    INNER JOIN dbo.CategoriaLibro C ON L.idCategoria = C.idCategoria
    WHERE L.estado = 1
    ORDER BY L.idLibro ASC;
END;
GO

CREATE OR ALTER PROCEDURE sp_InsertarLibro
    @titulo VARCHAR(200),
    @autor  VARCHAR(150),
    @isbn   VARCHAR(20),
    @anio   INT,
    @stock  INT,
    @idCat  INT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.Libro (titulo, autor, isbn, anioPublicacion, stock, idCategoria, estado)
    VALUES (@titulo, @autor, @isbn, @anio, @stock, @idCat, 1);
END;
GO

CREATE OR ALTER PROCEDURE sp_ActualizarLibro
    @id     INT,
    @titulo VARCHAR(200),
    @autor  VARCHAR(150),
    @isbn   VARCHAR(20),
    @anio   INT,
    @stock  INT,
    @idCat  INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Libro
    SET titulo = @titulo, autor = @autor, isbn = @isbn,
        anioPublicacion = @anio, stock = @stock, idCategoria = @idCat
    WHERE idLibro = @id;
END;
GO

CREATE OR ALTER PROCEDURE sp_EliminarLibro
    @id INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Libro SET estado = 0 WHERE idLibro = @id;
END;
GO

-- FIX: el DAO llama sp_ObtenerLibroPorId (no sp_BuscarLibroPorId)
CREATE OR ALTER PROCEDURE sp_ObtenerLibroPorId
    @idLibro INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT L.idLibro, L.titulo, L.autor, L.isbn, L.anioPublicacion, L.stock,
           L.idCategoria, C.nombreCategoria
    FROM dbo.Libro L
    INNER JOIN dbo.CategoriaLibro C ON L.idCategoria = C.idCategoria
    WHERE L.idLibro = @idLibro;
END;
GO

CREATE OR ALTER PROCEDURE sp_BuscarLibros
    @texto VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT L.idLibro, L.titulo, L.autor, L.isbn, L.anioPublicacion, L.stock,
           L.estado, C.nombreCategoria
    FROM dbo.Libro L
    INNER JOIN dbo.CategoriaLibro C ON L.idCategoria = C.idCategoria
    WHERE (L.titulo LIKE '%' + @texto + '%' OR L.autor LIKE '%' + @texto + '%')
      AND L.estado = 1
    ORDER BY L.idLibro ASC;
END;
GO

CREATE OR ALTER PROCEDURE sp_ListarLibrosDisponibles
AS
BEGIN
    SET NOCOUNT ON;
    SELECT L.idLibro, L.titulo, L.autor, L.stock
    FROM dbo.Libro L
    WHERE L.stock > 0 AND L.estado = 1
    ORDER BY L.titulo ASC;
END;
GO

-- ============================================================
-- STORED PROCEDURES — SOCIO
-- ============================================================

CREATE OR ALTER PROCEDURE sp_InsertarSocio
    @nombres   VARCHAR(100),
    @apellidos VARCHAR(100),
    @dni       CHAR(8),
    @telefono  VARCHAR(15),
    @correo    VARCHAR(100),
    @direccion VARCHAR(200)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.Socio_Biblioteca (nombres, apellidos, dni, telefono, correo, direccion, estado)
    VALUES (@nombres, @apellidos, @dni, @telefono, @correo, @direccion, 1);
END;
GO

CREATE OR ALTER PROCEDURE sp_ActualizarSocio
    @id        INT,
    @nombres   VARCHAR(100),
    @apellidos VARCHAR(100),
    @dni       CHAR(8),
    @telefono  VARCHAR(15),
    @correo    VARCHAR(100),
    @direccion VARCHAR(200)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Socio_Biblioteca
    SET nombres = @nombres, apellidos = @apellidos, dni = @dni,
        telefono = @telefono, correo = @correo, direccion = @direccion
    WHERE id_socio_biblioteca = @id;
END;
GO

CREATE OR ALTER PROCEDURE sp_EliminarSocio
    @id INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Socio_Biblioteca SET estado = 0 WHERE id_socio_biblioteca = @id;
END;
GO

CREATE OR ALTER PROCEDURE sp_ObtenerSocioPorId
    @idSocio INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT id_socio_biblioteca, dni, nombres, apellidos, telefono, correo, direccion
    FROM dbo.Socio_Biblioteca
    WHERE id_socio_biblioteca = @idSocio;
END;
GO

-- FIX: el DAO llama sp_BuscarSocios con un parámetro @filtro
CREATE OR ALTER PROCEDURE sp_BuscarSocios
    @filtro VARCHAR(100) = ''
AS
BEGIN
    SET NOCOUNT ON;
    IF @filtro IS NULL OR @filtro = ''
    BEGIN
        SELECT id_socio_biblioteca, dni, nombres, apellidos, telefono, correo, direccion, estado
        FROM dbo.Socio_Biblioteca
        WHERE estado = 1
        ORDER BY apellidos ASC;
    END
    ELSE
    BEGIN
        SELECT id_socio_biblioteca, dni, nombres, apellidos, telefono, correo, direccion, estado
        FROM dbo.Socio_Biblioteca
        WHERE estado = 1
          AND (dni LIKE '%' + @filtro + '%'
            OR nombres LIKE '%' + @filtro + '%'
            OR apellidos LIKE '%' + @filtro + '%')
        ORDER BY apellidos ASC;
    END
END;
GO

-- ============================================================
-- STORED PROCEDURES — PRÉSTAMO
-- ============================================================

-- FIX: el DAO llama sp_CrearPrestamo y espera un ResultSet con idPrestamo
CREATE OR ALTER PROCEDURE sp_CrearPrestamo
    @idSocio                INT,
    @idUsuario              INT,
    @fechaDevolucionEstimada DATE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.Prestamo (idSocio, idUsuario, fechaSalida, fechaDevolucionEstimada, estado)
    VALUES (@idSocio, @idUsuario, GETDATE(), @fechaDevolucionEstimada, 'ACTIVO');

    -- Retorna el ID recién generado para que el DAO lo capture
    SELECT SCOPE_IDENTITY() AS idPrestamo;
END;
GO

-- FIX: el DAO llama sp_InsertarDetallePrestamo con (idPrestamo, idLibro, cantidad)
CREATE OR ALTER PROCEDURE sp_InsertarDetallePrestamo
    @idPrestamo INT,
    @idLibro    INT,
    @cantidad   INT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.DetallePrestamo (idPrestamo, idLibro, cantidad)
    VALUES (@idPrestamo, @idLibro, @cantidad);

    -- Descontar stock
    UPDATE dbo.Libro SET stock = stock - @cantidad WHERE idLibro = @idLibro;
END;
GO

-- FIX: sp_ListarPrestamos — columnas que el DAO lee
CREATE OR ALTER PROCEDURE sp_ListarPrestamos
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        P.idPrestamo,
        P.idSocio,
        S.nombres + ' ' + S.apellidos AS nombreSocio,
        S.dni,
        P.idUsuario,
        U.nombreUsuario AS nombreUsuario,
        CONVERT(VARCHAR(10), P.fechaSalida, 120)               AS fechaSalida,
        CONVERT(VARCHAR(10), P.fechaDevolucionEstimada, 120)   AS fechaDevolucionEstimada,
        CONVERT(VARCHAR(10), P.fechaDevolucionReal, 120)       AS fechaDevolucionReal,
        P.estado,
        (SELECT COUNT(*) FROM dbo.DetallePrestamo DP WHERE DP.idPrestamo = P.idPrestamo) AS totalLibros
    FROM dbo.Prestamo P
    INNER JOIN dbo.Socio_Biblioteca S ON P.idSocio   = S.id_socio_biblioteca
    INNER JOIN dbo.Usuario          U ON P.idUsuario = U.idUsuario
    ORDER BY P.idPrestamo DESC;
END;
GO

-- FIX: sp_RegistrarDevolucion — actualiza el préstamo y devuelve stock
CREATE OR ALTER PROCEDURE sp_RegistrarDevolucion
    @idPrestamo INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;
    BEGIN TRY
        -- Actualizar estado del préstamo
        UPDATE dbo.Prestamo
        SET fechaDevolucionReal = GETDATE(),
            estado              = 'DEVUELTO'
        WHERE idPrestamo = @idPrestamo;

        -- Reponer stock de cada libro del detalle
        UPDATE dbo.Libro
        SET stock = stock + D.cantidad
        FROM dbo.Libro L
        INNER JOIN dbo.DetallePrestamo D ON L.idLibro = D.idLibro
        WHERE D.idPrestamo = @idPrestamo;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- FIX: sp_ObtenerDetallePrestamo — incluye titulo y autor del libro
CREATE OR ALTER PROCEDURE sp_ObtenerDetallePrestamo
    @idPrestamo INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        D.idDetalle,
        D.idLibro,
        L.titulo,
        L.autor,
        D.cantidad
    FROM dbo.DetallePrestamo D
    INNER JOIN dbo.Libro L ON D.idLibro = L.idLibro
    WHERE D.idPrestamo = @idPrestamo;
END;
GO

-- ============================================================
-- DATOS DE PRUEBA
-- ============================================================

-- Personal (Usuarios del sistema)
IF NOT EXISTS (SELECT 1 FROM dbo.Usuario WHERE nombreUsuario = 'admin')
BEGIN
    INSERT INTO dbo.Usuario (nombreUsuario, clave, rol) VALUES
    ('admin',     '123',        'Administrador'),
    ('biblio1',   'biblio2026', 'Bibliotecario'),
    ('asistente1','asist456',   'Asistente');
END;
GO

-- Categorías de libros
IF NOT EXISTS (SELECT 1 FROM dbo.CategoriaLibro)
BEGIN
    INSERT INTO dbo.CategoriaLibro (nombreCategoria, descripcion) VALUES
    ('Novelas y Narrativa',  'Obras literarias de ficción para público general'),
    ('Ciencia y Tecnología', 'Libros sobre computación, matemáticas y ciencias naturales'),
    ('Historia y Cultura',   'Libros sobre sucesos históricos y tradiciones culturales'),
    ('Literatura Infantil',  'Libros para niños con ilustraciones y cuentos cortos'),
    ('Autoayuda y Bienestar','Material enfocado en el crecimiento personal y salud');
END;
GO

-- Libros
IF NOT EXISTS (SELECT 1 FROM dbo.Libro)
BEGIN
    INSERT INTO dbo.Libro (titulo, autor, isbn, anioPublicacion, stock, idCategoria, estado) VALUES
    ('Cien años de soledad',        'Gabriel García Márquez', '978-0307474728', 1967, 5, 1, 1),
    ('Clean Code',                  'Robert C. Martin',       '978-0132350884', 2008, 3, 2, 1),
    ('Breve historia del tiempo',   'Stephen Hawking',        '978-8466334812', 1988, 2, 2, 1),
    ('El Principito',               'Antoine de Saint-Exupéry','978-0156012195',1943,10, 3, 1),
    ('Sapiens: De animales a dioses','Yuval Noah Harari',     '978-0062316097', 2011, 4, 1, 1),
    ('Hábitos Atómicos',            'James Clear',            '978-1594634710', 2018, 0, 5, 1),
    ('Don Quijote de la Mancha',    'Miguel de Cervantes',    '978-8420412146', 1605, 2, 1, 1),
    ('Java: A Beginner Guide',      'Herbert Schildt',        '978-1260440218', 2018, 3, 2, 1),
    ('El diario de Ana Frank',      'Ana Frank',              '978-8497593069', 1947, 4, 1, 1),
    ('El Psicoanalista',            'John Katzenbach',        '978-8466610070', 2002, 6, 4, 1);
END;
GO

-- Socios (lectores)
IF NOT EXISTS (SELECT 1 FROM dbo.Socio_Biblioteca)
BEGIN
    INSERT INTO dbo.Socio_Biblioteca (dni, nombres, apellidos, telefono, correo, direccion) VALUES
    ('72145632','Carlos Andrés','Ramírez Soto',    '987654321','c.ramirez@email.com',  'Av. Larco 456, Miraflores'),
    ('45896321','Ana Lucía',    'Fernandini Paz',  '955123456','ana.paz@email.com',    'Jr. Los Olivos 122, Surco'),
    ('09653214','Jorge Luis',   'Huamán Quispe',   '944556677','j.huaman@email.com',   'Calle Las Flores 302, Lince'),
    ('10235689','María Elena',  'Vizcarra Tello',  '912345678','m.vizcarra@email.com', 'Urb. El Sol Mz B Lote 5, SMP'),
    ('44521896','Roberto',      'Gómez Barrientos','966887744','r.gomez@email.com',    'Av. Arequipa 2510, San Isidro'),
    ('70123456','Luciana',      'Peralta Díaz',    '922334455','l.peralta@email.com',  'Av. Javier Prado 1150, San Borja');
END;
GO

PRINT '=== BibliotecaDB creada y poblada correctamente ===';
GO
