import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../data/models/user.dart';
import '../data/models/shift.dart';
import '../services/storage_service.dart';

class StatisticsScreen extends StatefulWidget {
  final User user;

  const StatisticsScreen({super.key, required this.user});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  List<Shift> _shifts = [];
  String _selectedPeriod = 'mes'; // mes, trimestre, año

  @override
  void initState() {
    super.initState();
    _loadShifts();
  }

  Future<void> _loadShifts() async {
    final shiftsData = await StorageService().getShifts();
    setState(() {
      _shifts = shiftsData.map((e) => Shift.fromJson(e)).toList();
    });
  }

  // Calcular horas por semana
  Map<String, double> _getWeeklyHours() {
    final now = DateTime.now();
    final weeks = <String, double>{};

    for (int i = 3; i >= 0; i--) {
      final weekStart = now.subtract(Duration(days: now.weekday - 1 + (i * 7)));
      final weekEnd = weekStart.add(const Duration(days: 7));

      final hours = _shifts
          .where((s) => s.fecha.isAfter(weekStart) && s.fecha.isBefore(weekEnd))
          .fold(0.0, (sum, s) => sum + s.horas);

      final weekLabel = 'S${4 - i}';
      weeks[weekLabel] = hours;
    }

    return weeks;
  }

  // Calcular horas por mes
  Map<String, double> _getMonthlyHours() {
    final now = DateTime.now();
    final months = <String, double>{};
    final monthNames = ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 
                        'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'];

    for (int i = 5; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i, 1);
      final nextMonth = DateTime(now.year, now.month - i + 1, 1);

      final hours = _shifts
          .where((s) => s.fecha.isAfter(month) && s.fecha.isBefore(nextMonth))
          .fold(0.0, (sum, s) => sum + s.horas);

