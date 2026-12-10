package pe.com.biblioteca.dao;

import java.util.List;
import pe.com.biblioteca.model.Libro;
import pe.com.biblioteca.model.Categoria;

public interface ILibroDao {
    public List<Libro> listar();
    public List<Categoria> listarCategorias();
    public boolean insertar(Libro l);
    public boolean actualizar(Libro l);
    public boolean eliminar(int id);
    public Libro obtenerPorId(int id);
    public List<Libro> buscarLibro(String texto);
}