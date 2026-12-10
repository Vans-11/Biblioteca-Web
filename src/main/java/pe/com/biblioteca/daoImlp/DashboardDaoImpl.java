package pe.com.biblioteca.daoImlp;

import pe.com.biblioteca.conexion.Conexion;
import pe.com.biblioteca.model.DashboardStats;
import pe.com.biblioteca.model.Libro;
import pe.com.biblioteca.model.Prestamo;
import pe.com.biblioteca.model.Socio;

import java.sql.*;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.*;

public class DashboardDaoImpl {

    public DashboardStats obtenerEstadisticas() {
        DashboardStats stats = new DashboardStats();

        List<Libro>   libros    = new LibroDaoImlp().listar();
        List<Prestamo> prestamos = new PrestamoDaoImpl().listar();
        List<Socio>   socios    = new SocioDaoImpl().listar(null);

stats.setTotalLibros(libros != null ? libros.size() : 0);
        stats.setTotalSocios(socios != null ? socios.size() : 0);
        stats.setTotalPrestamos(prestamos != null ? prestamos.size() : 0);

        int activos = 0, devueltos = 0, vencidos = 0;
        if (prestamos != null) {
            for (Prestamo p : prestamos) {
                if ("ACTIVO".equalsIgnoreCase(p.getEstado()))    activos++;
                else if ("DEVUELTO".equalsIgnoreCase(p.getEstado())) devueltos++;
                else if ("VENCIDO".equalsIgnoreCase(p.getEstado()))  vencidos++;
            }
        }
        stats.setPrestamosActivos(activos);
        stats.setPrestamosDevueltos(devueltos);
        stats.setPrestamosVencidos(vencidos);

        int agotados = 0, disponibles = 0;
        if (libros != null) {
            for (Libro l : libros) {
                if (l.getStock() <= 0) agotados++;
                else disponibles++;
            }
        }
        stats.setLibrosAgotados(agotados);
        stats.setLibrosDisponibles(disponibles);

Map<String, Integer> porCategoria = new LinkedHashMap<>();
        if (libros != null) {
            for (Libro l : libros) {
                String cat = (l.getCategoria() != null && l.getCategoria().getNombreCategoria() != null)
                    ? l.getCategoria().getNombreCategoria() : "Sin categoría";
                porCategoria.merge(cat, 1, Integer::sum);
            }
        }
        
        List<Map.Entry<String, Integer>> entries = new ArrayList<>(porCategoria.entrySet());
        entries.sort((a, b) -> b.getValue() - a.getValue());
        Map<String, Integer> catOrdenada = new LinkedHashMap<>();
        entries.forEach(e -> catOrdenada.put(e.getKey(), e.getValue()));
        stats.setLibrosPorCategoria(catOrdenada);

DateTimeFormatter fmtIn  = DateTimeFormatter.ofPattern("yyyy-MM-dd");
        DateTimeFormatter fmtOut = DateTimeFormatter.ofPattern("dd/MM");
        Map<String, Integer> ultimos7 = new LinkedHashMap<>();
        LocalDate hoy = LocalDate.now();
        for (int i = 6; i >= 0; i--) {
            ultimos7.put(hoy.minusDays(i).format(fmtOut), 0);
        }
        if (prestamos != null) {
            for (Prestamo p : prestamos) {
                if (p.getFechaSalida() == null) continue;
                try {
                    
                    String fechaStr = p.getFechaSalida().length() > 10
                        ? p.getFechaSalida().substring(0, 10) : p.getFechaSalida();
                    LocalDate fecha = LocalDate.parse(fechaStr, fmtIn);
                    String key = fecha.format(fmtOut);
                    if (ultimos7.containsKey(key)) {
                        ultimos7.merge(key, 1, Integer::sum);
                    }
                } catch (Exception ignored) {}
            }
        }
        stats.setPrestamosUltimos7Dias(ultimos7);

stats.setTopLibros(obtenerTopLibros(5));

Map<String, Integer> topSocios = new LinkedHashMap<>();
        if (prestamos != null) {
            Map<String, Integer> socioCount = new HashMap<>();
            for (Prestamo p : prestamos) {
                if (p.getNombreSocio() == null) continue;
                String nombre = p.getNombreSocio().trim();
                socioCount.merge(nombre, 1, Integer::sum);
            }
            socioCount.entrySet().stream()
                .sorted(Map.Entry.<String, Integer>comparingByValue().reversed())
                .limit(5)
                .forEach(e -> topSocios.put(e.getKey(), e.getValue()));
        }
        stats.setTopSocios(topSocios);

        return stats;
    }

private Map<String, Integer> obtenerTopLibros(int limite) {
        Map<String, Integer> top = new LinkedHashMap<>();
        String sql = "SELECT TOP (?) l.titulo, COUNT(dp.idLibro) AS veces "
                   + "FROM DetallePrestamo dp "
                   + "INNER JOIN Libro l ON l.idLibro = dp.idLibro "
                   + "GROUP BY l.titulo "
                   + "ORDER BY veces DESC";
        try (Connection con = Conexion.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, limite);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    top.put(rs.getString("titulo"), rs.getInt("veces"));
                }
            }
        } catch (Exception e) {
            
        }
        return top;
    }
}
