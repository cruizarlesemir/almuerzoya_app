import 'package:flutter/material.dart';
import '../models/almuerzo.dart';
import '../services/almuerzo_service.dart';

class AlmuerzoFormScreen extends StatefulWidget {
  final Almuerzo? almuerzo;

  const AlmuerzoFormScreen({super.key, this.almuerzo});

  @override
  State<AlmuerzoFormScreen> createState() => _AlmuerzoFormScreenState();
}

class _AlmuerzoFormScreenState extends State<AlmuerzoFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _clienteController;
  late TextEditingController _platoController;
  late TextEditingController _cantidadController;
  late TextEditingController _precioController;

  bool _entregado = false;
  bool _isSaving = false;

  bool get isEditing => widget.almuerzo != null;

  @override
  void initState() {
    super.initState();
    final a = widget.almuerzo;
    _clienteController = TextEditingController(text: a?.cliente ?? '');
    _platoController = TextEditingController(text: a?.plato ?? '');
    _cantidadController = TextEditingController(text: a != null ? a.cantidad.toString() : '1');
    _precioController = TextEditingController(text: a != null ? a.precio.toStringAsFixed(2) : '');
    _entregado = a?.entregado ?? false;
  }

  @override
  void dispose() {
    _clienteController.dispose();
    _platoController.dispose();
    _cantidadController.dispose();
    _precioController.dispose();
    super.dispose();
  }

  double get _calculatedTotal {
    final qty = int.tryParse(_cantidadController.text) ?? 0;
    final price = double.tryParse(_precioController.text.replaceAll(',', '.')) ?? 0.0;
    return qty * price;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final cliente = _clienteController.text.trim();
    final plato = _platoController.text.trim();
    final cantidad = int.parse(_cantidadController.text.trim());
    final precio = double.parse(_precioController.text.trim().replaceAll(',', '.'));

    try {
      if (isEditing) {
        final updated = widget.almuerzo!.copyWith(
          cliente: cliente,
          plato: plato,
          cantidad: cantidad,
          precio: precio,
          entregado: _entregado,
        );
        await AlmuerzoService.updateAlmuerzo(updated);
      } else {
        await AlmuerzoService.createAlmuerzo(
          cliente: cliente,
          plato: plato,
          cantidad: cantidad,
          precio: precio,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isEditing ? 'Pedido actualizado con éxito' : 'Pedido registrado con éxito'),
            backgroundColor: Colors.green[700],
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString().replaceFirst('Exception: ', '')}'),
            backgroundColor: Colors.red[700],
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Pedido #${widget.almuerzo!.id}' : 'Nuevo Pedido'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _clienteController,
                    decoration: InputDecoration(
                      labelText: 'Nombre del Cliente',
                      prefixIcon: const Icon(Icons.person),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) return 'El cliente es obligatorio';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _platoController,
                    decoration: InputDecoration(
                      labelText: 'Plato',
                      hintText: 'Ej. Arroz con pato, Seco de cabrito',
                      prefixIcon: const Icon(Icons.restaurant),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) return 'El plato es obligatorio';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _cantidadController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Cantidad',
                            prefixIcon: const Icon(Icons.numbers),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onChanged: (_) => setState(() {}),
                          validator: (val) {
                            final n = int.tryParse(val ?? '');
                            if (n == null || n <= 0) return 'Mayor a 0';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _precioController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(
                            labelText: 'Precio Unitario (S/.)',
                            prefixIcon: const Icon(Icons.attach_money),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onChanged: (_) => setState(() {}),
                          validator: (val) {
                            final p = double.tryParse((val ?? '').replaceAll(',', '.'));
                            if (p == null || p <= 0) return 'Mayor a 0';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Tarjeta con el total calculado en tiempo real
                  Card(
                    color: theme.colorScheme.surfaceVariant,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total Calculado:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          Text(
                            'S/. ${_calculatedTotal.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  if (isEditing) ...[
                    SwitchListTile(
                      title: const Text('¿Pedido entregado?'),
                      value: _entregado,
                      onChanged: (val) => setState(() => _entregado = val),
                      secondary: Icon(
                        _entregado ? Icons.check_circle : Icons.pending_actions,
                        color: _entregado ? Colors.green : Colors.orange,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: _isSaving ? null : _save,
                    icon: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : const Icon(Icons.save),
                    label: Text(
                      _isSaving ? 'Guardando...' : (isEditing ? 'Actualizar Pedido' : 'Registrar Pedido'),
                      style: const TextStyle(fontSize: 16),
                    ),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
