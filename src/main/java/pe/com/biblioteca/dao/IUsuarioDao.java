package pe.com.biblioteca.dao;

import java.util.List;
import pe.com.biblioteca.model.Usuario;

public interface IUsuarioDao {
    public Usuario login(String user, String pass);
    public List<Usuario> listar();
    public boolean insertar(Usuario u);
    public boolean actualizar(Usuario u);
    public boolean eliminar(int id);
    public Usuario obtenerPorId(int id);
}