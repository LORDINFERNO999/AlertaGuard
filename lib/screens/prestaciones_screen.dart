import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/models/user.dart';
import '../services/pdf_service.dart';

class PrestacionesScreen extends StatefulWidget {
  final User user;

  const PrestacionesScreen({
    super.key,
    required this.user,
  });

  @override
  State<PrestacionesScreen> createState() => _PrestacionesScreenState();
}

class _PrestacionesScreenState extends State<PrestacionesScreen> {
  // ================== FORMATO MONEDA ==================
  final NumberFormat formatCurrency = NumberFormat.currency(
    locale: 'es_CO',
    symbol: '\$',
    decimalDigits: 0,
  );

  // ================== DÍAS TRABAJADOS ==================
  int get _diasTrabajados {
    final now = DateTime.now();
    return now.difference(widget.user.fechaIngreso).inDays;
  }

  // ================== CÁLCULOS ==================
  double get _vacaciones {
    final diasVacaciones = (_diasTrabajados / 360) * 15;
    return (widget.user.salarioBase / 30) * diasVacaciones;
  }

  int get _diasVacaciones {
    return ((_diasTrabajados / 360) * 15).round();
  }

  double get _prima {
    return (widget.user.salarioBase * (_diasTrabajados / 30)) / 12;
  }

  double get _cesantias {
    return (widget.user.salarioBase * (_diasTrabajados / 30)) / 12;
  }

  double get _interesesCesantias {
    return _cesantias * 0.12 * (_diasTrabajados / 360);
  }

  double get _totalPrestaciones {
    return _vacaciones + _prima + _cesantias + _interesesCesantias;
  }

  // ================== UI ==================
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ---------- PERIODO ----------
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Fecha de Ingreso',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${widget.user.fechaIngreso.day}/${widget.user.fechaIngreso.month}/${widget.user.fechaIngreso.year}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Días Trabajados',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$_diasTrabajados días',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // ---------- TOTAL ----------
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF8B5CF6), Color(0xFF7C3AED)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                const Text(
                  'Total Prestaciones',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  formatCurrency.format(_totalPrestaciones),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 38,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ---------- DESGLOSE ----------
          _PrestacionCard(
            icon: Icons.beach_access,
            title: 'Vacaciones',
            subtitle: 'Días acumulados: $_diasVacaciones',
            amount: formatCurrency.format(_vacaciones),
            gradient: const LinearGradient(
              colors: [Color(0xFF3B82F6), Color(0xFF2563EB)],
            ),
          ),

          const SizedBox(height: 12),

          _PrestacionCard(
            icon: Icons.card_giftcard,
            title: 'Prima de Servicios',
            subtitle: 'Semestral acumulada',
            amount: formatCurrency.format(_prima),
            gradient: const LinearGradient(
              colors: [Color(0xFF10B981), Color(0xFF059669)],
            ),
          ),

          const SizedBox(height: 12),

          _PrestacionCard(
            icon: Icons.savings,
            title: 'Cesantías',
            subtitle: 'Acumuladas',
            amount: formatCurrency.format(_cesantias),
            gradient: const LinearGradient(
              colors: [Color(0xFF8B5CF6), Color(0xFF7C3AED)],
            ),
          ),

          const SizedBox(height: 12),

          _PrestacionCard(
            icon: Icons.trending_up,
            title: 'Intereses de Cesantías',
            subtitle: '12% anual',
            amount: formatCurrency.format(_interesesCesantias),
            gradient: const LinearGradient(
              colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
            ),
          ),

          const SizedBox(height: 32),

          // ---------- BOTÓN PDF ----------
          OutlinedButton.icon(
            onPressed: () async {
              await PDFService().generatePrestacionesPDF(
                user: widget.user,
                vacaciones: _vacaciones,
                diasVacaciones: _diasVacaciones,
                prima: _prima,
                cesantias: _cesantias,
                intereses: _interesesCesantias,
                total: _totalPrestaciones,
              );

              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('PDF generado correctamente'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            icon: const Icon(Icons.download),
            label: const Text('Descargar Reporte PDF'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ],
      ),
    );
  }
}

// ================== CARD ==================
class _PrestacionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String amount;
  final Gradient gradient;

  const _PrestacionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
          Text(
            amount,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
