class VoltageFile {
  String archivo;        // nombre del archivo
  List<int>? valores;     // datos del archivo

  VoltageFile({
    required this.archivo,
    this.valores,
  });

  /// Formatea la fecha deducida del nombre del archivo
  String fechaFormateada() {
    final partes = archivo.split('/');
    if (partes.length < 2) return archivo;
    final nombre = partes[1].replaceAll('.bin', '');
    final fechaPartes = nombre.split('_');
    if (fechaPartes.length < 3) return archivo;

    final fechaStr = fechaPartes[0]; // YYYYMMDD
    final horaStr = fechaPartes[1];  // HHMMSS

    final fecha = DateTime(
      int.parse(fechaStr.substring(0, 4)),
      int.parse(fechaStr.substring(4, 6)),
      int.parse(fechaStr.substring(6, 8)),
      int.parse(horaStr.substring(0, 2)),
      int.parse(horaStr.substring(2, 4)),
      int.parse(horaStr.substring(4, 6)),
    );

    return "${fecha.day.toString().padLeft(2, '0')}/"
           "${fecha.month.toString().padLeft(2, '0')}/"
           "${fecha.year} "
           "${fecha.hour.toString().padLeft(2, '0')}:"
           "${fecha.minute.toString().padLeft(2, '0')}:"
           "${fecha.second.toString().padLeft(2, '0')}";
  }

  /// Convierte un Map del JSON en un objeto VoltageFile
    factory VoltageFile.fromJson(Map<String, dynamic> json) {
    // Si existe la clave "valores" y no es null ni vacía
    final hasValores = json.containsKey('valores') &&
        json['valores'] != null &&
        (json['valores'] as List).isNotEmpty;

    return VoltageFile(
      archivo: json['archivo'] as String,
      valores: hasValores
          ? List<int>.from(json['valores'])
          : <int>[], // lista vacía si no tiene valores
    );
  }
}
