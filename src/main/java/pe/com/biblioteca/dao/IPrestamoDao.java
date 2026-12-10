package pe.com.biblioteca.dao;

import java.util.List;
import pe.com.biblioteca.model.DetallePrestamo;
import pe.com.biblioteca.model.Libro;
import pe.com.biblioteca.model.Prestamo;

public interface IPrestamoDao {
    List<Prestamo>       listar();
    int                  insertar(Prestamo p);
    boolean              registrarDevolucion(int idPrestamo);
    List<Libro>          listarLibrosDisponibles();
    List<DetallePrestamo> listarDetalles(int idPrestamo);
}
