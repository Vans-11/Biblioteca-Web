package pe.com.biblioteca.model;

import java.util.LinkedHashMap;
import java.util.Map;

public class DashboardStats {

private int totalLibros;
    private int totalSocios;
    private int totalPrestamos;
    private int prestamosActivos;
    private int prestamosDevueltos;
    private int prestamosVencidos;
    private int librosAgotados;
    private int librosDisponibles;

private Map<String, Integer> librosPorCategoria = new LinkedHashMap<>();

private Map<String, Integer> prestamosUltimos7Dias = new LinkedHashMap<>();

private Map<String, Integer> topLibros = new LinkedHashMap<>();

private Map<String, Integer> topSocios = new LinkedHashMap<>();

public int getTotalLibros()            { return totalLibros; }
    public void setTotalLibros(int v)      { totalLibros = v; }

    public int getTotalSocios()            { return totalSocios; }
    public void setTotalSocios(int v)      { totalSocios = v; }

    public int getTotalPrestamos()         { return totalPrestamos; }
    public void setTotalPrestamos(int v)   { totalPrestamos = v; }

    public int getPrestamosActivos()       { return prestamosActivos; }
    public void setPrestamosActivos(int v) { prestamosActivos = v; }

    public int getPrestamosDevueltos()       { return prestamosDevueltos; }
    public void setPrestamosDevueltos(int v) { prestamosDevueltos = v; }

    public int getPrestamosVencidos()       { return prestamosVencidos; }
    public void setPrestamosVencidos(int v) { prestamosVencidos = v; }

    public int getLibrosAgotados()         { return librosAgotados; }
    public void setLibrosAgotados(int v)   { librosAgotados = v; }

    public int getLibrosDisponibles()         { return librosDisponibles; }
    public void setLibrosDisponibles(int v)   { librosDisponibles = v; }

    public Map<String, Integer> getLibrosPorCategoria()              { return librosPorCategoria; }
    public void setLibrosPorCategoria(Map<String, Integer> m)        { librosPorCategoria = m; }

    public Map<String, Integer> getPrestamosUltimos7Dias()           { return prestamosUltimos7Dias; }
    public void setPrestamosUltimos7Dias(Map<String, Integer> m)     { prestamosUltimos7Dias = m; }

    public Map<String, Integer> getTopLibros()                       { return topLibros; }
    public void setTopLibros(Map<String, Integer> m)                 { topLibros = m; }

    public Map<String, Integer> getTopSocios()                       { return topSocios; }
    public void setTopSocios(Map<String, Integer> m)                 { topSocios = m; }
}
