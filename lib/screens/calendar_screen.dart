import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../data/models/user.dart';
import '../data/models/shift.dart';
import '../services/storage_service.dart';

class CalendarScreen extends StatefulWidget {
  final User user;

  const CalendarScreen({super.key, required this.user});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  List<Shift> _allShifts = [];
  Map<DateTime, List<Shift>> _eventsByDay = {};
  ShiftType? _filterType;

  final formatDate = DateFormat('dd/MM/yyyy');
  final formatMonth = DateFormat('MMMM yyyy', 'es_ES');

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _loadShifts();
  }

  Future<void> _loadShifts() async {
    final shiftsData = await StorageService().getShifts();
    final shifts = shiftsData
        .map((e) => Shift.fromJson(e))
        .where((s) => s.userId == widget.user.id)
        .toList();

    setState(() {
      _allShifts = shifts;
      _eventsByDay = _groupShiftsByDay(shifts);
    });
  }

  Map<DateTime, List<Shift>> _groupShiftsByDay(List<Shift> shifts) {
    final Map<DateTime, List<Shift>> events = {};
    
    for (final shift in shifts) {
      final day = DateTime(shift.fecha.year, shift.fecha.month, shift.fecha.day);
      
      if (events[day] == null) {
        events[day] = [];
      }
      events[day]!.add(shift);
    }
    
    return events;
  }

  List<Shift> _getEventsForDay(DateTime day) {
    final normalizedDay = DateTime(day.year, day.month, day.day);
    final shifts = _eventsByDay[normalizedDay] ?? [];
    
    if (_filterType != null) {
      return shifts.where((s) => s.tipo == _filterType).toList();
    }
    
    return shifts;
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

  // Estadísticas del mes
  Map<String, dynamic> _getMonthStats() {
    final monthStart = DateTime(_focusedDay.year, _focusedDay.month, 1);
    final monthEnd = DateTime(_focusedDay.year, _focusedDay.month + 1, 0);

    final monthShifts = _allShifts.where((s) {
      return s.fecha.isAfter(monthStart.subtract(const Duration(days: 1))) &&
          s.fecha.isBefore(monthEnd.add(const Duration(days: 1)));
    }).toList();

    final totalHours = monthShifts.fold(0.0, (sum, s) => sum + s.horas);
    final totalShifts = monthShifts.length;
    final normalShifts = monthShifts.where((s) => s.tipo == ShiftType.normal).length;
    final nightShifts = monthShifts.where((s) => s.tipo == ShiftType.nocturno).length;
    final sundayShifts = monthShifts.where((s) => s.tipo == ShiftType.dominical).length;
    final extraShifts = monthShifts.where((s) => s.tipo == ShiftType.extra).length;

    return {
      'totalHours': totalHours,
      'totalShifts': totalShifts,
      'normalShifts': normalShifts,
      'nightShifts': nightShifts,
      'sundayShifts': sundayShifts,
      'extraShifts': extraShifts,
    };
  }

  @override
  Widget build(BuildContext context) {
    final stats = _getMonthStats();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendario de Turnos'),
        centerTitle: true,
        actions: [
          PopupMenuButton(
            icon: const Icon(Icons.filter_list),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: null,
                child: Text('Todos los turnos'),
              ),
              const PopupMenuItem(
                value: ShiftType.normal,
                child: Row(
                  children: [
                    Icon(Icons.wb_sunny, color: Colors.blue, size: 20),
                    SizedBox(width: 8),
                    Text('Normal'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: ShiftType.nocturno,
                child: Row(
                  children: [
                    Icon(Icons.nights_stay, color: Colors.indigo, size: 20),
                    SizedBox(width: 8),
                    Text('Nocturno'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: ShiftType.dominical,
                child: Row(
                  children: [
                    Icon(Icons.celebration, color: Colors.orange, size: 20),
                    SizedBox(width: 8),
                    Text('Dominical'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: ShiftType.extra,
                child: Row(
                  children: [
                    Icon(Icons.timer, color: Colors.purple, size: 20),
                    SizedBox(width: 8),
                    Text('Hora Extra'),
                  ],
                ),
              ),
            ],
            onSelected: (value) {
              setState(() {
                _filterType = value;
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Estadísticas del mes
          Container(
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).primaryColor.withOpacity(0.1),
            child: Column(
              children: [
                Text(
                  formatMonth.format(_focusedDay).toUpperCase(),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _StatChip(
                      icon: Icons.calendar_today,
                      value: stats['totalShifts'].toString(),
                      label: 'Turnos',
                      color: Colors.blue,
                    ),
                    _StatChip(
                      icon: Icons.access_time,
                      value: '${stats['totalHours'].toStringAsFixed(0)}h',
                      label: 'Horas',
                      color: Colors.green,
                    ),
                    _StatChip(
                      icon: Icons.nights_stay,
                      value: stats['nightShifts'].toString(),
                      label: 'Nocturnos',
                      color: Colors.indigo,
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Calendario
          TableCalendar(
            firstDay: DateTime.utc(2024, 1, 1),
            lastDay: DateTime.utc(2026, 12, 31),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            calendarFormat: _calendarFormat,
            eventLoader: _getEventsForDay,
            locale: 'es_ES',
            startingDayOfWeek: StartingDayOfWeek.monday,
            calendarStyle: CalendarStyle(
              markersMaxCount: 3,
              markerDecoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                shape: BoxShape.circle,
              ),
              todayDecoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              selectedDecoration: const BoxDecoration(
                color: Colors.blue,
                shape: BoxShape.circle,
              ),
              weekendTextStyle: const TextStyle(color: Colors.red),
            ),
            headerStyle: const HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
              titleTextStyle: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
            onFormatChanged: (format) {
              setState(() {
                _calendarFormat = format;
              });
            },
            onPageChanged: (focusedDay) {
              _focusedDay = focusedDay;
            },
            calendarBuilders: CalendarBuilders(
              markerBuilder: (context, date, events) {
                if (events.isEmpty) return null;

                final shifts = events.cast<Shift>();
                final uniqueTypes = shifts.map((s) => s.tipo).toSet().toList();

                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: uniqueTypes.take(3).map((type) {
                    return Container(
                      width: 6,
                      height: 6,
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      decoration: BoxDecoration(
                        color: _getTypeColor(type),
                        shape: BoxShape.circle,
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),

          const Divider(height: 1),

          // Lista de turnos del día seleccionado
          Expanded(
            child: _selectedDay == null
                ? const Center(child: Text('Selecciona un día'))
                : _buildDayShiftsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildDayShiftsList() {
    final shifts = _getEventsForDay(_selectedDay!);

    if (shifts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_busy, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              'No hay turnos este día',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      );
    }

    final totalHours = shifts.fold(0.0, (sum, s) => sum + s.horas);

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.grey.shade100,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                formatDate.format(_selectedDay!),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${shifts.length} turnos • ${totalHours.toStringAsFixed(0)}h',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: shifts.length,
            itemBuilder: (context, index) {
              final shift = shifts[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _getTypeColor(shift.tipo).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      _getTypeIcon(shift.tipo),
                      color: _getTypeColor(shift.tipo),
                      size: 24,
                    ),
                  ),
                  title: Text(
                    shift.codigo,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text('${shift.horas} horas'),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _getTypeColor(shift.tipo).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              shift.tipoLabel,
                              style: TextStyle(
                                fontSize: 11,
                                color: _getTypeColor(shift.tipo),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (shift.esFestivo) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.red.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'Festivo',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.red,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                  trailing: Icon(
                    Icons.chevron_right,
                    color: Colors.grey.shade400,
                  ),
                  onTap: () => _showShiftDetails(shift),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _showShiftDetails(Shift shift) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _getTypeColor(shift.tipo).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    _getTypeIcon(shift.tipo),
                    color: _getTypeColor(shift.tipo),
                    size: 32,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        shift.codigo,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        shift.tipoLabel,
                        style: TextStyle(
                          fontSize: 14,
                          color: _getTypeColor(shift.tipo),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _DetailRow('Fecha:', formatDate.format(shift.fecha)),
            _DetailRow('Horas:', '${shift.horas} horas'),
            _DetailRow('Tipo:', shift.tipoLabel),
            if (shift.esFestivo) _DetailRow('Festivo:', 'Sí', color: Colors.red),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cerrar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _StatChip({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;

  const _DetailRow(this.label, this.value, {this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade700,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: color ?? Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}