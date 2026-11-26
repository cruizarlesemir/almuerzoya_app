class Almuerzo {
  final int? id;
  final String cliente;
  final String plato;
  final int cantidad;
  final double precio;
  final double? total;
  final String? fechaPedido;
  final bool entregado;

  Almuerzo({
    this.id,
    required this.cliente,
    required this.plato,
    required this.cantidad,
    required this.precio,
    this.total,
    this.fechaPedido,
    this.entregado = false,
  });

  // Cálculo de total en caso de que no venga o localmente
  double get totalCalculado => total ?? (cantidad * precio);

  factory Almuerzo.fromJson(Map<String, dynamic> json) {
    return Almuerzo(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? ''),
      cliente: json['cliente']?.toString() ?? '',
      plato: json['plato']?.toString() ?? '',
      cantidad: (json['cantidad'] is num) ? (json['cantidad'] as num).toInt() : int.tryParse(json['cantidad']?.toString() ?? '1') ?? 1,
      precio: (json['precio'] is num) ? (json['precio'] as num).toDouble() : double.tryParse(json['precio']?.toString() ?? '0') ?? 0.0,
      total: (json['total'] is num) ? (json['total'] as num).toDouble() : double.tryParse(json['total']?.toString() ?? ''),
      fechaPedido: json['fechaPedido']?.toString() ?? json['fecha_pedido']?.toString(),
      entregado: json['entregado'] == true || json['entregado']?.toString().toLowerCase() == 'true',
    );
  }

  Map<String, dynamic> toJson({bool includeEntregado = false}) {
    final map = <String, dynamic>{
      'cliente': cliente,
      'plato': plato,
      'cantidad': cantidad,
      'precio': precio,
    };
    if (includeEntregado) {
      map['entregado'] = entregado;
    }
    return map;
  }

  Almuerzo copyWith({
    int? id,
    String? cliente,
    String? plato,
    int? cantidad,
    double? precio,
    double? total,
    String? fechaPedido,
    bool? entregado,
  }) {
    return Almuerzo(
      id: id ?? this.id,
      cliente: cliente ?? this.cliente,
      plato: plato ?? this.plato,
      cantidad: cantidad ?? this.cantidad,
      precio: precio ?? this.precio,
      total: total ?? this.total,
      fechaPedido: fechaPedido ?? this.fechaPedido,
      entregado: entregado ?? this.entregado,
    );
  }
}
