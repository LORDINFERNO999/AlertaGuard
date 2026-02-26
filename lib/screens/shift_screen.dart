import 'package:flutter/material.dart';

import '../data/models/user.dart';
import '../data/models/shift.dart';
import '../services/storage_service.dart';
import '../services/pdf_service.dart';

class ShiftScreen extends StatefulWidget {
  final User user;

  const ShiftScreen({
    super.key,
    required this.user,
  });

  @override
  State<ShiftScreen> createState() => _ShiftScreenState();
}

class _ShiftScreenState extends State<ShiftScreen> {
  final List<Shift> _shifts = [];
  final _formKey = GlobalKey<FormState>();

  final _codigoController = TextEditingController();
  final _horasController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  ShiftType _selectedType = ShiftType.normal;
  bool _esFestivo = false;

  @override
  void initState() {
    super.initState();
    _loadShifts();
  }

  @override
  void dispose() {
    _codigoController.dispose();
    _horasController.dispose();
    super.dispose();
  }

  // ================== ESTADÍSTICAS ==================

  int get _totalTurnos => _shifts.length;

  double get _totalHoras {
    return _shifts.fold(0.0, (sum, shift) => sum + shift.horas);
  }

  double get _horasEstaSemana {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final weekEnd = weekStart.add(const Duration(days: 7));

    return _shifts
        .where(
          (shift) =>
              shift.fecha.isAfter(weekStart) &&
              shift.fecha.isBefore(weekEnd),
        )
        .fold(0.0, (sum, shift) => sum + shift.horas);
  }

  // ================== STORAGE (CORREGIDO) ==================

  Future<void> _loadShifts() async {
    final shiftsData = await StorageService().getShifts(); // ← CORREGIDO: agregado await
    setState(() {
      _shifts
        ..clear()
        ..addAll(shiftsData.map((e) => Shift.fromJson(e)))
        ..sort((a, b) => b.fecha.compareTo(a.fecha));
    });
  }

