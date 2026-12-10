package pe.com.biblioteca.model;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@AllArgsConstructor
@NoArgsConstructor

public class Libro {
    private int idLibro;
    private String titulo;
    private String autor;
    private String isbn;
    private int anioPublicacion;
    private int stock;
    private int estado;
    private Categoria categoria;
}
