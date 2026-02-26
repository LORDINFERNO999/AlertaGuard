class Company {
  final String id;
  final String nombre;
  final String nit;
  final List<ShiftCode> codigosTurnos;

  Company({
    required this.id,
    required this.nombre,
    required this.nit,
    required this.codigosTurnos,
  });

  factory Company.fromJson(Map<String, dynamic> json) {
    return Company(
      id: json['id'] ?? '',
      nombre: json['nombre'] ?? '',
      nit: json['nit'] ?? '',
      codigosTurnos: (json['codigosTurnos'] as List<dynamic>?)
              ?.map((e) => ShiftCode.fromJson(e))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'nit': nit,
      'codigosTurnos': codigosTurnos.map((e) => e.toJson()).toList(),
    };
  }
}

class ShiftCode {
  final String codigo;
  final String descripcion;
  final double horas;
  final String tipo;
  final double recargo;

  ShiftCode({
    required this.codigo,
    required this.descripcion,
    required this.horas,
    required this.tipo,
    this.recargo = 0.0,
  });

  factory ShiftCode.fromJson(Map<String, dynamic> json) {
    return ShiftCode(
      codigo: json['codigo'] ?? '',
      descripcion: json['descripcion'] ?? '',
      horas: (json['horas'] ?? 0).toDouble(),
      tipo: json['tipo'] ?? 'normal',
      recargo: (json['recargo'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'codigo': codigo,
      'descripcion': descripcion,
      'horas': horas,
      'tipo': tipo,
      'recargo': recargo,
    };
  }
}