  Future<void> _addShift() async {
    if (!_formKey.currentState!.validate()) return;

    final shift = Shift(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: widget.user.id,
      fecha: _selectedDate,
      codigo: _codigoController.text,
      horas: double.parse(_horasController.text),
      tipo: _selectedType,
      esFestivo: _esFestivo,
    );

    await StorageService().addShift(shift.toJson());

    setState(() {
      _shifts.add(shift);
      _shifts.sort((a, b) => b.fecha.compareTo(a.fecha));
    });

    _codigoController.clear();
    _horasController.clear();
    setState(() {
      _selectedType = ShiftType.normal;
      _esFestivo = false;
    });

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Turno agregado exitosamente'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _deleteShift(String id) async {
    await StorageService().deleteShift(id);
    setState(() => _shifts.removeWhere((s) => s.id == id));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Turno eliminado'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  // ================== MODAL MEJORADO ==================

  void _showAddShiftDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 24,
              right: 24,
              top: 24,
            ),
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // HEADER
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.add_circle_outline,
                            color: Colors.blue,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Text(
                          'Agregar Turno',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // FECHA
                    InkWell(
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate,
                          firstDate: DateTime(2024),
                          lastDate: DateTime(2026),
                        );
                        if (date != null) {
                          setState(() => _selectedDate = date);
                          setModalState(() {});
                        }
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Fecha',
                          prefixIcon: Icon(Icons.calendar_today),
                          border: OutlineInputBorder(),
                        ),
                        child: Text(
                          '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // CÓDIGO
                    TextFormField(
                      controller: _codigoController,
                      decoration: const InputDecoration(
                        labelText: 'Código de Turno',
                        prefixIcon: Icon(Icons.qr_code),
                        hintText: 'Ej: 12H, N12, EX',
                        border: OutlineInputBorder(),
                      ),
                      textCapitalization: TextCapitalization.characters,
                      validator: (value) => value == null || value.isEmpty
                          ? 'Ingresa el código del turno'
                          : null,
                    ),
                    const SizedBox(height: 16),

                    // HORAS
                    TextFormField(
                      controller: _horasController,
                      decoration: const InputDecoration(
                        labelText: 'Horas',
                        prefixIcon: Icon(Icons.access_time),
                        hintText: '8',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        final horas = double.tryParse(value ?? '');
                        if (horas == null) return 'Número inválido';
                        if (horas <= 0 || horas > 24) {
                          return 'Las horas deben estar entre 1 y 24';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // TIPO DE TURNO
                    DropdownButtonFormField<ShiftType>(
                      value: _selectedType,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Tipo de Turno',
                        prefixIcon: Icon(Icons.category),
                        border: OutlineInputBorder(),
                      ),
                      items: ShiftType.values.map((type) {
                        return DropdownMenuItem(
                          value: type,
                          child: Row(
                            children: [
                              Icon(
                                _getTypeIcon(type),
                                color: _getTypeColor(type),
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(_getTypeLabel(type)),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() => _selectedType = value!);
                        setModalState(() => _selectedType = value!);
                      },
                    ),
                    const SizedBox(height: 16),

                    // FESTIVO
                    CheckboxListTile(
                      value: _esFestivo,
                      onChanged: (value) {
                        setState(() => _esFestivo = value!);
                        setModalState(() => _esFestivo = value!);
                      },
                      title: const Text('Día festivo'),
                      subtitle: const Text('Domingo o festivo'),
                      controlAffinity: ListTileControlAffinity.leading,
                    ),

                    const SizedBox(height: 24),

                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancelar'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _addShift,
                            child: const Text('Agregar'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ================== HELPERS ==================

  String _getTypeLabel(ShiftType type) {
    switch (type) {
      case ShiftType.normal:
        return 'Normal';
      case ShiftType.nocturno:
        return 'Nocturno';
      case ShiftType.dominical:
        return 'Dominical / Festivo';
      case ShiftType.extra:
        return 'Hora Extra';
    }
  }

  Color _getTypeColor(ShiftType type) {
    switch (type) {
      case ShiftType.normal:
        return Colors.blue;
      case ShiftType.nocturno:
        return Colors.indigo;
      case ShiftType.dominical:
        return Colors.orange;
      case ShiftType.extra:
        return Colors.purple;
    }
  }

  IconData _getTypeIcon(ShiftType type) {
    switch (type) {
      case ShiftType.normal:
        return Icons.wb_sunny;
      case ShiftType.nocturno:
        return Icons.nights_stay;
      case ShiftType.dominical:
        return Icons.celebration;
      case ShiftType.extra:
        return Icons.timer;
    }
  }

  // ================== UI ==================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // TARJETAS DE ESTADÍSTICAS
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.calendar_today,
                    value: _totalTurnos.toString(),
                    label: 'Turnos',
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    icon: Icons.access_time,
                    value: '${_totalHoras.toStringAsFixed(0)}h',
                    label: 'Total Horas',
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    icon: Icons.event,
                    value: _horasEstaSemana.toStringAsFixed(0),
                    label: 'Esta Semana',
                    color: Colors.orange,
                  ),
                ),
              ],
            ),
          ),

          // LISTA
          Expanded(
            child: _shifts.isEmpty
                ? const Center(child: Text('No hay turnos registrados'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _shifts.length,
                    itemBuilder: (context, index) {
                      final shift = _shifts[index];
                      return Card(
                        child: ListTile(
                          title: Text(shift.codigo),
                          subtitle: Text(
                            '${shift.fecha.day}/${shift.fecha.month}/${shift.fecha.year} - ${shift.horas}h',
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _deleteShift(shift.id),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),

      // ================== FLOATING BUTTONS ==================
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (_shifts.isNotEmpty)
            FloatingActionButton(
              heroTag: 'export',
              backgroundColor: Colors.orange,
              onPressed: () async {
                await PDFService().generateShiftHistoryPDF(
                  user: widget.user,
                  shifts: _shifts,
                );
              },
              child: const Icon(Icons.picture_as_pdf),
            ),
          const SizedBox(height: 16),
          FloatingActionButton.extended(
            heroTag: 'add',
            onPressed: _showAddShiftDialog,
            icon: const Icon(Icons.add),
            label: const Text('Agregar Turno'),
          ),
        ],
      ),
    );
  }
}

// ================== CARD ESTADÍSTICA ==================

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _StatCard({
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
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(label),
        ],
      ),
    );
  }
}