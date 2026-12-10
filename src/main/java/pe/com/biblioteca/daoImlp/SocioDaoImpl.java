package pe.com.biblioteca.daoImlp;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Logger; 
import java.util.logging.Level;

import pe.com.biblioteca.conexion.Conexion;
import pe.com.biblioteca.dao.ISocioDao;
import pe.com.biblioteca.model.Socio;

public class SocioDaoImpl implements ISocioDao {

private static final Logger LOG = Logger.getLogger(SocioDaoImpl.class.getName());

    @Override
    public List<Socio> listar(String filtro) {
        List<Socio> lista = new ArrayList<>();
        String sql = "{call sp_BuscarSocios(?)}";
        
        LOG.log(Level.INFO, "Iniciando listar socios con filtro: [{0}]", filtro);

        try (Connection cn = Conexion.getConnection();
             CallableStatement cs = cn.prepareCall(sql)) {
            
            cs.setString(1, filtro);
            LOG.info("Ejecutando procedimiento: sp_BuscarSocios");

            try (ResultSet rs = cs.executeQuery()) {
                while (rs.next()) {
                    Socio s = new Socio();
                    s.setIdSocio(rs.getInt("id_socio_biblioteca"));
                    s.setDni(rs.getString("dni"));
                    s.setNombres(rs.getString("nombres"));
                    s.setApellidos(rs.getString("apellidos"));
                    s.setTelefono(rs.getString("telefono"));
                    s.setCorreo(rs.getString("correo"));
                    s.setDireccion(rs.getString("direccion"));
                    lista.add(s);
                }
            }
            
            LOG.log(Level.INFO, "Listado completado. Se encontraron {0} socios.", lista.size());

        } catch (SQLException e) {
            LOG.log(Level.SEVERE, "Error SQL al listar socios: " + e.getMessage(), e);
        } catch (Exception e) {
            LOG.log(Level.SEVERE, "Error inesperado: " + e.getMessage(), e);
        }
        return lista;
    }

    @Override
    public boolean insertar(Socio s) {
        String sql = "{call sp_InsertarSocio(?,?,?,?,?,?)}";
        try (Connection con = Conexion.getConnection();
             CallableStatement cs = con.prepareCall(sql)) {
            
            cs.setString(1, s.getNombres());
            cs.setString(2, s.getApellidos());
            cs.setString(3, s.getDni());
            cs.setString(4, s.getTelefono());
            cs.setString(5, s.getCorreo());
            cs.setString(6, s.getDireccion());
            
            return cs.executeUpdate() > 0; 
        } catch (Exception e) {
            System.err.println("Error al insertar socio: " + e.getMessage());
            return false;
        }
    }

    @Override
    public boolean actualizar(Socio s) {
        String sql = "{call sp_ActualizarSocio(?,?,?,?,?,?,?)}";
        try (Connection con = Conexion.getConnection();
             CallableStatement cs = con.prepareCall(sql)) {
            
            cs.setInt(1, s.getIdSocio());
            cs.setString(2, s.getNombres());
            cs.setString(3, s.getApellidos());
            cs.setString(4, s.getDni());
            cs.setString(5, s.getTelefono());
            cs.setString(6, s.getCorreo());
            cs.setString(7, s.getDireccion());
            
            return cs.executeUpdate() > 0;
        } catch (Exception e) {
            System.err.println("Error al actualizar socio: " + e.getMessage());
            return false;
        }
    }

    @Override
    public boolean eliminar(int id) {
        String sql = "{call sp_EliminarSocio(?)}";
        try (Connection con = Conexion.getConnection();
             CallableStatement cs = con.prepareCall(sql)) {
            cs.setInt(1, id);
            return cs.executeUpdate() > 0;
        } catch (Exception e) {
            System.err.println("Error al eliminar socio: " + e.getMessage());
            return false;
        }
    }
    @Override
    public Socio obtenerPorId(int id) {
        Socio s = null;
        String sql = "{call sp_ObtenerSocioPorId(?)}";
        
        try (Connection cn = Conexion.getConnection();
             CallableStatement cs = cn.prepareCall(sql)) {
            
            cs.setInt(1, id);
            
            try (ResultSet rs = cs.executeQuery()) {
                if (rs.next()) {
                    s = new Socio();
                    s.setIdSocio(rs.getInt("id_socio_biblioteca"));
                    s.setDni(rs.getString("dni"));
                    s.setNombres(rs.getString("nombres"));
                    s.setApellidos(rs.getString("apellidos"));
                    s.setTelefono(rs.getString("telefono"));
                    s.setCorreo(rs.getString("correo"));
                    s.setDireccion(rs.getString("direccion"));
                }
            }
        } catch (Exception e) {
            System.err.println("Error al ejecutar sp_ObtenerSocioPorId: " + e.getMessage());
            e.printStackTrace();
        }
        return s;
    }
}