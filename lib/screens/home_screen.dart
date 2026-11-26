import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/almuerzo.dart';
import '../models/auth_user.dart';
import '../services/almuerzo_service.dart';
import '../services/auth_service.dart';
import 'almuerzo_form_screen.dart';

class HomeScreen extends StatefulWidget {
  final AuthUser user;
  final VoidCallback onLogout;

  const HomeScreen({super.key, required this.user, required this.onLogout});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Almuerzo> _allAlmuerzos = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() => setState(() {}));
    _loadAlmuerzos();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadAlmuerzos() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final list = await AlmuerzoService.getAlmuerzos();
      if (mounted) {
        setState(() {
          _allAlmuerzos = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
        });
      }
    }
  }

  Future<void> _toggleEntregado(Almuerzo almuerzo) async {
    final updated = almuerzo.copyWith(entregado: !almuerzo.entregado);
    try {
      await AlmuerzoService.updateAlmuerzo(updated);
      _loadAlmuerzos();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              updated.entregado ? 'Pedido marcado como Entregado' : 'Pedido marcado como Pendiente',
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString().replaceFirst('Exception: ', '')}')),
        );
      }
    }
  }

  Future<void> _deleteAlmuerzo(Almuerzo almuerzo) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Anular Pedido'),
        content: Text('¿Estás seguro de anular el pedido de "${almuerzo.cliente}" (${almuerzo.plato})?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Anular'),
          ),
        ],
      ),
    );

    if (confirm == true && almuerzo.id != null) {
      try {
        await AlmuerzoService.deleteAlmuerzo(almuerzo.id!);
        _loadAlmuerzos();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Pedido anulado correctamente')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error al anular: ${e.toString().replaceFirst('Exception: ', '')}')),
          );
        }
      }
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Deseas cerrar tu sesión actual?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Cerrar Sesión'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await AuthService.clearSession();
      widget.onLogout();
    }
  }

  List<Almuerzo> _getFilteredAlmuerzos() {
    List<Almuerzo> filtered = _allAlmuerzos;

    // Filtro por pestaña (0: Todos, 1: Pendientes, 2: Entregados)
    if (_tabController.index == 1) {
      filtered = filtered.where((a) => !a.entregado).toList();
    } else if (_tabController.index == 2) {
      filtered = filtered.where((a) => a.entregado).toList();
    }

    // Filtro por búsqueda de texto (cliente o plato)
    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.toLowerCase().trim();
      filtered = filtered.where((a) {
        return a.cliente.toLowerCase().contains(q) || a.plato.toLowerCase().contains(q);
      }).toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filteredAlmuerzos = _getFilteredAlmuerzos();

    // Estadísticas para el Resumen del Día
    final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final todayAlmuerzos = _allAlmuerzos.where((a) => a.fechaPedido == todayStr).toList();
    final totalVendidosHoy = todayAlmuerzos.fold<int>(0, (sum, a) => sum + a.cantidad);
    final montoTotalHoy = todayAlmuerzos.fold<double>(0.0, (sum, a) => sum + a.totalCalculado);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.lunch_dining_rounded, size: 28),
            const SizedBox(width: 8),
            const Text('AlmuerzoYa', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar',
            onPressed: _isLoading ? null : _loadAlmuerzos,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
            onPressed: _logout,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: TabBar(
            controller: _tabController,
            indicatorColor: theme.colorScheme.primary,
            indicatorWeight: 3,
            tabs: [
              Tab(text: 'Todos (${_allAlmuerzos.length})'),
              Tab(text: 'Pendientes (${_allAlmuerzos.where((a) => !a.entregado).length})'),
              Tab(text: 'Entregados (${_allAlmuerzos.where((a) => a.entregado).length})'),
            ],
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadAlmuerzos,
        child: Column(
          children: [
            // Banner de expiración de token si está cerca de expirar
            if (widget.user.isCloseToExpiry) ...[
              Container(
                color: Colors.amber[100],
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: Colors.amber[900]),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Tu sesión expirará pronto. Vuelve a iniciar sesión para no perder cambios.',
                        style: TextStyle(color: Colors.amber[900], fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Encabezado con datos del usuario y Resumen del Día
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Encargado: ${widget.user.nombre.isNotEmpty ? widget.user.nombre : widget.user.email}',
                        style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        DateFormat('dd/MM/yyyy').format(DateTime.now()),
                        style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Tarjeta: Resumen del Día (Funcionalidad Complementaria)
                  Card(
                    elevation: 2,
                    color: theme.colorScheme.primaryContainer,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        children: [
                          Icon(Icons.insights, size: 36, color: theme.colorScheme.onPrimaryContainer),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Resumen del Día',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: theme.colorScheme.onPrimaryContainer,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Text(
                                      'Almuerzos: $totalVendidosHoy',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: theme.colorScheme.onPrimaryContainer,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Text(
                                      'Monto: S/. ${montoTotalHoy.toStringAsFixed(2)}',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: theme.colorScheme.onPrimaryContainer,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Barra de búsqueda por cliente o plato (Funcionalidad Complementaria)
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Buscar por cliente o plato...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                      filled: true,
                      fillColor: theme.colorScheme.surfaceVariant.withOpacity(0.5),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (val) => setState(() => _searchQuery = val),
                  ),
                ],
              ),
            ),

            const Divider(height: 16),

            // Contenido de la Lista
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _errorMessage != null
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
                              const SizedBox(height: 12),
                              Text(_errorMessage!, style: TextStyle(color: theme.colorScheme.error)),
                              const SizedBox(height: 12),
                              FilledButton.tonal(
                                onPressed: _loadAlmuerzos,
                                child: const Text('Reintentar'),
                              ),
                            ],
                          ),
                        )
                      : filteredAlmuerzos.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.inbox, size: 54, color: Colors.grey[400]),
                                  const SizedBox(height: 12),
                                  Text(
                                    _searchQuery.isNotEmpty
                                        ? 'No se encontraron resultados para "$_searchQuery"'
                                        : 'No hay pedidos registrados',
                                    style: TextStyle(color: Colors.grey[600], fontSize: 16),
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              itemCount: filteredAlmuerzos.length,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              itemBuilder: (context, index) {
                                final almuerzo = filteredAlmuerzos[index];
                                return Card(
                                  margin: const EdgeInsets.only(bottom: 10),
                                  elevation: 1.5,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    side: BorderSide(
                                      color: almuerzo.entregado
                                          ? Colors.green.withOpacity(0.4)
                                          : Colors.orange.withOpacity(0.4),
                                      width: 1.2,
                                    ),
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    leading: CircleAvatar(
                                      radius: 24,
                                      backgroundColor: almuerzo.entregado
                                          ? Colors.green.shade100
                                          : Colors.orange.shade100,
                                      child: Icon(
                                        almuerzo.entregado
                                            ? Icons.check_circle_rounded
                                            : Icons.access_time_filled_rounded,
                                        color: almuerzo.entregado
                                            ? Colors.green.shade800
                                            : Colors.orange.shade800,
                                      ),
                                    ),
                                    title: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            almuerzo.cliente,
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: almuerzo.entregado ? Colors.green[50] : Colors.orange[50],
                                            borderRadius: BorderRadius.circular(20),
                                            border: Border.all(
                                              color: almuerzo.entregado ? Colors.green : Colors.orange,
                                              width: 0.8,
                                            ),
                                          ),
                                          child: Text(
                                            almuerzo.entregado ? 'Entregado' : 'Pendiente',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              color: almuerzo.entregado ? Colors.green[800] : Colors.orange[800],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    subtitle: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const SizedBox(height: 4),
                                        Text(
                                          almuerzo.plato,
                                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            Text(
                                              'Cant: ${almuerzo.cantidad} x S/. ${almuerzo.precio.toStringAsFixed(2)}',
                                              style: TextStyle(color: Colors.grey[700], fontSize: 13),
                                            ),
                                            const Spacer(),
                                            Text(
                                              'Total: S/. ${almuerzo.totalCalculado.toStringAsFixed(2)}',
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                                color: theme.colorScheme.primary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    trailing: PopupMenuButton<String>(
                                      onSelected: (value) async {
                                        if (value == 'toggle') {
                                          _toggleEntregado(almuerzo);
                                        } else if (value == 'edit') {
                                          final res = await Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => AlmuerzoFormScreen(almuerzo: almuerzo),
                                            ),
                                          );
                                          if (res == true) _loadAlmuerzos();
                                        } else if (value == 'delete') {
                                          _deleteAlmuerzo(almuerzo);
                                        }
                                      },
                                      itemBuilder: (context) => [
                                        PopupMenuItem(
                                          value: 'toggle',
                                          child: Row(
                                            children: [
                                              Icon(
                                                almuerzo.entregado ? Icons.undo : Icons.check,
                                                size: 20,
                                                color: almuerzo.entregado ? Colors.orange : Colors.green,
                                              ),
                                              const SizedBox(width: 8),
                                              Text(almuerzo.entregado ? 'Marcar pendiente' : 'Marcar entregado'),
                                            ],
                                          ),
                                        ),
                                        const PopupMenuItem(
                                          value: 'edit',
                                          child: Row(
                                            children: [
                                              Icon(Icons.edit, size: 20, color: Colors.blue),
                                              const SizedBox(width: 8),
                                              Text('Editar pedido'),
                                            ],
                                          ),
                                        ),
                                        const PopupMenuItem(
                                          value: 'delete',
                                          child: Row(
                                            children: [
                                              Icon(Icons.delete, size: 20, color: Colors.red),
                                              const SizedBox(width: 8),
                                              Text('Anular pedido'),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final res = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AlmuerzoFormScreen()),
          );
          if (res == true) _loadAlmuerzos();
        },
        icon: const Icon(Icons.add),
        label: const Text('Nuevo Pedido'),
      ),
    );
  }
}
