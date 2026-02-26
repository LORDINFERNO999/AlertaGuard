enum RiskLevel {
  bajo,
  moderado,
  alto,
  critico,
}

class HealthRisk {
  final String id;
  final String userId;
  final DateTime fecha;
  final RiskLevel nivelRiesgo;
  final double horasSemanales;
  final int turnosNocturnos;
  final int domingosTrabajados;
  final double descansoPromedio;
  final List<String> alertas;
  final List<String> recomendaciones;

  HealthRisk({
    required this.id,
    required this.userId,
    required this.fecha,
    required this.nivelRiesgo,
    required this.horasSemanales,
    required this.turnosNocturnos,
    required this.domingosTrabajados,
    required this.descansoPromedio,
    required this.alertas,
    required this.recomendaciones,
  });

  factory HealthRisk.fromJson(Map<String, dynamic> json) {
    return HealthRisk(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      fecha: DateTime.parse(json['fecha']),
      nivelRiesgo: RiskLevel.values.firstWhere(
        (e) => e.toString() == 'RiskLevel.${json['nivelRiesgo']}',
        orElse: () => RiskLevel.bajo,
      ),
      horasSemanales: (json['horasSemanales'] ?? 0).toDouble(),
      turnosNocturnos: json['turnosNocturnos'] ?? 0,
      domingosTrabajados: json['domingosTrabajados'] ?? 0,
      descansoPromedio: (json['descansoPromedio'] ?? 0).toDouble(),
      alertas: List<String>.from(json['alertas'] ?? []),
      recomendaciones: List<String>.from(json['recomendaciones'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'fecha': fecha.toIso8601String(),
      'nivelRiesgo': nivelRiesgo.toString().split('.').last,
      'horasSemanales': horasSemanales,
      'turnosNocturnos': turnosNocturnos,
      'domingosTrabajados': domingosTrabajados,
      'descansoPromedio': descansoPromedio,
      'alertas': alertas,
      'recomendaciones': recomendaciones,
    };
  }

  String get emoji {
    switch (nivelRiesgo) {
      case RiskLevel.bajo:
        return '🟢';
      case RiskLevel.moderado:
        return '🟡';
      case RiskLevel.alto:
        return '🟠';
      case RiskLevel.critico:
        return '🔴';
    }
  }

  String get label {
    switch (nivelRiesgo) {
      case RiskLevel.bajo:
        return 'Bajo riesgo';
      case RiskLevel.moderado:
        return 'Riesgo moderado';
      case RiskLevel.alto:
        return 'Riesgo alto';
      case RiskLevel.critico:
        return 'Riesgo crítico';
    }
  }
}