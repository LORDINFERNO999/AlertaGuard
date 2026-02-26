import 'package:flutter/material.dart';
import '../data/models/user.dart';
import '../providers/theme_provider.dart';
import '../services/storage_service.dart';

class ProfileScreen extends StatefulWidget {
  final User user;
  final VoidCallback onLogout;
  final ThemeProvider themeProvider;

  const ProfileScreen({
    super.key,
    required this.user,
    required this.onLogout,
    required this.themeProvider,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _notificacionesPush = true;
  bool _notificacionesEmail = false;
  bool _alertasRiesgo = true;
  bool _alertasPago = true;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    _notificacionesPush = await StorageService().getNotificationsEnabled();
    setState(() {});
  }

  void _showEditDialog(String field, String currentValue) {
    final controller = TextEditingController(text: currentValue);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Editar $field'),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: field,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              // TODO: Guardar cambios
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Cambios guardados')),
              );
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Estás seguro de que deseas cerrar sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
              widget.onLogout();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Cerrar Sesión'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.themeProvider.isDarkMode;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Perfil'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header con foto de perfil
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2563EB), Color(0xFF1E40AF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 4),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.person,
                      size: 50,
                      color: Color(0xFF2563EB),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.user.nombre,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.user.email,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),

            // Información Personal
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Información Personal',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Column(
                      children: [
                        _ProfileItem(
                          icon: Icons.business,
                          label: 'Empresa',
                          value: widget.user.empresa,
                          onTap: () => _showEditDialog('Empresa', widget.user.empresa),
                        ),
                        const Divider(height: 1),
                        _ProfileItem(
                          icon: Icons.attach_money,
                          label: 'Salario Base',
                          value: '\$${widget.user.salarioBase.toStringAsFixed(0)}',
                          onTap: () => _showEditDialog(
                              'Salario Base', widget.user.salarioBase.toString()),
                        ),
                        const Divider(height: 1),
                        _ProfileItem(
                          icon: Icons.description,
                          label: 'Tipo de Contrato',
                          value: widget.user.tipoContrato,
                          onTap: () => _showEditDialog(
                              'Tipo de Contrato', widget.user.tipoContrato),
                        ),
                        const Divider(height: 1),
                        _ProfileItem(
                          icon: Icons.calendar_today,
                          label: 'Fecha de Ingreso',
                          value:
                              '${widget.user.fechaIngreso.day}/${widget.user.fechaIngreso.month}/${widget.user.fechaIngreso.year}',
                          onTap: null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Apariencia
                  Text(
                    'Apariencia',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Column(
                      children: [
                        SwitchListTile(
                          secondary: Icon(
                            isDark ? Icons.dark_mode : Icons.light_mode,
                            color: isDark ? Colors.amber : Colors.blue,
                          ),
                          title: const Text('Modo Oscuro'),
                          subtitle: Text(
                            isDark
                                ? 'Tema oscuro activado'
                                : 'Tema claro activado',
                          ),
                          value: isDark,
                          onChanged: (value) {
                            widget.themeProvider.toggleTheme();
                            
                            // Mostrar feedback
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  value
                                      ? '🌙 Modo oscuro activado'
                                      : '☀️ Modo claro activado',
                                ),
                                duration: const Duration(seconds: 1),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          activeColor: Colors.amber,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Configuración de Notificaciones
                  Text(
                    'Notificaciones',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Column(
                      children: [
                        SwitchListTile(
                          secondary: const Icon(Icons.notifications_active),
                          title: const Text('Notificaciones Push'),
                          subtitle: const Text('Recibir alertas en tiempo real'),
                          value: _notificacionesPush,
                          onChanged: (value) async {
                            await StorageService().setNotificationsEnabled(value);
                            setState(() {
                              _notificacionesPush = value;
                            });
                          },
                        ),
                        const Divider(height: 1),
                        SwitchListTile(
                          secondary: const Icon(Icons.email),
                          title: const Text('Notificaciones por Email'),
                          subtitle: const Text('Recibir resúmenes por correo'),
                          value: _notificacionesEmail,
                          onChanged: (value) {
                            setState(() {
                              _notificacionesEmail = value;
                            });
                          },
                        ),
                        const Divider(height: 1),
                        SwitchListTile(
                          secondary: const Icon(Icons.warning_amber),
                          title: const Text('Alertas de Riesgo'),
                          subtitle: const Text('Avisos de salud ocupacional'),
                          value: _alertasRiesgo,
                          onChanged: (value) {
                            setState(() {
                              _alertasRiesgo = value;
                            });
                          },
                        ),
                        const Divider(height: 1),
                        SwitchListTile(
                          secondary: const Icon(Icons.payment),
                          title: const Text('Alertas de Pago'),
                          subtitle: const Text('Notificaciones de diferencias'),
                          value: _alertasPago,
                          onChanged: (value) {
                            setState(() {
                              _alertasPago = value;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Opciones Generales
                  Text(
                    'General',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.help_outline),
                          title: const Text('Ayuda y Soporte'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Ayuda y Soporte'),
                                content: const Text(
                                  'Para soporte técnico, contacta a:\n\n'
                                  '📧 soporte@alertaguard.com\n'
                                  '📱 WhatsApp: +57 300 123 4567\n\n'
                                  'Horario: Lun-Vie 8am-6pm',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Cerrar'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.info_outline),
                          title: const Text('Acerca de'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('AlertaGuard'),
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 80,
                                      height: 80,
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [
                                            Color(0xFF2563EB),
                                            Color(0xFF1E40AF)
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: const Icon(
                                        Icons.shield,
                                        color: Colors.white,
                                        size: 40,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    const Text(
                                      'Control Laboral Inteligente',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      'Versión 1.0.0',
                                      style: TextStyle(
                                        color: Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      'Sistema de gestión laboral para guardias de seguridad',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Cerrar'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.privacy_tip_outlined),
                          title: const Text('Privacidad'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Política de Privacidad'),
                                content: const SingleChildScrollView(
                                  child: Text(
                                    'Tu información es confidencial y se utiliza '
                                    'únicamente para los cálculos laborales.\n\n'
                                    'No compartimos tus datos con terceros sin '
                                    'tu consentimiento explícito.\n\n'
                                    'Todos los datos están cifrados y protegidos '
                                    'según la ley de protección de datos.',
                                  ),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Cerrar'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Botón de Cerrar Sesión
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _confirmLogout,
                      icon: const Icon(Icons.logout),
                      label: const Text('Cerrar Sesión'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Versión
                  Center(
                    child: Text(
                      'AlertaGuard v1.0.0',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  const _ProfileItem({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey.shade700),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          color: Colors.grey.shade600,
        ),
      ),
      subtitle: Text(
        value,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
      trailing: onTap != null
          ? const Icon(Icons.edit_outlined, size: 20)
          : null,
      onTap: onTap,
    );
  }
}