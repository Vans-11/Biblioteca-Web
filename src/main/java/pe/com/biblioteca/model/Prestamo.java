package pe.com.biblioteca.model;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class Prestamo {

    private int    idPrestamo;
    private int    idSocio;
    private int    idUsuario;

private String nombreSocio;
    private String dni;
    private String nombreUsuario;

private String fechaSalida;
    private String fechaDevolucionEstimada;
    private String fechaDevolucionReal;

    private String estado;        
    private int    totalLibros;   

private List<DetallePrestamo> detalles;
}
