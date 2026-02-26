import '../data/models/shift.dart';
import '../data/models/health_risk.dart';

class HealthRiskService {
  /// Analiza el riesgo de salud laboral basado en los turnos
  static HealthRisk analyzeRisk({
    required List<Shift> shifts,
    required String userId,
    required DateTime fecha,
  }) {
    // Calcular métricas
    final horasSemanales = _calculateWeeklyHours(shifts);
    final turnosNocturnos = _countNightShifts(shifts);
    final domingosTrabajados = _countSundaysWorked(shifts);
    final descansoPromedio = _calculateAverageRest(shifts);

    // Determinar nivel de riesgo
    final nivelRiesgo = _determineRiskLevel(
      horasSemanales: horasSemanales,
      turnosNocturnos: turnosNocturnos,
      domingosTrabajados: domingosTrabajados,
      descansoPromedio: descansoPromedio,
    );

    // Generar alertas
    final alertas = _generateAlerts(
      horasSemanales: horasSemanales,
      turnosNocturnos: turnosNocturnos,
      domingosTrabajados: domingosTrabajados,
      descansoPromedio: descansoPromedio,
    );

    // Generar recomendaciones
    final recomendaciones = _generateRecommendations(nivelRiesgo);

    return HealthRisk(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
      fecha: fecha,
      nivelRiesgo: nivelRiesgo,
      horasSemanales: horasSemanales,
      turnosNocturnos: turnosNocturnos,
      domingosTrabajados: domingosTrabajados,
      descansoPromedio: descansoPromedio,
      alertas: alertas,
      recomendaciones: recomendaciones,
    );
  }

  static double _calculateWeeklyHours(List<Shift> shifts) {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final weekEnd = weekStart.add(const Duration(days: 7));

    double totalHours = 0;
    for (final shift in shifts) {
      if (shift.fecha.isAfter(weekStart) && shift.fecha.isBefore(weekEnd)) {
        totalHours += shift.horas;
      }
    }
    return totalHours;
  }

  static int _countNightShifts(List<Shift> shifts) {
    return shifts
        .where((shift) => shift.tipo == ShiftType.nocturno)
        .length;
  }

  static int _countSundaysWorked(List<Shift> shifts) {
    return shifts
        .where((shift) =>
            shift.fecha.weekday == DateTime.sunday ||
            shift.tipo == ShiftType.dominical)
        .length;
  }

  static double _calculateAverageRest(List<Shift> shifts) {
    if (shifts.length < 2) return 12.0;

    final sortedShifts = List<Shift>.from(shifts)
      ..sort((a, b) => a.fecha.compareTo(b.fecha));

    double totalRest = 0;
    int restPeriods = 0;

    for (int i = 0; i < sortedShifts.length - 1; i++) {
      final current = sortedShifts[i];
      final next = sortedShifts[i + 1];

      final rest = next.fecha.difference(current.fecha).inHours - current.horas;
      if (rest > 0) {
        totalRest += rest;
        restPeriods++;
      }
    }

    return restPeriods > 0 ? totalRest / restPeriods : 12.0;
  }

  static RiskLevel _determineRiskLevel({
    required double horasSemanales,
    required int turnosNocturnos,
    required int domingosTrabajados,
    required double descansoPromedio,
  }) {
    int riskScore = 0;

    // Evaluar horas semanales
    if (horasSemanales > 60) {
      riskScore += 3;
    } else if (horasSemanales > 50) {
      riskScore += 2;
    } else if (horasSemanales > 45) {
      riskScore += 1;
    }

    // Evaluar turnos nocturnos
    if (turnosNocturnos > 4) {
      riskScore += 2;
    } else if (turnosNocturnos > 2) {
      riskScore += 1;
    }

    // Evaluar descanso
    if (descansoPromedio < 8) {
      riskScore += 2;
    } else if (descansoPromedio < 10) {
      riskScore += 1;
    }

    // Evaluar domingos trabajados
    if (domingosTrabajados > 3) {
      riskScore += 1;
    }

    // Determinar nivel de riesgo
    if (riskScore >= 5) {
      return RiskLevel.critico;
    } else if (riskScore >= 3) {
      return RiskLevel.alto;
    } else if (riskScore >= 1) {
      return RiskLevel.moderado;
    } else {
      return RiskLevel.bajo;
    }
  }

  static List<String> _generateAlerts({
    required double horasSemanales,
    required int turnosNocturnos,
    required int domingosTrabajados,
    required double descansoPromedio,
  }) {
    final alertas = <String>[];

    if (horasSemanales > 60) {
      alertas.add(
          'Has trabajado más de 60 horas esta semana: riesgo de agotamiento.');
    } else if (horasSemanales > 50) {
      alertas.add('Carga de trabajo elevada: ${horasSemanales.toStringAsFixed(0)} horas semanales.');
    }

    if (turnosNocturnos > 3) {
      alertas.add(
          'Tienes $turnosNocturnos turnos nocturnos seguidos, se recomienda descansar.');
    }

    if (descansoPromedio < 8) {
      alertas.add('Descanso insuficiente entre turnos.');
    }

    if (domingosTrabajados > 2) {
      alertas.add('Has trabajado $domingosTrabajados domingos este mes.');
    }

    return alertas;
  }

  static List<String> _generateRecommendations(RiskLevel nivel) {
    switch (nivel) {
      case RiskLevel.critico:
        return [
          'Consulta con tu supervisor sobre tu carga de trabajo',
          'Toma descanso obligatorio',
          'Considera asistencia médica si sientes fatiga extrema',
        ];
      case RiskLevel.alto:
        return [
          'Reduce tus horas de trabajo si es posible',
          'Asegura 8 horas de sueño diarias',
          'Programa días de descanso',
        ];
      case RiskLevel.moderado:
        return [
          'Monitorea tu carga de trabajo',
          'Mantén una buena rutina de sueño',
          'Realiza pausas activas durante turnos largos',
        ];
      case RiskLevel.bajo:
        return [
          'Continúa manteniendo buenos hábitos',
          'Hidrátate adecuadamente',
          'Mantén pausas regulares',
        ];
    }
  }
}