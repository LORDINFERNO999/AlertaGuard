import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../data/models/user.dart';
import '../data/models/health_risk.dart';
import '../providers/theme_provider.dart';
import 'shift_screen.dart';
import 'pay_calculator_screen.dart';
import 'prestaciones_screen.dart';
import 'health_screen.dart';
import 'profile_screen.dart';
import 'statistics_screen.dart';
import 'calendar_screen.dart';
import 'comparison_screen.dart';

// ================== FORMATO MONEDA COLOMBIANA ==================
String formatCurrency(double value) {
  final formatter = NumberFormat.currency(
    locale: 'es_CO',
    symbol: '\$',
    decimalDigits: 0,
  );
  return formatter.format(value);
}

// ================== DASHBOARD ==================
class DashboardScreen extends StatefulWidget {
  final User user;
  final VoidCallback onLogout;
  final ThemeProvider themeProvider;

  const DashboardScreen({
    super.key,
    required this.user,
    required this.onLogout,
    required this.themeProvider,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  // Datos de ejemplo
  final double _horasSemanales = 48;
  final RiskLevel _nivelRiesgo = RiskLevel.moderado;
  final double _estimatedPay = 850000;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      _HomeView(
        user: widget.user,
        horasSemanales: _horasSemanales,
        nivelRiesgo: _nivelRiesgo,
        estimatedPay: _estimatedPay,
      ),
      ShiftScreen(user: widget.user),
      PayCalculatorScreen(user: widget.user),
      PrestacionesScreen(user: widget.user),
      HealthScreen(user: widget.user),
    ];
  }

  Future<bool> _onWillPop() async {
    if (_currentIndex != 0) {
      setState(() {
        _currentIndex = 0;
      });
      return false;
    } else {
      final shouldPop = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('¿Salir de AlertaGuard?'),
          content: const Text('¿Deseas cerrar la aplicación?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Salir'),
            ),
          ],
        ),
      );
      return shouldPop ?? false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          final shouldPop = await _onWillPop();
          if (shouldPop && context.mounted) {
            SystemNavigator.pop();
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2563EB), Color(0xFF1E40AF)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.shield, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              const Text('AlertaGuard'),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () {
                // TODO: Mostrar notificaciones
              },
            ),
            IconButton(
              icon: const Icon(Icons.person_outline),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProfileScreen(
                      user: widget.user,
                      onLogout: widget.onLogout,
                      themeProvider: widget.themeProvider,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        body: _screens[_currentIndex],
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: const Color(0xFF2563EB),
          unselectedItemColor: Colors.grey,
          onTap: (index) => setState(() => _currentIndex = index),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Inicio',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today_outlined),
              activeIcon: Icon(Icons.calendar_today),
              label: 'Turnos',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.attach_money_outlined),
              activeIcon: Icon(Icons.attach_money),
              label: 'Pagos',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.trending_up_outlined),
              activeIcon: Icon(Icons.trending_up),
              label: 'Prestaciones',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite_outline),
              activeIcon: Icon(Icons.favorite),
              label: 'Salud',
            ),
          ],
        ),
      ),
    );
  }
}

// ================== HOME VIEW ==================
class _HomeView extends StatelessWidget {
  final User user;
  final double horasSemanales;
  final RiskLevel nivelRiesgo;
  final double estimatedPay;

  const _HomeView({
    required this.user,
    required this.horasSemanales,
    required this.nivelRiesgo,
    required this.estimatedPay,
  });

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

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // ================== HEADER ==================
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF2563EB), Color(0xFF1E40AF)],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.blue.withOpacity(0.3),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              'Bienvenido, ${user.nombre}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              user.empresa,
              style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 16),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Salario Base',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          formatCurrency(user.salarioBase),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Esta Semana',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${horasSemanales.toStringAsFixed(0)}h',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ]),
        ),

        const SizedBox(height: 20),

        // ================== RIESGO ==================
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: _getRiskColor(nivelRiesgo).withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _getRiskColor(nivelRiesgo).withOpacity(0.3),
              width: 2,
            ),
          ),
          child: Row(children: [
            Text(_getRiskEmoji(nivelRiesgo), style: const TextStyle(fontSize: 32)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text(
                  'Estado de Salud Laboral',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Text(
                  _getRiskLabel(nivelRiesgo),
                  style: TextStyle(
                    color: _getRiskColor(nivelRiesgo),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ]),
            ),
          ]),
        ),

        const SizedBox(height: 20),

        // ================== ACCESOS RÁPIDOS ==================
        Text('Accesos Rápidos', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),

        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.1,
          children: [
            _QuickAccessCard(
              icon: Icons.calendar_today,
              title: 'Turnos',
              subtitle: 'Gestionar',
              color: Colors.blue,
              onTap: () {
                final dashboardState = context.findAncestorStateOfType<_DashboardScreenState>();
                dashboardState?.setState(() {
                  dashboardState._currentIndex = 1;
                });
              },
            ),
            _QuickAccessCard(
              icon: Icons.calendar_month,
              title: 'Calendario',
              subtitle: 'Vista mensual',
              color: Colors.teal,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CalendarScreen(user: user),
                  ),
                );
              },
            ),
            _QuickAccessCard(
              icon: Icons.attach_money,
              title: 'Calcular Pago',
              subtitle: 'Ver estimación',
              color: Colors.green,
              onTap: () {
                final dashboardState = context.findAncestorStateOfType<_DashboardScreenState>();
                dashboardState?.setState(() {
                  dashboardState._currentIndex = 2;
                });
              },
            ),
            _QuickAccessCard(
              icon: Icons.compare_arrows,
              title: 'Comparaciones',
              subtitle: 'Ver historial',
              color: Colors.orange,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ComparisonScreen(user: user),
                  ),
                );
              },
            ),
            _QuickAccessCard(
              icon: Icons.trending_up,
              title: 'Prestaciones',
              subtitle: 'Vacaciones, prima',
              color: Colors.purple,
              onTap: () {
                final dashboardState = context.findAncestorStateOfType<_DashboardScreenState>();
                dashboardState?.setState(() {
                  dashboardState._currentIndex = 3;
                });
              },
            ),
            _QuickAccessCard(
              icon: Icons.bar_chart,
              title: 'Estadísticas',
              subtitle: 'Ver gráficos',
              color: Colors.indigo,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => StatisticsScreen(user: user),
                  ),
                );
              },
            ),
          ],
        ),

        const SizedBox(height: 20),

        // ================== ALERTAS ==================
        Text('Alertas Recientes', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        _AlertCard(
          icon: Icons.info_outline,
          title: 'Pago quincenal próximo',
          subtitle: 'Estimado: ${formatCurrency(estimatedPay)}',
          color: Colors.blue,
        ),
        const SizedBox(height: 8),
        if (nivelRiesgo != RiskLevel.bajo)
          _AlertCard(
            icon: Icons.warning_amber_outlined,
            title: 'Carga de trabajo elevada',
            subtitle: 'Has trabajado ${horasSemanales.toStringAsFixed(0)} horas esta semana',
            color: Colors.orange,
          ),
      ]),
    );
  }
}

// ================== COMPONENTES ==================
class _QuickAccessCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _QuickAccessCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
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
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  const _AlertCard({
    required this.icon,
    required this.title,
    required this.subtitle,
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
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}