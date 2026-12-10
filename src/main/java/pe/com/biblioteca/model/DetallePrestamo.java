package pe.com.biblioteca.model;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class DetallePrestamo {
    private int    id_detalle;
    private int    id_prestamo;
    private int    idLibro;
    private int    cantidad;
    private String tituloLibro;
    private String autorLibro;
}