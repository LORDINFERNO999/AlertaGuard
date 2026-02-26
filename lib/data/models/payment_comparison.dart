class PaymentComparison {
  final String id;
  final String userId;
  final DateTime fecha;
  final double estimado;
  final double real;
  final double diferencia;
  final String periodo; // "Quincenal" o "Mensual"
  final List<String> detalles;

  PaymentComparison({
    required this.id,
    required this.userId,
    required this.fecha,
    required this.estimado,
    required this.real,
    required this.diferencia,
    required this.periodo,
    required this.detalles,
  });

  factory PaymentComparison.fromJson(Map<String, dynamic> json) {
    return PaymentComparison(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      fecha: DateTime.parse(json['fecha']),
      estimado: (json['estimado'] ?? 0).toDouble(),
      real: (json['real'] ?? 0).toDouble(),
      diferencia: (json['diferencia'] ?? 0).toDouble(),
      periodo: json['periodo'] ?? 'Quincenal',
      detalles: List<String>.from(json['detalles'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'fecha': fecha.toIso8601String(),
      'estimado': estimado,
      'real': real,
      'diferencia': diferencia,
      'periodo': periodo,
      'detalles': detalles,
    };
  }

  bool get tieneDiferencia => diferencia.abs() > 0;
  bool get faltaPago => diferencia > 0;
  bool get sobrePago => diferencia < 0;
}