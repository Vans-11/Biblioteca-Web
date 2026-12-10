package pe.com.biblioteca.daoImlp;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import org.apache.logging.log4j.LogManager;
import org.apache.logging.log4j.Logger;
import pe.com.biblioteca.conexion.Conexion;
import pe.com.biblioteca.dao.ILibroDao;
import pe.com.biblioteca.model.Libro;
import pe.com.biblioteca.model.Categoria;

public class LibroDaoImlp implements ILibroDao {
    private static final Logger LOG = LogManager.getLogger(LibroDaoImlp.class);

    @Override
    public List<Libro> listar() {
        List<Libro> lista = new ArrayList<>();
        String sql = "{call sp_ListarLibros}";
        try (Connection con = Conexion.getConnection();
             CallableStatement cs = con.prepareCall(sql);
             ResultSet rs = cs.executeQuery()) {
            
            while (rs.next()) {
                Libro l = new Libro();
                l.setIdLibro(rs.getInt("idLibro"));
                l.setTitulo(rs.getString("titulo"));
                l.setAutor(rs.getString("autor"));
                l.setIsbn(rs.getString("isbn"));
                l.setAnioPublicacion(rs.getInt("anioPublicacion"));
                l.setStock(rs.getInt("stock"));
                l.setEstado(rs.getInt("estado"));
                
                Categoria cat = new Categoria();
                cat.setNombreCategoria(rs.getString("nombreCategoria"));
                l.setCategoria(cat);
                
                lista.add(l);
            }
        } catch (Exception e) {
            LOG.error("Error al listar libros: " + e.getMessage());
        }
        return lista;
    }

    @Override
    public List<Categoria> listarCategorias() {
        List<Categoria> lista = new ArrayList<>();
        String sql = "{call sp_ListarCategorias}";
        try (Connection con = Conexion.getConnection();
             CallableStatement cs = con.prepareCall(sql);
             ResultSet rs = cs.executeQuery()) {
            while (rs.next()) {
                Categoria c = new Categoria();
                c.setIdCategoria(rs.getInt("idCategoria"));
                c.setNombreCategoria(rs.getString("nombreCategoria"));
                lista.add(c);
            }
        } catch (Exception e) {
            LOG.error("Error al listar categorías: " + e.getMessage());
        }
        return lista;
    }

    @Override
    public boolean insertar(Libro l) {
        String sql = "{call sp_InsertarLibro(?,?,?,?,?,?)}";
        try (Connection con = Conexion.getConnection();
             CallableStatement cs = con.prepareCall(sql)) {
            cs.setString(1, l.getTitulo());
            cs.setString(2, l.getAutor());
            cs.setString(3, l.getIsbn());
            cs.setInt(4, l.getAnioPublicacion());
            cs.setInt(5, l.getStock());
            cs.setInt(6, l.getCategoria().getIdCategoria());
            return cs.executeUpdate() > 0;
        } catch (Exception e) {
            LOG.error("Error al insertar libro: " + e.getMessage());
            return false;
        }
    }

    @Override
    public Libro obtenerPorId(int id) {
        Libro l = null;
        String sql = "{call sp_ObtenerLibroPorId(?)}";
        try (Connection con = Conexion.getConnection();
             CallableStatement cs = con.prepareCall(sql)) {
            cs.setInt(1, id);
            try (ResultSet rs = cs.executeQuery()) {
                if (rs.next()) {
                    l = new Libro();
                    l.setIdLibro(rs.getInt("idLibro"));
                    l.setTitulo(rs.getString("titulo"));
                    l.setAutor(rs.getString("autor"));
                    l.setIsbn(rs.getString("isbn"));
                    l.setAnioPublicacion(rs.getInt("anioPublicacion"));
                    l.setStock(rs.getInt("stock"));
                    
                    Categoria c = new Categoria();
                    c.setIdCategoria(rs.getInt("idCategoria"));
                    l.setCategoria(c);
                }
            }
        } catch (Exception e) {
            LOG.error("Error al obtener libro: " + e.getMessage());
        }
        return l;
    }

    @Override
    public boolean actualizar(Libro l) {
        String sql = "{call sp_ActualizarLibro(?,?,?,?,?,?,?)}";
        try (Connection con = Conexion.getConnection();
             CallableStatement cs = con.prepareCall(sql)) {
            cs.setInt(1, l.getIdLibro());
            cs.setString(2, l.getTitulo());
            cs.setString(3, l.getAutor());
            cs.setString(4, l.getIsbn());
            cs.setInt(5, l.getAnioPublicacion());
            cs.setInt(6, l.getStock());
            cs.setInt(7, l.getCategoria().getIdCategoria());
            return cs.executeUpdate() > 0;
        } catch (Exception e) {
            LOG.error("Error al actualizar libro: " + e.getMessage());
            return false;
        }
    }

    @Override
    public boolean eliminar(int id) {
        String sql = "{call sp_EliminarLibro(?)}";
        try (Connection con = Conexion.getConnection();
             CallableStatement cs = con.prepareCall(sql)) {
            cs.setInt(1, id);
            return cs.executeUpdate() > 0;
        } catch (Exception e) {
            LOG.error("Error al eliminar libro: " + e.getMessage());
            return false;
        }
    }
    
    @Override
    public List<Libro> buscarLibro(String texto) {
        List<Libro> lista = new ArrayList<>();
        
        String sql = "{call sp_BuscarLibros(?)}";
        
        try (Connection con = Conexion.getConnection();
             CallableStatement cs = con.prepareCall(sql)) {
            
            cs.setString(1, texto);
            
            try (ResultSet rs = cs.executeQuery()) {
                while (rs.next()) {
                    Libro l = new Libro();
                    l.setIdLibro(rs.getInt("idLibro"));
                    l.setTitulo(rs.getString("titulo"));
                    l.setAutor(rs.getString("autor"));
                    l.setIsbn(rs.getString("isbn"));
                    l.setAnioPublicacion(rs.getInt("anioPublicacion"));
                    l.setStock(rs.getInt("stock"));

Categoria cat = new Categoria();
                    cat.setNombreCategoria(rs.getString("nombreCategoria"));
                    l.setCategoria(cat);
                    
                    lista.add(l);
                }
            }
        } catch (Exception e) {
            
            System.err.println("Error en buscarLibro: " + e.getMessage());
        }
        return lista;
    }
}