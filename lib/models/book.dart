class Book {
  final String? id;
  final String titulo;
  final String autor;
  final int ano;
  final String genero;
  final int paginas;

  Book({
    this.id,
    required this.titulo,
    required this.autor,
    required this.ano,
    required this.genero,
    required this.paginas,
  });

  Map<String, dynamic> toMap() => {
        'titulo': titulo,
        'autor': autor,
        'ano': ano,
        'genero': genero,
        'paginas': paginas,
      };

  factory Book.fromDoc(Map<String, dynamic> data, String id) => Book(
        id: id,
        titulo: data['titulo'] as String,
        autor: data['autor'] as String,
        ano: (data['ano'] as num).toInt(),
        genero: data['genero'] as String,
        paginas: (data['paginas'] as num).toInt(),
      );
}
