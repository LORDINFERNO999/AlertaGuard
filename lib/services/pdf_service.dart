import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import '../data/models/user.dart';
import '../data/models/shift.dart';
import '../data/models/pay_result.dart';

class PDFService {
  final formatCurrency = NumberFormat.currency(
    locale: 'es_CO',
    symbol: '\$',
    decimalDigits: 0,
  );

  final formatDate = DateFormat('dd/MM/yyyy');

  /// Genera PDF de reclamo de pago
  Future<void> generatePayClaimPDF({
    required User user,
    required double estimado,
    required double real,
    required double diferencia,
    required List<PayDetail> detalles,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              _buildHeader(),
              pw.SizedBox(height: 30),

              // Título
              pw.Center(
                child: pw.Text(
                  'RECLAMO DE PAGO',
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 20),

              // Información del empleado
              _buildSection(
                'INFORMACIÓN DEL EMPLEADO',
                [
                  'Nombre: ${user.nombre}',
                  'Empresa: ${user.empresa}',
                  'Fecha: ${formatDate.format(DateTime.now())}',
                ],
              ),
              pw.SizedBox(height: 20),

              // Resumen
              _buildSection(
                'RESUMEN DE DIFERENCIA',
                [
                  'Pago Estimado: ${formatCurrency.format(estimado)}',
                  'Pago Recibido: ${formatCurrency.format(real)}',
                  'Diferencia: ${formatCurrency.format(diferencia)}',
                ],
                highlight: true,
              ),
              pw.SizedBox(height: 20),

              // Desglose
              pw.Text(
                'DESGLOSE DETALLADO',
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 10),

              // Tabla de detalles
              _buildTable(detalles),
              pw.SizedBox(height: 30),

              // Firma
              pw.Divider(),
              pw.SizedBox(height: 20),
              pw.Text('Firma del empleado: _______________________'),
              pw.SizedBox(height: 40),

              // Footer
              pw.Text(
                'Documento generado por AlertaGuard',
                style: const pw.TextStyle(
                  fontSize: 10,
                  color: PdfColors.grey,
                ),
              ),
            ],
          );
        },
      ),
    );

    // Mostrar preview y permitir imprimir/compartir
    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
      name: 'Reclamo_Pago_${DateTime.now().millisecondsSinceEpoch}.pdf',
    );
  }

  /// Genera PDF de prestaciones sociales
  Future<void> generatePrestacionesPDF({
    required User user,
    required double vacaciones,
    required int diasVacaciones,
    required double prima,
    required double cesantias,
    required double intereses,
    required double total,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              pw.SizedBox(height: 30),

              pw.Center(
                child: pw.Text(
                  'CERTIFICADO DE PRESTACIONES SOCIALES',
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                  ),
                  textAlign: pw.TextAlign.center,
                ),
              ),
              pw.SizedBox(height: 20),

              _buildSection(
                'INFORMACIÓN DEL EMPLEADO',
                [
                  'Nombre: ${user.nombre}',
                  'Empresa: ${user.empresa}',
                  'Salario Base: ${formatCurrency.format(user.salarioBase)}',
                  'Fecha de Ingreso: ${formatDate.format(user.fechaIngreso)}',
                  'Fecha de Reporte: ${formatDate.format(DateTime.now())}',
                ],
              ),
              pw.SizedBox(height: 20),

              pw.Text(
                'PRESTACIONES ACUMULADAS',
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 10),

              _buildPrestacionItem(
                'Vacaciones',
                formatCurrency.format(vacaciones),
                '$diasVacaciones días acumulados',
              ),
              _buildPrestacionItem(
                'Prima de Servicios',
                formatCurrency.format(prima),
                'Semestral acumulada',
              ),
              _buildPrestacionItem(
                'Cesantías',
                formatCurrency.format(cesantias),
                'Acumuladas del período',
              ),
              _buildPrestacionItem(
                'Intereses Cesantías',
                formatCurrency.format(intereses),
                '12% anual',
              ),
              pw.Divider(),
              pw.SizedBox(height: 10),

              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'TOTAL',
                    style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    formatCurrency.format(total),
                    style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blue,
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 30),

              pw.Text(
                'NOTA LEGAL',
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 5),
              pw.Text(
                'Este documento es un cálculo estimado basado en la información '
                'proporcionada. Para valores oficiales, consulte con el departamento '
                'de recursos humanos de su empresa.',
                style: const pw.TextStyle(fontSize: 10),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
      name: 'Prestaciones_${DateTime.now().millisecondsSinceEpoch}.pdf',
    );
  }

  /// Genera PDF de historial de turnos
  Future<void> generateShiftHistoryPDF({
    required User user,
    required List<Shift> shifts,
  }) async {
    final pdf = pw.Document();

    // Calcular totales
    final totalHoras = shifts.fold(0.0, (sum, s) => sum + s.horas);
    final turnosNormales = shifts.where((s) => s.tipo == ShiftType.normal).length;
    final turnosNocturnos = shifts.where((s) => s.tipo == ShiftType.nocturno).length;
    final turnosDominicales = shifts.where((s) => s.tipo == ShiftType.dominical).length;
    final turnosExtra = shifts.where((s) => s.tipo == ShiftType.extra).length;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              pw.SizedBox(height: 30),

              pw.Center(
                child: pw.Text(
                  'HISTORIAL DE TURNOS',
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 20),

              _buildSection(
                'RESUMEN',
                [
                  'Empleado: ${user.nombre}',
                  'Total de turnos: ${shifts.length}',
                  'Total de horas: ${totalHoras.toStringAsFixed(0)}h',
                  'Turnos normales: $turnosNormales',
                  'Turnos nocturnos: $turnosNocturnos',
                  'Turnos dominicales: $turnosDominicales',
                  'Horas extra: $turnosExtra',
                ],
              ),
              pw.SizedBox(height: 20),

              pw.Text(
                'DETALLE DE TURNOS',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 10),

              _buildShiftsTable(shifts),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
      name: 'Historial_Turnos_${DateTime.now().millisecondsSinceEpoch}.pdf',
    );
  }

  // ==================== HELPERS ====================

  pw.Widget _buildHeader() {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: PdfColors.blue,
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(10)),
      ),
      child: pw.Row(
        children: [
          pw.Container(
            width: 40,
            height: 40,
            decoration: const pw.BoxDecoration(
              color: PdfColors.white,
              borderRadius: pw.BorderRadius.all(pw.Radius.circular(8)),
            ),
            child: pw.Center(
              child: pw.Text(
                '🛡️',
                style: const pw.TextStyle(fontSize: 24),
              ),
            ),
          ),
          pw.SizedBox(width: 10),
          pw.Text(
            'AlertaGuard',
            style: pw.TextStyle(
              fontSize: 24,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildSection(String title, List<String> items,
      {bool highlight = false}) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: highlight ? PdfColors.blue50 : PdfColors.grey100,
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
              color: highlight ? PdfColors.blue900 : PdfColors.black,
            ),
          ),
          pw.SizedBox(height: 8),
          ...items.map(
            (item) => pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 4),
              child: pw.Text(
                item,
                style: const pw.TextStyle(fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildTable(List<PayDetail> detalles) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey400),
      children: [
        // Header
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey300),
          children: [
            _buildTableCell('Concepto', isHeader: true),
            _buildTableCell('Horas', isHeader: true),
            _buildTableCell('Tarifa', isHeader: true),
            _buildTableCell('Total', isHeader: true),
          ],
        ),
        // Rows
        ...detalles.map(
          (detalle) => pw.TableRow(
            children: [
              _buildTableCell(detalle.concepto),
              _buildTableCell(detalle.horas.toStringAsFixed(0)),
              _buildTableCell(formatCurrency.format(detalle.tarifa)),
              _buildTableCell(formatCurrency.format(detalle.total)),
            ],
          ),
        ),
      ],
    );
  }

  pw.Widget _buildTableCell(String text, {bool isHeader = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: isHeader ? 12 : 10,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  pw.Widget _buildPrestacionItem(String title, String amount, String subtitle) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 10),
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                title,
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text(
                subtitle,
                style: const pw.TextStyle(
                  fontSize: 10,
                  color: PdfColors.grey700,
                ),
              ),
            ],
          ),
          pw.Text(
            amount,
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.blue,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildShiftsTable(List<Shift> shifts) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey400),
      columnWidths: {
        0: const pw.FlexColumnWidth(2),
        1: const pw.FlexColumnWidth(2),
        2: const pw.FlexColumnWidth(1),
        3: const pw.FlexColumnWidth(2),
      },
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey300),
          children: [
            _buildTableCell('Fecha', isHeader: true),
            _buildTableCell('Código', isHeader: true),
            _buildTableCell('Horas', isHeader: true),
            _buildTableCell('Tipo', isHeader: true),
          ],
        ),
        ...shifts.map(
          (shift) => pw.TableRow(
            children: [
              _buildTableCell(formatDate.format(shift.fecha)),
              _buildTableCell(shift.codigo),
              _buildTableCell('${shift.horas}h'),
              _buildTableCell(shift.tipoLabel),
            ],
          ),
        ),
      ],
    );
  }
}