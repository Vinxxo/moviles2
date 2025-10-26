class Nota {
  int? id; // identificador único de la nota (lo genera la BD)
  String titulo; // título de la nota
  String contenido; // contenido o descripción de la nota
  String fecha; // fecha en que se creó o actualizó la nota

  // Constructor
  Nota({
    this.id,
    required this.titulo,
    required this.contenido,
    required this.fecha,
  });

  // Convierte una Nota en un mapa (para guardar en SQLite)
  Map<String, dynamic> aMapa() {
    final mapa = <String, dynamic>{
      'titulo': titulo,
      'contenido': contenido,
      'fecha': fecha,
    };
    if (id != null) {
      mapa['id'] = id;
    }
    return mapa;
  }

  // Crea una Nota a partir de un mapa (al leer desde SQLite)
  factory Nota.desdeMapa(Map<String, dynamic> mapa) {
    return Nota(
      id: mapa['id'] as int?,
      titulo: mapa['titulo'] as String,
      contenido: mapa['contenido'] as String,
      fecha: mapa['fecha'] as String,
    );
  }
}
