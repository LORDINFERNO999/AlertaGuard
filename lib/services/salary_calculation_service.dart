import '../data/models/shift.dart';
import '../data/models/pay_result.dart';

class SalaryCalculationService {
  // ==================== CONSTANTES 2025 ====================
  static const double salarioMinimo2025 = 1423500;
  static const double auxilioTransporte2025 = 200000;
  static const double porcentajeSalud = 0.04; // 4%
  static const double porcentajePension = 0.04; // 4%
  
  // ==================== RECARGOS LEGALES COLOMBIA ====================
  // Horario nocturno: 9:00 PM - 6:00 AM
  static const double recargoNocturno = 1.35; // +35%
  
  // Horas extras
  static const double recargoExtraDiurna = 1.25; // +25%
  static const double recargoExtraNocturna = 1.75; // +75%
  
  // Dominicales y festivos
  static const double recargoDominical = 1.75; // +75%
  static const double recargoExtraDominical = 2.0; // +100%
  static const double recargoExtraNocturnaDominical = 2.5; // +150%

  /// Calcula el valor de una hora base
  static double calcularValorHoraBase(double salarioBase) {
    return salarioBase / 240; // 240 horas mensuales
  }

  /// Determina si el trabajador recibe auxilio de transporte
  static bool recibeAuxilioTransporte(double salarioBase) {
    return salarioBase <= (salarioMinimo2025 * 2);
  }

  /// Calcula el pago total basado en los turnos
  static PayResult calculatePay({
    required List<Shift> shifts,
    required double salarioBase,
    required DateTime periodo,
    required String userId,
  }) {
    double horasNormales = 0;
    double horasExtraDiurnas = 0;
    double horasExtraNocturnas = 0;
    double horasNocturnas = 0;
    double horasDominicales = 0;
    double horasExtraDominicales = 0;
    double horasExtraNocturnasDominicales = 0;

    final valorHoraBase = calcularValorHoraBase(salarioBase);
    final detalles = <PayDetail>[];

    // ==================== CLASIFICAR HORAS ====================
    for (final shift in shifts) {
      if (shift.esFestivo || shift.tipo == ShiftType.dominical) {
        // Es dominical o festivo
        if (shift.tipo == ShiftType.extra) {
          // Extra dominical - verificar si es nocturna
          horasExtraNocturnasDominicales += shift.horas;
        } else {
          horasDominicales += shift.horas;
        }
      } else {
        // Días normales
        switch (shift.tipo) {
          case ShiftType.normal:
            horasNormales += shift.horas;
            break;
          case ShiftType.extra:
            horasExtraDiurnas += shift.horas;
            break;
          case ShiftType.nocturno:
            horasNocturnas += shift.horas;
            break;
          case ShiftType.dominical:
            horasDominicales += shift.horas;
            break;
        }
      }
    }

    // ==================== CALCULAR TOTALES ====================
    
    // 1. Horas Normales Diurnas
    final totalNormales = horasNormales * valorHoraBase;
    if (horasNormales > 0) {
      detalles.add(PayDetail(
        concepto: 'Horas Normales Diurnas',
        horas: horasNormales,
        tarifa: valorHoraBase,
        total: totalNormales,
      ));
    }

    // 2. Horas Nocturnas (21:00 - 06:00)
    final totalNocturnas = horasNocturnas * valorHoraBase * recargoNocturno;
    if (horasNocturnas > 0) {
      detalles.add(PayDetail(
        concepto: 'Horas Nocturnas (+35%)',
        horas: horasNocturnas,
        tarifa: valorHoraBase * recargoNocturno,
        total: totalNocturnas,
      ));
    }

    // 3. Horas Extra Diurnas
    final totalExtraDiurnas = horasExtraDiurnas * valorHoraBase * recargoExtraDiurna;
    if (horasExtraDiurnas > 0) {
      detalles.add(PayDetail(
        concepto: 'Horas Extra Diurnas (+25%)',
        horas: horasExtraDiurnas,
        tarifa: valorHoraBase * recargoExtraDiurna,
        total: totalExtraDiurnas,
      ));
    }

    // 4. Horas Extra Nocturnas
    final totalExtraNocturnas = horasExtraNocturnas * valorHoraBase * recargoExtraNocturna;
    if (horasExtraNocturnas > 0) {
      detalles.add(PayDetail(
        concepto: 'Horas Extra Nocturnas (+75%)',
        horas: horasExtraNocturnas,
        tarifa: valorHoraBase * recargoExtraNocturna,
        total: totalExtraNocturnas,
      ));
    }

    // 5. Dominicales/Festivos Ordinarios
    final totalDominicales = horasDominicales * valorHoraBase * recargoDominical;
    if (horasDominicales > 0) {
      detalles.add(PayDetail(
        concepto: 'Dominicales/Festivos (+75%)',
        horas: horasDominicales,
        tarifa: valorHoraBase * recargoDominical,
        total: totalDominicales,
      ));
    }

    // 6. Horas Extra Dominicales
    final totalExtraDominicales = horasExtraDominicales * valorHoraBase * recargoExtraDominical;
    if (horasExtraDominicales > 0) {
      detalles.add(PayDetail(
        concepto: 'Horas Extra Dominicales (+100%)',
        horas: horasExtraDominicales,
        tarifa: valorHoraBase * recargoExtraDominical,
        total: totalExtraDominicales,
      ));
    }

    // 7. Horas Extra Nocturnas Dominicales
    final totalExtraNocturnasDominicales = 
        horasExtraNocturnasDominicales * valorHoraBase * recargoExtraNocturnaDominical;
    if (horasExtraNocturnasDominicales > 0) {
      detalles.add(PayDetail(
        concepto: 'Horas Extra Nocturnas Dominicales (+150%)',
        horas: horasExtraNocturnasDominicales,
        tarifa: valorHoraBase * recargoExtraNocturnaDominical,
        total: totalExtraNocturnasDominicales,
      ));
    }

    // ==================== TOTAL DEVENGADO ====================
    final totalDevengado = totalNormales + 
                          totalNocturnas + 
                          totalExtraDiurnas + 
                          totalExtraNocturnas + 
                          totalDominicales + 
                          totalExtraDominicales + 
                          totalExtraNocturnasDominicales;

    // ==================== AUXILIO DE TRANSPORTE ====================
    double auxilioTransporte = 0;
    if (recibeAuxilioTransporte(salarioBase)) {
      auxilioTransporte = auxilioTransporte2025;
      detalles.add(PayDetail(
        concepto: 'Auxilio de Transporte',
        horas: 0,
        tarifa: 0,
        total: auxilioTransporte,
      ));
    }

    // ==================== DEDUCCIONES ====================
    final deduccionSalud = salarioBase * porcentajeSalud;
    final deduccionPension = salarioBase * porcentajePension;
    final totalDeducciones = deduccionSalud + deduccionPension;

    detalles.add(PayDetail(
      concepto: 'Salud (4%)',
      horas: 0,
      tarifa: 0,
      total: -deduccionSalud,
    ));

    detalles.add(PayDetail(
      concepto: 'Pensión (4%)',
      horas: 0,
      tarifa: 0,
      total: -deduccionPension,
    ));

    // ==================== TOTAL NETO ====================
    final totalNeto = totalDevengado + auxilioTransporte - totalDeducciones;

    return PayResult(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
      periodo: periodo,
      horasNormales: horasNormales,
      horasExtra: horasExtraDiurnas + horasExtraNocturnas,
      horasNocturnas: horasNocturnas,
      horasDominicales: horasDominicales,
      totalDevengado: totalDevengado,
      detalles: detalles,
      auxilioTransporte: auxilioTransporte,
      deduccionSalud: deduccionSalud,
      deduccionPension: deduccionPension,
      totalNeto: totalNeto,
    );
  }

