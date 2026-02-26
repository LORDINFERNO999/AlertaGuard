enum ShiftType {
  normal,
  nocturno,
  dominical,
  extra,
}

class Shift {
  final String id;
  final String userId;
  final DateTime fecha;
  final String codigo;
  final double horas;
  final ShiftType tipo;
  final double? tarifaPorHora;
  final bool esFestivo;
  final DateTime? horaInicio;
  final DateTime? horaFin;

  Shift({
    required this.id,
    required this.userId,
    required this.fecha,
    required this.codigo,
    required this.horas,
    required this.tipo,
    this.tarifaPorHora,
    this.esFestivo = false,
    this.horaInicio,
    this.horaFin,
  });

  factory Shift.fromJson(Map<String, dynamic> json) {
    return Shift(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      fecha: DateTime.parse(json['fecha']),
      codigo: json['codigo'] ?? '',
      horas: (json['horas'] ?? 0).toDouble(),
      tipo: ShiftType.values.firstWhere(
        (e) => e.toString() == 'ShiftType.${json['tipo']}',
        orElse: () => ShiftType.normal,
      ),
      tarifaPorHora: json['tarifaPorHora']?.toDouble(),
      esFestivo: json['esFestivo'] ?? false,
      horaInicio: json['horaInicio'] != null
          ? DateTime.parse(json['horaInicio'])
          : null,
      horaFin: json['horaFin'] != null ? DateTime.parse(json['horaFin']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'fecha': fecha.toIso8601String(),
      'codigo': codigo,
      'horas': horas,
      'tipo': tipo.toString().split('.').last,
      'tarifaPorHora': tarifaPorHora,
      'esFestivo': esFestivo,
      'horaInicio': horaInicio?.toIso8601String(),
      'horaFin': horaFin?.toIso8601String(),
    };
  }

  String get tipoLabel {
    switch (tipo) {
      case ShiftType.normal:
        return 'Normal';
      case ShiftType.nocturno:
        return 'Nocturno';
      case ShiftType.dominical:
        return 'Dominical';
      case ShiftType.extra:
        return 'Hora Extra';
    }
  }
}