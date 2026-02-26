import 'package:flutter/material.dart';
import '../data/models/user.dart';
import '../data/models/health_risk.dart';
import '../data/models/shift.dart';
import '../services/storage_service.dart';

class HealthScreen extends StatefulWidget {
  final User user;

  const HealthScreen({super.key, required this.user});

  @override
  State<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends State<HealthScreen> {
  // ✅ DATOS DINÁMICOS (se calculan de los turnos reales)
  List<Shift> _shifts = [];
  RiskLevel _nivelRiesgo = RiskLevel.bajo;
  double _horasSemanales = 0;
  int _turnosNocturnos = 0;
  int _domingosTrabajados = 0;
  String _descansoEntreTurnos = 'Calculando...';

  @override
  void initState() {
    super.initState();
    _loadAndCalculateData();
  }

  // ✅ CARGAR Y CALCULAR DATOS REALES (CORREGIDO)
  Future<void> _loadAndCalculateData() async {
    final shiftsData = await StorageService().getShifts(); // ← CORREGIDO: agregado await
    _shifts = shiftsData.map((e) => Shift.fromJson(e)).toList();
    
    setState(() {
      _horasSemanales = _calcularHorasSemanales();
      _turnosNocturnos = _contarTurnosNocturnos();
      _domingosTrabajados = _contarDomingosTrabajados();
      _descansoEntreTurnos = _verificarDescanso();
      _nivelRiesgo = _calcularNivelRiesgo();
    });
  }

  // ✅ CALCULAR HORAS DE ESTA SEMANA
  double _calcularHorasSemanales() {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final weekEnd = weekStart.add(const Duration(days: 7));

    return _shifts
        .where((shift) =>
            shift.fecha.isAfter(weekStart) && shift.fecha.isBefore(weekEnd))
        .fold(0.0, (sum, shift) => sum + shift.horas);
  }

  // ✅ CONTAR TURNOS NOCTURNOS (últimos 30 días)
  int _contarTurnosNocturnos() {
    final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
    return _shifts
        .where((shift) =>
            shift.tipo == ShiftType.nocturno &&
            shift.fecha.isAfter(thirtyDaysAgo))
        .length;
  }

  // ✅ CONTAR DOMINGOS TRABAJADOS (último mes)
  int _contarDomingosTrabajados() {
    final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
    return _shifts
        .where((shift) =>
            (shift.fecha.weekday == DateTime.sunday || shift.esFestivo) &&
            shift.fecha.isAfter(thirtyDaysAgo))
        .length;
  }

  // ✅ VERIFICAR DESCANSO ENTRE TURNOS
  String _verificarDescanso() {
    if (_shifts.length < 2) return 'Sin datos suficientes';

    final sortedShifts = List<Shift>.from(_shifts)
      ..sort((a, b) => a.fecha.compareTo(b.fecha));

    int problemasDescanso = 0;

    for (int i = 1; i < sortedShifts.length; i++) {
      final anterior = sortedShifts[i - 1];
      final actual = sortedShifts[i];
      
      final diferencia = actual.fecha.difference(anterior.fecha);
      
      // Si hay menos de 12 horas entre turnos
      if (diferencia.inHours < 12) {
        problemasDescanso++;
      }
    }

    if (problemasDescanso == 0) return 'Adecuado';
    if (problemasDescanso <= 2) return 'Aceptable';
    return 'Insuficiente';
  }

  // ✅ CALCULAR NIVEL DE RIESGO
  RiskLevel _calcularNivelRiesgo() {
    int puntosRiesgo = 0;

    // Horas semanales
    if (_horasSemanales > 60) {
      puntosRiesgo += 3;
    } else if (_horasSemanales > 48) {
      puntosRiesgo += 2;
    } else if (_horasSemanales > 44) {
      puntosRiesgo += 1;
    }

    // Turnos nocturnos
    if (_turnosNocturnos > 8) {
      puntosRiesgo += 2;
    } else if (_turnosNocturnos > 4) {
      puntosRiesgo += 1;
    }

    // Descanso
    if (_descansoEntreTurnos == 'Insuficiente') {
      puntosRiesgo += 2;
    } else if (_descansoEntreTurnos == 'Aceptable') {
      puntosRiesgo += 1;
    }

    // Domingos trabajados
    if (_domingosTrabajados > 3) {
      puntosRiesgo += 1;
    }

    // Determinar nivel
    if (puntosRiesgo >= 6) return RiskLevel.critico;
    if (puntosRiesgo >= 4) return RiskLevel.alto;
    if (puntosRiesgo >= 2) return RiskLevel.moderado;
    return RiskLevel.bajo;
  }

  Color _getRiskColor(RiskLevel risk) {
    switch (risk) {
      case RiskLevel.bajo:
        return const Color(0xFF10B981);
      case RiskLevel.moderado:
        return const Color(0xFFF59E0B);
      case RiskLevel.alto:
        return const Color(0xFFEF4444);
      case RiskLevel.critico:
        return const Color(0xFFDC2626);
    }
  }

  String _getRiskEmoji(RiskLevel risk) {
    switch (risk) {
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

  String _getRiskLabel(RiskLevel risk) {
    switch (risk) {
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

  String _getRiskDescription(RiskLevel risk) {
    switch (risk) {
      case RiskLevel.bajo:
        return 'Tu carga laboral está en niveles óptimos. Continúa manteniendo buenos hábitos.';
      case RiskLevel.moderado:
        return 'Estás cerca del límite recomendado. Monitorea tu carga de trabajo y descansa adecuadamente.';
      case RiskLevel.alto:
        return 'Tus horas de trabajo están elevadas. Es importante que descanses y recuperes energías.';
      case RiskLevel.critico:
        return 'Has superado las 60 horas semanales. Te recomendamos hablar con tu supervisor y tomar descanso.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Estado de Salud Laboral
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: _getRiskColor(_nivelRiesgo).withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _getRiskColor(_nivelRiesgo).withOpacity(0.3),
                width: 3,
              ),
            ),
            child: Column(
              children: [
                Text(
                  _getRiskEmoji(_nivelRiesgo),
                  style: const TextStyle(fontSize: 64),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Estado de Salud Laboral',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _getRiskLabel(_nivelRiesgo),
                  style: TextStyle(
                    fontSize: 18,
                    color: _getRiskColor(_nivelRiesgo),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _getRiskDescription(_nivelRiesgo),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Análisis de Carga Laboral
          Text(
            'Análisis de Carga Laboral',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _StatRow(
                    label: 'Horas esta semana',
                    value: '${_horasSemanales.toStringAsFixed(0)}h',
                    icon: Icons.access_time,
                    valueColor: _horasSemanales > 48
                        ? Colors.orange
                        : Colors.green,
                  ),
                  const Divider(height: 24),
                  _StatRow(
                    label: 'Turnos nocturnos',
                    value: '$_turnosNocturnos',
                    icon: Icons.nightlight_round,
                    valueColor: _turnosNocturnos > 3
                        ? Colors.orange
                        : Colors.blue,
                  ),
                  const Divider(height: 24),
                  _StatRow(
                    label: 'Descanso entre turnos',
                    value: _descansoEntreTurnos,
                    icon: Icons.hotel,
                    valueColor: _descansoEntreTurnos == 'Adecuado'
                        ? Colors.green
                        : _descansoEntreTurnos == 'Aceptable'
                            ? Colors.orange
                            : Colors.red,
                  ),
                  const Divider(height: 24),
                  _StatRow(
                    label: 'Domingos trabajados',
                    value: '$_domingosTrabajados',
                    icon: Icons.calendar_today,
                    valueColor: _domingosTrabajados > 2
                        ? Colors.orange
                        : Colors.blue,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Recomendaciones de Salud
          Text(
            'Recomendaciones de Salud',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),

          _RecommendationCard(
            emoji: '💤',
            title: 'Rutina de Sueño',
            description:
                'Mantén horarios regulares de sueño. Para turnos nocturnos, duerme en ambiente oscuro y silencioso.',
            color: Colors.blue,
          ),
          const SizedBox(height: 12),

          _RecommendationCard(
            emoji: '💧',
            title: 'Hidratación',
            description:
                'Bebe agua regularmente durante tu turno. Evita el exceso de cafeína después de las 4 PM.',
            color: Colors.green,
          ),
          const SizedBox(height: 12),

          _RecommendationCard(
            emoji: '🤸',
            title: 'Pausas Activas',
            description:
                'Realiza estiramientos cada 2 horas. Camina 5 minutos para activar la circulación.',
            color: Colors.purple,
          ),
          const SizedBox(height: 12),

          _RecommendationCard(
            emoji: '🧘',
            title: 'Manejo del Estrés',
            description:
                'Practica respiración profunda 5 minutos al día. Identifica señales de agotamiento emocional.',
            color: Colors.orange,
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color valueColor;

  const _StatRow({
    required this.label,
    required this.value,
    required this.icon,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Colors.grey.shade600, size: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey.shade700,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String description;
  final Color color;

  const _RecommendationCard({
    required this.emoji,
    required this.title,
    required this.description,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            emoji,
            style: const TextStyle(fontSize: 32),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}