  /// Compara el pago estimado con el pago real
  static PayComparison compararPagos({
    required double estimado,
    required double real,
  }) {
    final diferencia = estimado - real;
    final porcentajeDiferencia = (diferencia / estimado) * 100;
    
    return PayComparison(
      estimado: estimado,
      real: real,
      diferencia: diferencia,
      porcentajeDiferencia: porcentajeDiferencia,
      esCorrecto: diferencia.abs() < 1000, // Margen de 1000 pesos
    );
  }

  /// Calcula la tarifa por hora según el tipo
  static double calcularTarifaHora({
    required double salarioBase,
    required ShiftType tipo,
    bool esFestivo = false,
  }) {
    final valorBase = calcularValorHoraBase(salarioBase);

    if (esFestivo || tipo == ShiftType.dominical) {
      if (tipo == ShiftType.extra) {
        return valorBase * recargoExtraDominical; // +100%
      }
      return valorBase * recargoDominical; // +75%
    }

    switch (tipo) {
      case ShiftType.normal:
        return valorBase;
      case ShiftType.extra:
        return valorBase * recargoExtraDiurna; // +25%
      case ShiftType.nocturno:
        return valorBase * recargoNocturno; // +35%
      case ShiftType.dominical:
        return valorBase * recargoDominical; // +75%
    }
  }

  /// Valida si las horas extra superan el límite legal
  static ValidationResult validarHorasExtra(double horasExtra, DateTime periodo) {
    const maxHorasExtraSemana = 12.0;
    const maxHorasExtraMes = 48.0;

    if (horasExtra > maxHorasExtraMes) {
      return ValidationResult(
        esValido: false,
        mensaje: 'Las horas extra superan el límite legal de 48 horas mensuales',
        nivel: NivelAlerta.critico,
      );
    }

    if (horasExtra > maxHorasExtraSemana) {
      return ValidationResult(
        esValido: true,
        mensaje: 'Has superado las 12 horas extra semanales recomendadas',
        nivel: NivelAlerta.advertencia,
      );
    }

    return ValidationResult(
      esValido: true,
      mensaje: 'Horas extra dentro del límite legal',
      nivel: NivelAlerta.normal,
    );
  }

  /// Calcula el recargo nocturno automáticamente según la hora
  static double calcularRecargoSegunHora(DateTime horaInicio, DateTime horaFin) {
    // Horario nocturno: 21:00 a 06:00
    final horaInicioNocturna = 21;
    final horaFinNocturna = 6;

    final esNocturno = horaInicio.hour >= horaInicioNocturna || 
                       horaInicio.hour < horaFinNocturna;

    return esNocturno ? recargoNocturno : 1.0;
  }
}

// ==================== CLASES DE APOYO ====================

class PayComparison {
  final double estimado;
  final double real;
  final double diferencia;
  final double porcentajeDiferencia;
  final bool esCorrecto;

  PayComparison({
    required this.estimado,
    required this.real,
    required this.diferencia,
    required this.porcentajeDiferencia,
    required this.esCorrecto,
  });
}

class ValidationResult {
  final bool esValido;
  final String mensaje;
  final NivelAlerta nivel;

  ValidationResult({
    required this.esValido,
    required this.mensaje,
    required this.nivel,
  });
}

enum NivelAlerta {
  normal,
  advertencia,
  critico,
}