class User {
  final String id;
  final String nombre;
  final String email;
  final String empresa;
  final double salarioBase;
  final String tipoContrato;
  final DateTime fechaIngreso;

  User({
    required this.id,
    required this.nombre,
    required this.email,
    required this.empresa,
    required this.salarioBase,
    required this.tipoContrato,
    required this.fechaIngreso,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      nombre: json['nombre'] ?? '',
      email: json['email'] ?? '',
      empresa: json['empresa'] ?? '',
      salarioBase: (json['salarioBase'] ?? 0).toDouble(),
      tipoContrato: json['tipoContrato'] ?? 'indefinido',
      fechaIngreso: json['fechaIngreso'] != null
          ? DateTime.parse(json['fechaIngreso'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'email': email,
      'empresa': empresa,
      'salarioBase': salarioBase,
      'tipoContrato': tipoContrato,
      'fechaIngreso': fechaIngreso.toIso8601String(),
    };
  }

  User copyWith({
    String? id,
    String? nombre,
    String? email,
    String? empresa,
    double? salarioBase,
    String? tipoContrato,
    DateTime? fechaIngreso,
  }) {
    return User(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      email: email ?? this.email,
      empresa: empresa ?? this.empresa,
      salarioBase: salarioBase ?? this.salarioBase,
      tipoContrato: tipoContrato ?? this.tipoContrato,
      fechaIngreso: fechaIngreso ?? this.fechaIngreso,
    );
  }
}