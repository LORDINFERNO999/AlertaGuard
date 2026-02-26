class PrestacionesService {
  /// Calcula las vacaciones acumuladas
  static double calculateVacaciones({
    required double salarioBase,
    required int diasTrabajados,
  }) {
    // 15 días por año trabajado
    final diasVacaciones = (diasTrabajados / 360) * 15;
    final salarioDiario = salarioBase / 30;
    return salarioDiario * diasVacaciones;
  }

  /// Calcula los días de vacaciones
  static int calculateDiasVacaciones(int diasTrabajados) {
    return ((diasTrabajados / 360) * 15).round();
  }

  /// Calcula la prima de servicios
  static double calculatePrima({
    required double salarioBase,
    required int diasTrabajados,
  }) {
    // 30 días de salario por año / 2 semestres
    final mesesTrabajados = diasTrabajados / 30;
    return (salarioBase * mesesTrabajados) / 12;
  }

  /// Calcula las cesantías
  static double calculateCesantias({
    required double salarioBase,
    required int diasTrabajados,
  }) {
    // Un mes de salario por año trabajado
    final mesesTrabajados = diasTrabajados / 30;
    return (salarioBase * mesesTrabajados) / 12;
  }

  /// Calcula los intereses sobre las cesantías
  static double calculateInteresesCesantias({
    required double cesantias,
    required int diasTrabajados,
  }) {
    // 12% anual sobre el saldo de cesantías
    final aniosTrabajados = diasTrabajados / 360;
    return cesantias * 0.12 * aniosTrabajados;
  }

  /// Calcula el total de prestaciones
  static double calculateTotalPrestaciones({
    required double salarioBase,
    required int diasTrabajados,
  }) {
    final vacaciones =
        calculateVacaciones(salarioBase: salarioBase, diasTrabajados: diasTrabajados);
    final prima =
        calculatePrima(salarioBase: salarioBase, diasTrabajados: diasTrabajados);
    final cesantias =
        calculateCesantias(salarioBase: salarioBase, diasTrabajados: diasTrabajados);
    final intereses = calculateInteresesCesantias(
        cesantias: cesantias, diasTrabajados: diasTrabajados);

    return vacaciones + prima + cesantias + intereses;
  }
}