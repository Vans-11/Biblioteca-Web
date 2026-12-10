package pe.com.biblioteca.utils;

public class ConstantesProc {

public static final String SP_LIBRO_INSERTAR    = "{call sp_InsertarLibro(?,?,?,?,?,?)}";
    public static final String SP_LIBRO_ACTUALIZAR  = "{call sp_ActualizarLibro(?,?,?,?,?,?,?)}";
    public static final String SP_LIBRO_ELIMINAR    = "{call sp_EliminarLibro(?)}";
    public static final String SP_LIBRO_LISTAR      = "{call sp_ListarLibros}";
    public static final String SP_LIBRO_BUSCAR      = "{call sp_BuscarLibros(?)}";
    public static final String SP_LIBRO_POR_ID      = "{call sp_ObtenerLibroPorId(?)}";
    public static final String SP_LIBRO_DISPONIBLES = "{call sp_ListarLibrosDisponibles}";

public static final String SP_PRESTAMO_CREAR    = "{call sp_CrearPrestamo(?,?,?)}";
    public static final String SP_PRESTAMO_LISTAR   = "{call sp_ListarPrestamos}";
    public static final String SP_PRESTAMO_DEVOLVER = "{call sp_RegistrarDevolucion(?)}";
    public static final String SP_DETALLE_INSERTAR  = "{call sp_InsertarDetallePrestamo(?,?,?)}";
    public static final String SP_DETALLE_LISTAR    = "{call sp_ObtenerDetallePrestamo(?)}";
}

