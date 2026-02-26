class PayResult {
  final String id;
  final String userId;
  final DateTime periodo;
  final double horasNormales;
  final double horasExtra;
  final double horasNocturnas;
  final double horasDominicales;
  final double totalDevengado;
  final double auxilioTransporte;
  final double deduccionSalud;
  final double deduccionPension;
  final double totalNeto;
  final double? pagoReal;
  final double? diferencia;
  final List<PayDetail> detalles;

  PayResult({
    required this.id,
    required this.userId,
    required this.periodo,
    required this.horasNormales,
    required this.horasExtra,
    required this.horasNocturnas,
    required this.horasDominicales,
    required this.totalDevengado,
    this.auxilioTransporte = 0,
    this.deduccionSalud = 0,
    this.deduccionPension = 0,
    required this.totalNeto,
    this.pagoReal,
    this.diferencia,
    required this.detalles,
  });

  factory PayResult.fromJson(Map<String, dynamic> json) {
    return PayResult(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      periodo: DateTime.parse(json['periodo']),
      horasNormales: (json['horasNormales'] ?? 0).toDouble(),
      horasExtra: (json['horasExtra'] ?? 0).toDouble(),
      horasNocturnas: (json['horasNocturnas'] ?? 0).toDouble(),
      horasDominicales: (json['horasDominicales'] ?? 0).toDouble(),
      totalDevengado: (json['totalDevengado'] ?? 0).toDouble(),
      auxilioTransporte: (json['auxilioTransporte'] ?? 0).toDouble(),
      deduccionSalud: (json['deduccionSalud'] ?? 0).toDouble(),
      deduccionPension: (json['deduccionPension'] ?? 0).toDouble(),
      totalNeto: (json['totalNeto'] ?? 0).toDouble(),
      pagoReal: json['pagoReal']?.toDouble(),
      diferencia: json['diferencia']?.toDouble(),
      detalles: (json['detalles'] as List<dynamic>?)
              ?.map((e) => PayDetail.fromJson(e))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'periodo': periodo.toIso8601String(),
      'horasNormales': horasNormales,
      'horasExtra': horasExtra,
      'horasNocturnas': horasNocturnas,
      'horasDominicales': horasDominicales,
      'totalDevengado': totalDevengado,
      'auxilioTransporte': auxilioTransporte,
      'deduccionSalud': deduccionSalud,
      'deduccionPension': deduccionPension,
      'totalNeto': totalNeto,
      'pagoReal': pagoReal,
      'diferencia': diferencia,
      'detalles': detalles.map((e) => e.toJson()).toList(),
    };
  }

  bool get tieneDiferencia => diferencia != null && diferencia! != 0;
  
  double get totalDeducciones => deduccionSalud + deduccionPension;
  
  bool get recibeAuxilioTransporte => auxilioTransporte > 0;
}

class PayDetail {
  final String concepto;
  final double horas;
  final double tarifa;
  final double total;

  PayDetail({
    required this.concepto,
    required this.horas,
    required this.tarifa,
    required this.total,
  });

  factory PayDetail.fromJson(Map<String, dynamic> json) {
    return PayDetail(
      concepto: json['concepto'] ?? '',
      horas: (json['horas'] ?? 0).toDouble(),
      tarifa: (json['tarifa'] ?? 0).toDouble(),
      total: (json['total'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'concepto': concepto,
      'horas': horas,
      'tarifa': tarifa,
      'total': total,
    };
  }
  
  bool get esDeduccion => total < 0;
  bool get esAuxilio => horas == 0 && tarifa == 0 && total > 0;
}