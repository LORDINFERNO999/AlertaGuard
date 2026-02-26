import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/models/user.dart';
import '../data/models/shift.dart';
import '../data/models/pay_result.dart';
import '../services/storage_service.dart';
import '../services/salary_calculation_service.dart';
import '../services/pdf_service.dart';
import '../services/notification_service.dart';

// ================== FORMATO MONEDA COLOMBIANA ==================
String formatCurrency(double value) {
  final formatter = NumberFormat.currency(
    locale: 'es_CO',
    symbol: '\$',
    decimalDigits: 0,
  );
  return formatter.format(value);
}

// ================== PANTALLA ==================
class PayCalculatorScreen extends StatefulWidget {
  final User user;

  const PayCalculatorScreen({
    super.key,
    required this.user,
  });

  @override
  State<PayCalculatorScreen> createState() => _PayCalculatorScreenState();
}

class _PayCalculatorScreenState extends State<PayCalculatorScreen> {
  final TextEditingController _pagoRealController = TextEditingController();

  PayResult? _payResult;
  double? _pagoReal;
  double? _diferencia;
  List<Shift> _allShifts = []; // ✅ Variable agregada

  @override
  void initState() {
    super.initState();
    _calcularPago();
  }

  @override
  void dispose() {
    _pagoRealController.dispose();
    super.dispose();
  }

  // ================== CARGAR TURNOS ==================
  Future<void> _loadShifts() async {
    final shiftsData = await StorageService().getShifts();
    final shifts = shiftsData.map((json) => Shift.fromJson(json)).toList();
    
    setState(() {
      _allShifts = shifts;
    });
  }

  // ================== CÁLCULO DE PAGO ==================
  Future<void> _calcularPago() async {
    try {
      // Cargar turnos
      await _loadShifts();

      // Filtrar turnos del usuario
      final userShifts = _allShifts
          .where((shift) => shift.userId == widget.user.id)
          .toList();

      // Obtener el período actual (mes actual)
      final now = DateTime.now();
      final periodo = DateTime(now.year, now.month, 1);

      // Calcular pago usando el servicio
      final result = SalaryCalculationService.calculatePay(
        shifts: userShifts,
        salarioBase: widget.user.salarioBase,
        periodo: periodo,
        userId: widget.user.id,
      );

      setState(() {
        _payResult = result;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al calcular pago: $e')),
        );
      }
    }
  }

  // ================== COMPARAR PAGO ==================
  void _compararPago() {
    if (_pagoRealController.text.isEmpty || _payResult == null) return;

    final pagoReal = double.tryParse(_pagoRealController.text);
    if (pagoReal == null) return;

    final comparison = SalaryCalculationService.compararPagos(
      estimado: _payResult!.totalNeto,
      real: pagoReal,
    );

    setState(() {
      _pagoReal = pagoReal;
      _diferencia = comparison.diferencia;
    });
  }

  // ================== UI ==================
  @override
  Widget build(BuildContext context) {
    if (_payResult == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ================== TOTAL ==================
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF10B981), Color(0xFF059669)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                const Text(
                  'Total a Recibir',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
                const SizedBox(height: 8),
                Text(
                  formatCurrency(_payResult!.totalNeto),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Total devengado: ${formatCurrency(_payResult!.totalDevengado)}',
                  style: TextStyle(color: Colors.white.withOpacity(0.9)),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ================== DESGLOSE ==================
          Text(
            'Desglose Detallado',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),

          ..._payResult!.detalles.map(
            (detalle) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _PayDetailCard(
                detalle: detalle,
                color: detalle.esDeduccion ? Colors.red : Colors.blue,
              ),
            ),
          ),

          const SizedBox(height: 24),

          // ================== COMPARAR ==================
          Text(
            'Comparar con Pago Real',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  TextFormField(
                    controller: _pagoRealController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Pago recibido',
                      prefixText: '\$ ',
                      prefixIcon: Icon(Icons.attach_money),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _compararPago,
                    child: const Text('Detectar Diferencias'),
                  ),

                  if (_diferencia != null && _diferencia! > 0) ...[
                    const SizedBox(height: 24),

                    // ================== BOTÓN PDF ==================
                    ElevatedButton.icon(
                      onPressed: () async {
                        if (_pagoReal == null || _payResult == null) return;

                        await PDFService().generatePayClaimPDF(
                          user: widget.user,
                          estimado: _payResult!.totalDevengado,
                          real: _pagoReal!,
                          diferencia: _diferencia!,
                          detalles: _payResult!.detalles,
                        );

                        // ✅ NOTIFICACIÓN CORRECTA
                        NotificationService().showNotification(
                          title: '📄 PDF Generado',
                          body:
                              'Tu reclamo de pago ha sido generado correctamente',
                        );

                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'PDF de reclamo generado correctamente',
                              ),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.picture_as_pdf),
                      label: const Text('Generar Reclamo PDF'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ================== COMPONENTE DETALLE ==================
class _PayDetailCard extends StatelessWidget {
  final PayDetail detalle;
  final Color color;

  const _PayDetailCard({
    required this.detalle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  detalle.concepto,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                if (detalle.horas > 0)
                  Text(
                    '${detalle.horas.toStringAsFixed(0)}h × ${formatCurrency(detalle.tarifa)}',
                    style: const TextStyle(fontSize: 12),
                  ),
              ],
            ),
          ),
          Text(
            formatCurrency(detalle.total.abs()),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: detalle.esDeduccion ? Colors.red : color,
            ),
          ),
        ],
      ),
    );
  }
}