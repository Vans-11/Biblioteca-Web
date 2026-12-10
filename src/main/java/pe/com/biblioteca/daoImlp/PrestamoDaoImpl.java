package pe.com.biblioteca.daoImlp;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

import org.apache.logging.log4j.LogManager;
import org.apache.logging.log4j.Logger;

import pe.com.biblioteca.conexion.Conexion;
import pe.com.biblioteca.dao.IPrestamoDao;
import pe.com.biblioteca.model.DetallePrestamo;
import pe.com.biblioteca.model.Libro;
import pe.com.biblioteca.model.Prestamo;

public class PrestamoDaoImpl implements IPrestamoDao {

    private static final Logger LOG = LogManager.getLogger(PrestamoDaoImpl.class);

@Override
    public List<Prestamo> listar() {
        List<Prestamo> lista = new ArrayList<>();
        String sql = "{call sp_ListarPrestamos}";
        try (Connection con = Conexion.getConnection();
             CallableStatement cs = con.prepareCall(sql);
             ResultSet rs = cs.executeQuery()) {

            while (rs.next()) {
                Prestamo p = new Prestamo();
                p.setIdPrestamo(rs.getInt("idPrestamo"));
                p.setIdSocio(rs.getInt("idSocio"));
                p.setNombreSocio(rs.getString("nombreSocio"));
                p.setDni(rs.getString("dni"));
                p.setIdUsuario(rs.getInt("idUsuario"));
                p.setNombreUsuario(rs.getString("nombreUsuario"));
                p.setFechaSalida(rs.getString("fechaSalida"));
                p.setFechaDevolucionEstimada(rs.getString("fechaDevolucionEstimada"));
                p.setFechaDevolucionReal(rs.getString("fechaDevolucionReal"));
                p.setEstado(rs.getString("estado"));
                p.setTotalLibros(rs.getInt("totalLibros"));
                lista.add(p);
            }
        } catch (Exception e) {
            LOG.error("Error al listar préstamos: {}", e.getMessage());
        }
        return lista;
    }

@Override
    public int insertar(Prestamo p) {
        int idPrestamo = -1;
        Connection con = null;
        try {
            con = Conexion.getConnection();
            con.setAutoCommit(false);

try (CallableStatement cs = con.prepareCall("{call sp_CrearPrestamo(?,?,?)}")) {
                cs.setInt(1, p.getIdSocio());
                cs.setInt(2, p.getIdUsuario());
                cs.setString(3, p.getFechaDevolucionEstimada());
                try (ResultSet rs = cs.executeQuery()) {
                    if (rs.next()) {
                        idPrestamo = rs.getInt("idPrestamo");
                    }
                }
            }

if (idPrestamo > 0 && p.getDetalles() != null) {
                for (DetallePrestamo d : p.getDetalles()) {
                    try (CallableStatement cs = con.prepareCall("{call sp_InsertarDetallePrestamo(?,?,?)}")) {
                        cs.setInt(1, idPrestamo);
                        cs.setInt(2, d.getIdLibro());
                        cs.setInt(3, d.getCantidad());
                        cs.executeUpdate();
                    }
                }
            }

            con.commit();
            LOG.info("Préstamo #{} registrado correctamente.", idPrestamo);

        } catch (Exception e) {
            LOG.error("Error al insertar préstamo: {}", e.getMessage());
            if (con != null) {
                try { con.rollback(); } catch (Exception ex) { LOG.error("Rollback fallido: {}", ex.getMessage()); }
            }
            idPrestamo = -1;
        } finally {
            if (con != null) {
                try { con.close(); } catch (Exception ex) { LOG.error("Error al cerrar conexión: {}", ex.getMessage()); }
            }
        }
        return idPrestamo;
    }

@Override
    public boolean registrarDevolucion(int idPrestamo) {
        String sql = "{call sp_RegistrarDevolucion(?)}";
        try (Connection con = Conexion.getConnection();
             CallableStatement cs = con.prepareCall(sql)) {
            cs.setInt(1, idPrestamo);
            cs.executeUpdate();
            LOG.info("Devolución registrada para préstamo #{}.", idPrestamo);
            return true;
        } catch (Exception e) {
            LOG.error("Error al registrar devolución: {}", e.getMessage());
            return false;
        }
    }

@Override
    public List<Libro> listarLibrosDisponibles() {
        List<Libro> lista = new ArrayList<>();
        String sql = "{call sp_ListarLibrosDisponibles}";
        try (Connection con = Conexion.getConnection();
             CallableStatement cs = con.prepareCall(sql);
             ResultSet rs = cs.executeQuery()) {

            while (rs.next()) {
                Libro l = new Libro();
                l.setIdLibro(rs.getInt("idLibro"));
                l.setTitulo(rs.getString("titulo"));
                l.setAutor(rs.getString("autor"));
                l.setStock(rs.getInt("stock"));
                lista.add(l);
            }
        } catch (Exception e) {
            LOG.error("Error al listar libros disponibles: {}", e.getMessage());
        }
        return lista;
    }

@Override
    public List<DetallePrestamo> listarDetalles(int idPrestamo) {
        List<DetallePrestamo> lista = new ArrayList<>();
        String sql = "{call sp_ObtenerDetallePrestamo(?)}";
        try (Connection con = Conexion.getConnection();
             CallableStatement cs = con.prepareCall(sql)) {
            cs.setInt(1, idPrestamo);
            try (ResultSet rs = cs.executeQuery()) {
                while (rs.next()) {
                    DetallePrestamo d = new DetallePrestamo();
                    d.setId_detalle(rs.getInt("idDetalle"));
                    d.setIdLibro(rs.getInt("idLibro"));
                    d.setTituloLibro(rs.getString("titulo"));
                    d.setAutorLibro(rs.getString("autor"));
                    d.setCantidad(rs.getInt("cantidad"));
                    lista.add(d);
                }
            }
        } catch (Exception e) {
            LOG.error("Error al listar detalles del préstamo: {}", e.getMessage());
        }
        return lista;
    }
}
