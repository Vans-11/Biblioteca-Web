package pe.com.biblioteca.daoImlp;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import org.apache.logging.log4j.LogManager;
import org.apache.logging.log4j.Logger;
import pe.com.biblioteca.conexion.Conexion;
import pe.com.biblioteca.dao.IUsuarioDao;
import pe.com.biblioteca.model.Usuario;

public class UsuarioDaoImpl implements IUsuarioDao {
	private static final Logger LOG = LogManager.getLogger(UsuarioDaoImpl.class);

	@Override
	public Usuario login(String user, String pass) {
		Usuario u = null;
		String sql = "SELECT idUsuario, nombreUsuario, rol, estado FROM Usuario WHERE nombreUsuario = ? AND clave = ? AND estado = 1";
		System.out.println("[DAO LOGIN] user=" + user + " pass=" + pass);
		try (Connection con = Conexion.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
			ps.setString(1, user);
			ps.setString(2, pass);
			System.out.println("[DAO LOGIN] Ejecutando SQL: " + sql);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					u = new Usuario();
					u.setIdUsuario(rs.getInt("idUsuario"));
					u.setNombreUsuario(rs.getString("nombreUsuario"));
					u.setRol(rs.getString("rol"));
					u.setEstado(rs.getInt("estado"));
					System.out
							.println("[DAO LOGIN] Usuario encontrado: " + u.getNombreUsuario() + " rol=" + u.getRol());
				} else {
					System.out.println("[DAO LOGIN] Sin resultados - credenciales incorrectas o usuario inactivo");
				}
			}
		} catch (Exception e) {
			System.out.println("[DAO LOGIN] EXCEPCION: " + e.getMessage());
			e.printStackTrace();
		}
		return u;
	}

	@Override
	public List<Usuario> listar() {
		List<Usuario> lista = new ArrayList<>();
		String sql = "{call sp_ListarUsuarios}";
		try (Connection con = Conexion.getConnection();
				CallableStatement cs = con.prepareCall(sql);
				ResultSet rs = cs.executeQuery()) {

			while (rs.next()) {
				Usuario u = new Usuario();
				u.setIdUsuario(rs.getInt("idUsuario"));
				u.setNombreUsuario(rs.getString("nombreUsuario"));
				u.setRol(rs.getString("rol"));
				u.setEstado(rs.getInt("estado"));
				lista.add(u);
			}
		} catch (Exception e) {
			LOG.error("Error al listar usuarios: " + e.getMessage());
		}
		return lista;
	}

	@Override
	public boolean insertar(Usuario u) {
		String sql = "{call sp_InsertarUsuario(?, ?, ?)}";
		try (Connection con = Conexion.getConnection(); CallableStatement cs = con.prepareCall(sql)) {

			cs.setString(1, u.getNombreUsuario());
			cs.setString(2, u.getClave());
			cs.setString(3, u.getRol());

			return cs.executeUpdate() > 0;
		} catch (Exception e) {
			LOG.error("Error al insertar: " + e.getMessage());
			return false;
		}
	}

	@Override
	public boolean actualizar(Usuario u) {
		String sql = "{call sp_ActualizarUsuario(?, ?, ?, ?)}";
		try (Connection con = Conexion.getConnection(); CallableStatement cs = con.prepareCall(sql)) {

			cs.setInt(1, u.getIdUsuario());
			cs.setString(2, u.getNombreUsuario());
			cs.setString(3, u.getClave());
			cs.setString(4, u.getRol());

			return cs.executeUpdate() > 0;
		} catch (Exception e) {
			LOG.error("Error al actualizar: " + e.getMessage());
			return false;
		}
	}

	@Override
	public boolean eliminar(int id) {
		String sql = "{call sp_EliminarUsuario(?)}";
		try (Connection con = Conexion.getConnection(); CallableStatement cs = con.prepareCall(sql)) {

			cs.setInt(1, id);
			return cs.executeUpdate() > 0;
		} catch (Exception e) {
			LOG.error("Error al eliminar: " + e.getMessage());
			return false;
		}
	}

	@Override
	public Usuario obtenerPorId(int id) {
		Usuario u = null;
		String sql = "{call sp_ObtenerUsuarioPorId(?)}";
		try (Connection con = Conexion.getConnection(); CallableStatement cs = con.prepareCall(sql)) {

			cs.setInt(1, id);
			try (ResultSet rs = cs.executeQuery()) {
				if (rs.next()) {
					u = new Usuario();
					u.setIdUsuario(rs.getInt("idUsuario"));
					u.setNombreUsuario(rs.getString("nombreUsuario"));
					u.setClave(rs.getString("clave"));
					u.setRol(rs.getString("rol"));
					u.setEstado(rs.getInt("estado"));
				}
			}
		} catch (Exception e) {
			LOG.error("Error al obtener por ID: " + e.getMessage());
		}
		return u;
	}
}