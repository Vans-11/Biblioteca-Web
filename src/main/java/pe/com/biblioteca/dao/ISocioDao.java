package pe.com.biblioteca.dao;

import java.util.List;
import pe.com.biblioteca.model.Socio;

public interface ISocioDao {
    List<Socio> listar(String filtro); 
    boolean insertar(Socio s);
    boolean actualizar(Socio s);
    boolean eliminar(int id);
    Socio obtenerPorId(int id);
}