      months[monthNames[month.month - 1]] = hours;
    }

    return months;
  }

  // Distribución por tipo de turno
  Map<String, int> _getShiftTypeDistribution() {
    final distribution = <String, int>{
      'Normal': 0,
      'Nocturno': 0,
      'Dominical': 0,
      'Extra': 0,
    };

    for (final shift in _shifts) {
      switch (shift.tipo) {
        case ShiftType.normal:
          distribution['Normal'] = distribution['Normal']! + 1;
          break;
        case ShiftType.nocturno:
          distribution['Nocturno'] = distribution['Nocturno']! + 1;
          break;
        case ShiftType.dominical:
          distribution['Dominical'] = distribution['Dominical']! + 1;
          break;
        case ShiftType.extra:
          distribution['Extra'] = distribution['Extra']! + 1;
          break;
      }
    }

    return distribution;
  }

  // Calcular ingresos mensuales
  Map<String, double> _getMonthlyIncome() {
    final now = DateTime.now();
    final income = <String, double>{};
    final monthNames = ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 
                        'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'];
    final hourlyRate = widget.user.salarioBase / 240;

    for (int i = 5; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i, 1);
      final nextMonth = DateTime(now.year, now.month - i + 1, 1);

      final monthShifts = _shifts
          .where((s) => s.fecha.isAfter(month) && s.fecha.isBefore(nextMonth))
          .toList();

      double total = 0;
      for (final shift in monthShifts) {
        switch (shift.tipo) {
          case ShiftType.normal:
            total += shift.horas * hourlyRate;
            break;
          case ShiftType.extra:
            total += shift.horas * hourlyRate * 1.25;
            break;
          case ShiftType.nocturno:
            total += shift.horas * hourlyRate * 1.35;
            break;
          case ShiftType.dominical:
            total += shift.horas * hourlyRate * 1.75;
            break;
        }
      }

      income[monthNames[month.month - 1]] = total;
    }

    return income;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Estadísticas'),
        centerTitle: true,
      ),
      body: _shifts.isEmpty
          ? const Center(
              child: Text(
                'No hay datos suficientes para mostrar estadísticas',
                style: TextStyle(fontSize: 16),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Selector de período
                  _buildPeriodSelector(),
                  const SizedBox(height: 24),

                  // Resumen General
                  _buildSummaryCards(),
                  const SizedBox(height: 24),

                  // Gráfico de Horas por Semana
                  _buildChartCard(
                    'Horas Trabajadas por Semana',
                    _buildWeeklyHoursChart(),
                  ),
                  const SizedBox(height: 24),

                  // Gráfico de Ingresos Mensuales
                  _buildChartCard(
                    'Ingresos Mensuales Estimados',
                    _buildMonthlyIncomeChart(),
                  ),
                  const SizedBox(height: 24),

                  // Gráfico de Distribución de Turnos
                  _buildChartCard(
                    'Distribución de Tipos de Turno',
                    _buildPieChart(),
                  ),
                  const SizedBox(height: 24),

                  // Gráfico de Horas Mensuales
                  _buildChartCard(
                    'Horas Trabajadas por Mes',
                    _buildMonthlyHoursChart(),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildPeriodSelector() {
    return Row(
      children: [
        Expanded(
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'semana', label: Text('Semana')),
              ButtonSegment(value: 'mes', label: Text('Mes')),
              ButtonSegment(value: 'año', label: Text('Año')),
            ],
            selected: {_selectedPeriod},
            onSelectionChanged: (Set<String> selection) {
              setState(() {
                _selectedPeriod = selection.first;
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCards() {
    final totalHoras = _shifts.fold(0.0, (sum, s) => sum + s.horas);
    final promedioSemanal = _getWeeklyHours().values.isNotEmpty
        ? _getWeeklyHours().values.reduce((a, b) => a + b) / 
          _getWeeklyHours().length
        : 0.0;
    final turnosEsteMes = _shifts.where((s) {
      final now = DateTime.now();
      return s.fecha.month == now.month && s.fecha.year == now.year;
    }).length;

    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            icon: Icons.timer,
            value: totalHoras.toStringAsFixed(0),
            label: 'Total Horas',
            color: Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryCard(
            icon: Icons.trending_up,
            value: promedioSemanal.toStringAsFixed(0),
            label: 'Promedio Semanal',
            color: Colors.green,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryCard(
            icon: Icons.calendar_month,
            value: turnosEsteMes.toString(),
            label: 'Turnos este mes',
            color: Colors.orange,
          ),
        ),
      ],
    );
  }

  Widget _buildChartCard(String title, Widget chart) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 200,
              child: chart,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyHoursChart() {
    final data = _getWeeklyHours();
    if (data.isEmpty) {
      return const Center(child: Text('No hay datos'));
    }

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: (data.values.reduce((a, b) => a > b ? a : b) * 1.2),
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              return BarTooltipItem(
                '${rod.toY.toStringAsFixed(0)}h',
                const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index >= 0 && index < data.keys.length) {
                  return Text(
                    data.keys.elementAt(index),
                    style: const TextStyle(fontSize: 12),
                  );
                }
                return const Text('');
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                return Text(
                  '${value.toInt()}h',
                  style: const TextStyle(fontSize: 10),
                );
              },
            ),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
        ),
        borderData: FlBorderData(show: false),
        barGroups: List.generate(
          data.length,
          (index) => BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: data.values.elementAt(index),
                color: Colors.blue,
                width: 20,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMonthlyIncomeChart() {
    final data = _getMonthlyIncome();
    final formatCurrency = NumberFormat.currency(
      locale: 'es_CO',
      symbol: '\$',
      decimalDigits: 0,
    );

    if (data.isEmpty) {
      return const Center(child: Text('No hay datos'));
    }

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
        ),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index >= 0 && index < data.keys.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      data.keys.elementAt(index),
                      style: const TextStyle(fontSize: 10),
                    ),
                  );
                }
                return const Text('');
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 60,
              getTitlesWidget: (value, meta) {
                return Text(
                  formatCurrency.format(value).substring(0, 3) + 'K',
                  style: const TextStyle(fontSize: 9),
                );
              },
            ),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: List.generate(
              data.length,
              (index) => FlSpot(
                index.toDouble(),
                data.values.elementAt(index),
              ),
            ),
            isCurved: true,
            color: Colors.green,
            barWidth: 3,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: Colors.green.withOpacity(0.2),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                return LineTooltipItem(
                  formatCurrency.format(spot.y),
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildPieChart() {
    final data = _getShiftTypeDistribution();
    final total = data.values.fold(0, (sum, count) => sum + count);

    if (total == 0) {
      return const Center(child: Text('No hay datos'));
    }

    final colors = {
      'Normal': Colors.blue,
      'Nocturno': Colors.indigo,
      'Dominical': Colors.orange,
      'Extra': Colors.purple,
    };

    return Row(
      children: [
        Expanded(
          flex: 2,
          child: PieChart(
            PieChartData(
              sections: data.entries.where((e) => e.value > 0).map((entry) {
                final percentage = (entry.value / total * 100).toStringAsFixed(1);
                return PieChartSectionData(
                  value: entry.value.toDouble(),
                  title: '$percentage%',
                  color: colors[entry.key],
                  radius: 60,
                  titleStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                );
              }).toList(),
              sectionsSpace: 2,
              centerSpaceRadius: 40,
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: data.entries.where((e) => e.value > 0).map((entry) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: colors[entry.key],
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${entry.key}: ${entry.value}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildMonthlyHoursChart() {
    final data = _getMonthlyHours();

    if (data.isEmpty) {
      return const Center(child: Text('No hay datos'));
    }

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: (data.values.reduce((a, b) => a > b ? a : b) * 1.2),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index >= 0 && index < data.keys.length) {
                  return Text(
                    data.keys.elementAt(index),
                    style: const TextStyle(fontSize: 10),
                  );
                }
                return const Text('');
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                return Text(
                  '${value.toInt()}h',
                  style: const TextStyle(fontSize: 10),
                );
              },
            ),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
        ),
        borderData: FlBorderData(show: false),
        barGroups: List.generate(
          data.length,
          (index) => BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: data.values.elementAt(index),
                gradient: const LinearGradient(
                  colors: [Colors.blue, Colors.lightBlue],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
                width: 16,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _SummaryCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}