import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/app_store.dart';
import '../models/client.dart';
import '../models/repair.dart';
import '../models/stock_item.dart';
import '../services/quote_pdf_service.dart';

const _navy = Color(0xFF102A43);
const _blue = Color(0xFF2F80ED);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store});
  final AppStore store;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _page = 0;

  static const _labels = [
    'Tableau de bord',
    'Réparations',
    'Clients',
    'Stock',
    'Devis',
    'Paramètres',
  ];

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.store,
    builder: (context, _) {
      if (widget.store.loading) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      return LayoutBuilder(
        builder: (context, constraints) {
          final desktop = constraints.maxWidth >= 960;
          return Scaffold(
            drawer: desktop
                ? null
                : Drawer(
                    child: _Navigation(
                      selected: _page,
                      onSelected: (index) {
                        setState(() => _page = index);
                        Navigator.pop(context);
                      },
                    ),
                  ),
            appBar: desktop
                ? null
                : AppBar(
                    title: Text(
                      _labels[_page],
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    actions: const [
                      Padding(
                        padding: EdgeInsets.only(right: 14),
                        child: _DemoBadge(),
                      ),
                    ],
                  ),
            body: Row(
              children: [
                if (desktop)
                  SizedBox(
                    width: 250,
                    child: _Navigation(
                      selected: _page,
                      onSelected: (index) => setState(() => _page = index),
                    ),
                  ),
                Expanded(
                  child: Column(
                    children: [
                      if (widget.store.error != null)
                        MaterialBanner(
                          content: Text(widget.store.error!),
                          actions: [
                            TextButton(
                              onPressed: widget.store.load,
                              child: const Text('Réessayer'),
                            ),
                          ],
                        ),
                      Expanded(
                        child: IndexedStack(
                          index: _page,
                          children: [
                            DashboardPage(
                              store: widget.store,
                              onOpenRepairs: () => setState(() => _page = 1),
                            ),
                            RepairsPage(store: widget.store),
                            ClientsPage(store: widget.store),
                            StockPage(store: widget.store),
                            QuotesPage(store: widget.store),
                            SettingsPage(store: widget.store),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

class _Navigation extends StatelessWidget {
  const _Navigation({required this.selected, required this.onSelected});
  final int selected;
  final ValueChanged<int> onSelected;

  static const _items = [
    (Icons.dashboard_rounded, 'Tableau de bord'),
    (Icons.build_rounded, 'Réparations'),
    (Icons.people_alt_rounded, 'Clients'),
    (Icons.inventory_2_rounded, 'Stock'),
    (Icons.receipt_long_rounded, 'Devis'),
    (Icons.settings_rounded, 'Paramètres'),
  ];

  @override
  Widget build(BuildContext context) => Material(
    color: _navy,
    child: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 18),
        child: Column(
          children: [
            const _Brand(),
            const SizedBox(height: 34),
            ...List.generate(_items.length, (index) {
              final item = _items[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: ListTile(
                  onTap: () => onSelected(index),
                  selected: selected == index,
                  selectedTileColor: _blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  leading: Icon(
                    item.$1,
                    color: selected == index
                        ? Colors.white
                        : const Color(0xFF9FB3C8),
                  ),
                  title: Text(
                    item.$2,
                    style: TextStyle(
                      color: selected == index
                          ? Colors.white
                          : const Color(0xFFCBD5E1),
                      fontWeight: selected == index
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ),
              );
            }),
            const Spacer(),
            const Divider(color: Color(0xFF334E68)),
            const ListTile(
              contentPadding: EdgeInsets.symmetric(horizontal: 8),
              leading: CircleAvatar(
                backgroundColor: _blue,
                foregroundColor: Colors.white,
                child: Text('AD'),
              ),
              title: Text(
                'Alex Dupont',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                'Mode démonstration',
                style: TextStyle(color: Color(0xFF9FB3C8), fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Brand extends StatelessWidget {
  const _Brand();
  @override
  Widget build(BuildContext context) => const Row(
    children: [
      DecoratedBox(
        decoration: BoxDecoration(
          color: _blue,
          borderRadius: BorderRadius.all(Radius.circular(11)),
        ),
        child: Padding(
          padding: EdgeInsets.all(9),
          child: Icon(Icons.build_circle_rounded, color: Colors.white),
        ),
      ),
      SizedBox(width: 11),
      Text(
        'FixFlow',
        style: TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.w800,
        ),
      ),
    ],
  );
}

class _DemoBadge extends StatelessWidget {
  const _DemoBadge();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: const Color(0xFFE8F1FF),
      borderRadius: BorderRadius.circular(30),
    ),
    child: const Text(
      'DÉMO',
      style: TextStyle(color: _blue, fontWeight: FontWeight.w800, fontSize: 11),
    ),
  );
}

class _PageFrame extends StatelessWidget {
  const _PageFrame({
    required this.title,
    required this.subtitle,
    required this.child,
    this.action,
  });
  final String title;
  final String subtitle;
  final Widget child;
  final Widget? action;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(24, 26, 24, 8),
        sliver: SliverToBoxAdapter(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 5),
                    Text(subtitle),
                  ],
                ),
              ),
              ?action,
            ],
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 40),
        sliver: SliverToBoxAdapter(child: child),
      ),
    ],
  );
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    required this.store,
    required this.onOpenRepairs,
  });
  final AppStore store;
  final VoidCallback onOpenRepairs;

  @override
  Widget build(BuildContext context) {
    final repairs = store.repairs;
    final active = repairs
        .where((r) => r.status != RepairStatus.delivered)
        .length;
    final ready = repairs.where((r) => r.status == RepairStatus.ready).length;
    final late = repairs.where((r) => r.isLate).length;
    final revenue = repairs
        .where((r) => r.status == RepairStatus.delivered)
        .fold<double>(0, (sum, item) => sum + item.total);
    final stats = [
      ('En cours', '$active', Icons.construction_rounded, _blue),
      ('Prêtes', '$ready', Icons.task_alt_rounded, const Color(0xFF14B8A6)),
      ('En retard', '$late', Icons.schedule_rounded, const Color(0xFFF59E0B)),
      (
        'CA encaissé',
        _money(revenue),
        Icons.euro_rounded,
        const Color(0xFF8B5CF6),
      ),
    ];
    return _PageFrame(
      title: 'Bonjour, Alex 👋',
      subtitle: "Voici l'activité de votre atelier aujourd'hui.",
      action: const _DemoBadge(),
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 900 ? 4 : 2;
              return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: columns,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: constraints.maxWidth < 520 ? 1.12 : 1.8,
                children: stats
                    .map(
                      (item) => _StatCard(
                        label: item.$1,
                        value: item.$2,
                        icon: item.$3,
                        color: item.$4,
                      ),
                    )
                    .toList(),
              );
            },
          ),
          const SizedBox(height: 22),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Activité récente',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      TextButton(
                        onPressed: onOpenRepairs,
                        child: const Text('Tout afficher'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (repairs.isEmpty)
                    const _EmptyState(
                      icon: Icons.build_outlined,
                      title: 'Aucune réparation',
                      message: 'Créez votre premier dossier pour commencer.',
                    )
                  else
                    ...repairs
                        .take(4)
                        .map(
                          (repair) => _RepairRow(
                            repair: repair,
                            onTap: () =>
                                showRepairDetails(context, store, repair),
                          ),
                        ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(17),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: color.withAlpha(25),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontSize: 23),
                ),
                Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class RepairsPage extends StatefulWidget {
  const RepairsPage({super.key, required this.store});
  final AppStore store;
  @override
  State<RepairsPage> createState() => _RepairsPageState();
}

class _RepairsPageState extends State<RepairsPage> {
  String query = '';
  RepairStatus? filter;

  @override
  Widget build(BuildContext context) {
    final repairs = widget.store.repairs.where((repair) {
      final q = query.toLowerCase().trim();
      return (filter == null || repair.status == filter) &&
          (q.isEmpty ||
              repair.customer.toLowerCase().contains(q) ||
              repair.device.toLowerCase().contains(q) ||
              repair.id.toLowerCase().contains(q));
    }).toList();
    return _PageFrame(
      title: 'Réparations',
      subtitle: '${widget.store.repairs.length} dossiers enregistrés',
      action: FilledButton.icon(
        onPressed: () => showCreateRepair(context, widget.store),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nouvelle réparation'),
      ),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth > 680;
                  final search = TextField(
                    onChanged: (value) => setState(() => query = value),
                    decoration: const InputDecoration(
                      hintText: 'Client, appareil ou numéro…',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  );
                  final status = DropdownButtonFormField<RepairStatus?>(
                    initialValue: filter,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.tune_rounded),
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('Tous les statuts'),
                      ),
                      ...RepairStatus.values.map(
                        (item) => DropdownMenuItem(
                          value: item,
                          child: Text(item.label),
                        ),
                      ),
                    ],
                    onChanged: (value) => setState(() => filter = value),
                  );
                  return wide
                      ? Row(
                          children: [
                            Expanded(child: search),
                            const SizedBox(width: 12),
                            SizedBox(width: 220, child: status),
                          ],
                        )
                      : Column(
                          children: [
                            search,
                            const SizedBox(height: 10),
                            status,
                          ],
                        );
                },
              ),
              const SizedBox(height: 18),
              if (repairs.isEmpty)
                const _EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'Aucun résultat',
                  message:
                      'Modifiez votre recherche ou créez un nouveau dossier.',
                )
              else
                ...repairs.map(
                  (repair) => _RepairRow(
                    repair: repair,
                    onTap: () =>
                        showRepairDetails(context, widget.store, repair),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RepairRow extends StatelessWidget {
  const _RepairRow({required this.repair, required this.onTap});
  final Repair repair;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFAFBFC),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE6ECF2)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: _statusColor(repair.status).withAlpha(24),
              foregroundColor: _statusColor(repair.status),
              child: Icon(
                repair.deviceType == 'Téléphone'
                    ? Icons.smartphone_rounded
                    : Icons.laptop_rounded,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    repair.device,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '${repair.customer} • ${repair.id}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (repair.isLate)
              const Padding(
                padding: EdgeInsets.only(right: 8),
                child: Icon(
                  Icons.warning_amber_rounded,
                  color: Color(0xFFF59E0B),
                  size: 20,
                ),
              ),
            if (MediaQuery.sizeOf(context).width >= 600)
              _StatusChip(status: repair.status),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFF9FB3C8)),
          ],
        ),
      ),
    ),
  );
}

class ClientsPage extends StatefulWidget {
  const ClientsPage({super.key, required this.store});
  final AppStore store;
  @override
  State<ClientsPage> createState() => _ClientsPageState();
}

class _ClientsPageState extends State<ClientsPage> {
  String query = '';
  @override
  Widget build(BuildContext context) {
    final clients = widget.store.clients.where((client) {
      final q = query.toLowerCase().trim();
      return q.isEmpty ||
          client.name.toLowerCase().contains(q) ||
          client.email.toLowerCase().contains(q) ||
          client.phone.contains(q);
    }).toList();
    return _PageFrame(
      title: 'Clients',
      subtitle: '${widget.store.clients.length} clients dans le fichier local',
      action: FilledButton.icon(
        onPressed: () => showCreateClient(context, widget.store),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Nouveau client'),
      ),
      child: Column(
        children: [
          TextField(
            onChanged: (value) => setState(() => query = value),
            decoration: const InputDecoration(
              hintText: 'Rechercher un client…',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: 14),
          if (clients.isEmpty)
            const Card(
              child: _EmptyState(
                icon: Icons.person_search_rounded,
                title: 'Aucun client',
                message: 'Aucun client ne correspond à votre recherche.',
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 800 ? 2 : 1;
                return GridView.count(
                  crossAxisCount: columns,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: columns == 2 ? 2.7 : 2.2,
                  children: clients.map((client) {
                    final count = widget.store.repairs
                        .where((repair) => repair.customerId == client.id)
                        .length;
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 25,
                              backgroundColor: const Color(0xFFE8F1FF),
                              foregroundColor: _blue,
                              child: Text(
                                _initials(client.name),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    client.name,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(client.phone),
                                  Text(
                                    client.email,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            Chip(
                              label: Text(
                                '$count dossier${count > 1 ? 's' : ''}',
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
        ],
      ),
    );
  }
}

class StockPage extends StatefulWidget {
  const StockPage({super.key, required this.store});
  final AppStore store;
  @override
  State<StockPage> createState() => _StockPageState();
}

class _StockPageState extends State<StockPage> {
  bool lowOnly = false;
  String? brandFilter;
  String? modelFilter;
  String query = '';

  @override
  Widget build(BuildContext context) {
    final brands = widget.store.stock.map((item) => item.brand).toSet().toList()
      ..sort();
    final models =
        widget.store.stock
            .where((item) => brandFilter == null || item.brand == brandFilter)
            .map((item) => item.deviceModel)
            .toSet()
            .toList()
          ..sort();
    final items = widget.store.stock.where((item) {
      final q = query.toLowerCase().trim();
      return (!lowOnly || item.isLow) &&
          (brandFilter == null || item.brand == brandFilter) &&
          (modelFilter == null || item.deviceModel == modelFilter) &&
          (q.isEmpty ||
              item.name.toLowerCase().contains(q) ||
              item.sku.toLowerCase().contains(q) ||
              item.deviceModel.toLowerCase().contains(q));
    }).toList();
    final low = widget.store.stock.where((item) => item.isLow).length;
    final value = widget.store.stock.fold<double>(
      0,
      (sum, item) => sum + item.value,
    );
    final grouped = <String, Map<String, List<StockItem>>>{};
    for (final item in items) {
      grouped.putIfAbsent(item.brand, () => {});
      grouped[item.brand]!.putIfAbsent(item.deviceModel, () => []).add(item);
    }
    return _PageFrame(
      title: 'Stock',
      subtitle:
          '${widget.store.stock.length} pièces • ${brands.length} marques • ${_money(value)} de valeur',
      action: FilledButton.icon(
        onPressed: () => showCreateStockItem(context, widget.store),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nouvelle pièce'),
      ),
      child: Column(
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final filters = <Widget>[
                    DropdownButtonFormField<String?>(
                      initialValue: brandFilter,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Marque',
                        prefixIcon: Icon(Icons.smartphone_rounded),
                      ),
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('Toutes les marques'),
                        ),
                        ...brands.map(
                          (brand) => DropdownMenuItem(
                            value: brand,
                            child: Text(brand),
                          ),
                        ),
                      ],
                      onChanged: (value) => setState(() {
                        brandFilter = value;
                        modelFilter = null;
                      }),
                    ),
                    DropdownButtonFormField<String?>(
                      initialValue: modelFilter,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Modèle',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('Tous les modèles'),
                        ),
                        ...models.map(
                          (model) => DropdownMenuItem(
                            value: model,
                            child: Text(model),
                          ),
                        ),
                      ],
                      onChanged: (value) => setState(() => modelFilter = value),
                    ),
                    TextField(
                      onChanged: (value) => setState(() => query = value),
                      decoration: const InputDecoration(
                        labelText: 'Pièce ou référence',
                        prefixIcon: Icon(Icons.search_rounded),
                      ),
                    ),
                  ];
                  if (constraints.maxWidth >= 820) {
                    return Row(
                      children: [
                        Expanded(child: filters[0]),
                        const SizedBox(width: 10),
                        Expanded(child: filters[1]),
                        const SizedBox(width: 10),
                        Expanded(child: filters[2]),
                      ],
                    );
                  }
                  return Column(
                    children: [
                      filters[0],
                      const SizedBox(height: 10),
                      filters[1],
                      const SizedBox(height: 10),
                      filters[2],
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: FilterChip(
              selected: lowOnly,
              onSelected: (value) => setState(() => lowOnly = value),
              avatar: const Icon(Icons.warning_amber_rounded, size: 18),
              label: Text('Stock faible ($low)'),
            ),
          ),
          const SizedBox(height: 8),
          if (items.isEmpty)
            const Card(
              child: _EmptyState(
                icon: Icons.inventory_2_outlined,
                title: 'Aucune pièce',
                message: 'Aucune pièce ne correspond à ces filtres.',
              ),
            )
          else
            ...grouped.entries.map(
              (entry) => _StockBrandSection(
                brand: entry.key,
                models: entry.value,
                onChange: _adjust,
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _adjust(StockItem item, int delta) async {
    final ok = await widget.store.adjustStock(item, delta);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Le stock ne peut pas devenir négatif.')),
      );
    }
  }
}

class _StockBrandSection extends StatelessWidget {
  const _StockBrandSection({
    required this.brand,
    required this.models,
    required this.onChange,
  });
  final String brand;
  final Map<String, List<StockItem>> models;
  final void Function(StockItem, int) onChange;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Row(
            children: [
              const Icon(Icons.smartphone_rounded, color: _blue),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  brand,
                  style: Theme.of(context).textTheme.titleLarge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Chip(
                label: Text(
                  '${models.values.fold<int>(0, (sum, list) => sum + list.length)} pièces',
                ),
              ),
            ],
          ),
        ),
        ...models.entries.map(
          (entry) => Card(
            margin: const EdgeInsets.only(bottom: 9),
            child: ExpansionTile(
              initiallyExpanded: models.length <= 2,
              leading: const Icon(Icons.phone_android_rounded, color: _blue),
              title: Text(
                entry.key,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              subtitle: Text(
                '${entry.value.length} référence${entry.value.length > 1 ? 's' : ''}',
              ),
              childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              children: entry.value
                  .map(
                    (item) => _StockRow(
                      item: item,
                      onChange: (delta) => onChange(item, delta),
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
      ],
    ),
  );
}

class _StockRow extends StatelessWidget {
  const _StockRow({required this.item, required this.onChange});
  final StockItem item;
  final ValueChanged<int> onChange;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: item.isLow ? const Color(0xFFFFFBEB) : const Color(0xFFFAFBFC),
      border: Border.all(
        color: item.isLow ? const Color(0xFFFDE68A) : const Color(0xFFE6ECF2),
      ),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        Icon(
          item.isLow ? Icons.warning_amber_rounded : Icons.inventory_2_outlined,
          color: item.isLow ? const Color(0xFFF59E0B) : _blue,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.name, style: Theme.of(context).textTheme.titleMedium),
              Text('${item.sku} • ${_money(item.unitPrice)} / unité'),
            ],
          ),
        ),
        IconButton(
          onPressed: () => onChange(-1),
          icon: const Icon(Icons.remove_circle_outline_rounded),
          tooltip: 'Sortie de stock',
        ),
        SizedBox(
          width: 34,
          child: Text(
            '${item.quantity}',
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
          ),
        ),
        IconButton(
          onPressed: () => onChange(1),
          icon: const Icon(Icons.add_circle_outline_rounded),
          tooltip: 'Entrée en stock',
        ),
      ],
    ),
  );
}

class QuotesPage extends StatelessWidget {
  const QuotesPage({super.key, required this.store});
  final AppStore store;
  @override
  Widget build(BuildContext context) {
    final quoted = store.repairs.where((repair) => repair.total > 0).toList();
    return _PageFrame(
      title: 'Devis',
      subtitle:
          'Générez un document PDF professionnel à partir de chaque dossier',
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: quoted.isEmpty
              ? const _EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'Aucun devis',
                  message:
                      'Ajoutez des montants à une réparation pour créer un devis.',
                )
              : Column(
                  children: quoted
                      .map(
                        (repair) => Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAFBFC),
                            border: Border.all(color: const Color(0xFFE6ECF2)),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              const CircleAvatar(
                                backgroundColor: Color(0xFFE8F1FF),
                                foregroundColor: _blue,
                                child: Icon(Icons.description_outlined),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Devis ${repair.id}',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleMedium,
                                    ),
                                    Text(
                                      '${repair.customer} • ${repair.device}',
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                _money(repair.total),
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(width: 10),
                              IconButton.filledTonal(
                                onPressed: () => _print(context, repair),
                                icon: const Icon(Icons.picture_as_pdf_rounded),
                                tooltip: 'Générer le PDF',
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
      ),
    );
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.store});
  final AppStore store;
  @override
  Widget build(BuildContext context) => _PageFrame(
    title: 'Paramètres',
    subtitle: 'Configuration de cette démonstration locale',
    child: Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Atelier', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 16),
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.storefront_rounded),
                  title: Text('FixFlow Démonstration'),
                  subtitle: Text('74200 Thonon-les-Bains, France'),
                ),
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.storage_rounded),
                  title: Text('Stockage local actif'),
                  subtitle: Text(
                    'Les modifications sont conservées sur cet appareil.',
                  ),
                ),
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.cloud_off_rounded),
                  title: Text('Aucun compte requis'),
                  subtitle: Text(
                    'Supabase pourra être connecté ultérieurement.',
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Réinitialiser la démonstration',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Restaure les clients, réparations et stocks fictifs d’origine.',
                      ),
                    ],
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => _confirmReset(context),
                  icon: const Icon(Icons.restart_alt_rounded),
                  label: const Text('Réinitialiser'),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Réinitialiser les données ?'),
        content: const Text(
          'Toutes vos modifications locales seront remplacées par les données de démonstration.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Réinitialiser'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await store.resetDemo();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Données de démonstration restaurées.')),
        );
      }
    }
  }
}

const Map<String, List<String>> _deviceCatalog = {
  'iPhone': [
    'iPhone 16 Pro',
    'iPhone 16',
    'iPhone 15',
    'iPhone 13',
    'iPhone 11',
    'iPhone 8',
  ],
  'Samsung': ['Galaxy S24', 'Galaxy S22', 'Galaxy A54', 'Galaxy A14'],
  'Huawei': ['P40', 'P30 Pro', 'Mate 20'],
  'Nokia': ['Nokia G42', 'Nokia 8.3', 'Nokia 7.2'],
};

const List<String> _partTypes = [
  'Écran OLED',
  'Écran LCD',
  'Batterie',
  'Connecteur de charge',
  'Capteur d’empreinte',
  'Capteur de proximité',
  'Lentille caméra',
  'Caméra arrière',
  'Caméra avant',
  'Bouton principal',
  'Bouton volume',
  'Haut-parleur',
  'Microphone',
  'Vibreur',
];

Future<void> showCreateStockItem(BuildContext context, AppStore store) async {
  String brand = _deviceCatalog.keys.first;
  String model = _deviceCatalog[brand]!.first;
  String partType = _partTypes.first;
  final sku = TextEditingController();
  final quantity = TextEditingController(text: '1');
  final minimum = TextEditingController(text: '1');
  final price = TextEditingController();
  final key = GlobalKey<FormState>();

  String? positiveNumber(String? value, {bool allowZero = true}) {
    final number = double.tryParse((value ?? '').replaceAll(',', '.'));
    if (number == null || number < 0 || (!allowZero && number == 0)) {
      return 'Valeur invalide';
    }
    return null;
  }

  final saved = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        title: const Text('Nouvelle pièce détachée'),
        content: SizedBox(
          width: 520,
          child: Form(
            key: key,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: brand,
                    decoration: const InputDecoration(
                      labelText: 'Marque',
                      prefixIcon: Icon(Icons.smartphone_rounded),
                    ),
                    items: _deviceCatalog.keys
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text(value),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() {
                          brand = value;
                          model = _deviceCatalog[value]!.first;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    key: ValueKey(brand),
                    initialValue: model,
                    decoration: const InputDecoration(
                      labelText: 'Modèle',
                      prefixIcon: Icon(Icons.phone_android_rounded),
                    ),
                    items: _deviceCatalog[brand]!
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text(value),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setDialogState(() => model = value);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: partType,
                    decoration: const InputDecoration(
                      labelText: 'Type de pièce',
                      prefixIcon: Icon(Icons.build_outlined),
                    ),
                    items: _partTypes
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text(value),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setDialogState(() => partType = value);
                    },
                  ),
                  _FormField(
                    controller: sku,
                    label: 'Référence / SKU',
                    icon: Icons.qr_code_rounded,
                    required: true,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: TextFormField(
                            controller: quantity,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Quantité',
                            ),
                            validator: positiveNumber,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: TextFormField(
                            controller: minimum,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Seuil minimum',
                            ),
                            validator: positiveNumber,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: TextFormField(
                      controller: price,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Prix d’achat HT (€)',
                        prefixIcon: Icon(Icons.euro_rounded),
                      ),
                      validator: (value) =>
                          positiveNumber(value, allowZero: false),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              if (key.currentState!.validate()) {
                Navigator.pop(dialogContext, true);
              }
            },
            child: const Text('Ajouter au stock'),
          ),
        ],
      ),
    ),
  );

  if (saved == true) {
    int parseInt(String value) => int.tryParse(value) ?? 0;
    double parseDouble(String value) =>
        double.parse(value.replaceAll(',', '.'));
    await store.addStockItem(
      StockItem(
        id: 'STK-${DateTime.now().millisecondsSinceEpoch}',
        brand: brand,
        deviceModel: model,
        partType: partType,
        name: partType,
        sku: sku.text.trim().toUpperCase(),
        quantity: parseInt(quantity.text),
        minimum: parseInt(minimum.text),
        unitPrice: parseDouble(price.text),
      ),
    );
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$partType ajouté pour $model.')));
    }
  }
}

Future<void> showCreateClient(BuildContext context, AppStore store) async {
  final name = TextEditingController();
  final phone = TextEditingController();
  final email = TextEditingController();
  final address = TextEditingController();
  final key = GlobalKey<FormState>();
  final ok = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Nouveau client'),
      content: SizedBox(
        width: 460,
        child: Form(
          key: key,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _FormField(
                  controller: name,
                  label: 'Nom ou entreprise',
                  icon: Icons.person_outline,
                  required: true,
                ),
                _FormField(
                  controller: phone,
                  label: 'Téléphone',
                  icon: Icons.phone_outlined,
                  required: true,
                  keyboardType: TextInputType.phone,
                ),
                _FormField(
                  controller: email,
                  label: 'E-mail',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                ),
                _FormField(
                  controller: address,
                  label: 'Ville / adresse',
                  icon: Icons.location_on_outlined,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: () {
            if (key.currentState!.validate()) {
              Navigator.pop(dialogContext, true);
            }
          },
          child: const Text('Enregistrer'),
        ),
      ],
    ),
  );
  if (ok == true) {
    await store.addClient(
      Client(
        id: 'CLI-${DateTime.now().millisecondsSinceEpoch}',
        name: name.text.trim(),
        phone: phone.text.trim(),
        email: email.text.trim(),
        address: address.text.trim(),
      ),
    );
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Client enregistré.')));
    }
  }
}

Future<void> showCreateRepair(BuildContext context, AppStore store) async {
  if (store.clients.isEmpty) {
    await showCreateClient(context, store);
    if (!context.mounted) return;
    if (store.clients.isEmpty) return;
  }
  Client selected = store.clients.first;
  String type = 'Téléphone';
  final brand = TextEditingController();
  final model = TextEditingController();
  final serial = TextEditingController();
  final issue = TextEditingController();
  final diagnosis = TextEditingController();
  final parts = TextEditingController(text: '0');
  final labor = TextEditingController(text: '0');
  final key = GlobalKey<FormState>();
  final ok = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        title: const Text('Nouvelle réparation'),
        content: SizedBox(
          width: 520,
          child: Form(
            key: key,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<Client>(
                    initialValue: selected,
                    decoration: const InputDecoration(
                      labelText: 'Client',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    items: store.clients
                        .map(
                          (client) => DropdownMenuItem(
                            value: client,
                            child: Text(client.name),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setDialogState(() => selected = value);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: type,
                    decoration: const InputDecoration(
                      labelText: "Type d'appareil",
                      prefixIcon: Icon(Icons.devices_other_rounded),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'Téléphone',
                        child: Text('Téléphone'),
                      ),
                      DropdownMenuItem(
                        value: 'Ordinateur',
                        child: Text('Ordinateur'),
                      ),
                      DropdownMenuItem(
                        value: 'Tablette',
                        child: Text('Tablette'),
                      ),
                      DropdownMenuItem(value: 'Autre', child: Text('Autre')),
                    ],
                    onChanged: (value) {
                      if (value != null) setDialogState(() => type = value);
                    },
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _FormField(
                          controller: brand,
                          label: 'Marque',
                          required: true,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _FormField(
                          controller: model,
                          label: 'Modèle',
                          required: true,
                        ),
                      ),
                    ],
                  ),
                  _FormField(
                    controller: serial,
                    label: 'Numéro de série',
                    icon: Icons.qr_code_rounded,
                  ),
                  _FormField(
                    controller: issue,
                    label: 'Problème signalé',
                    icon: Icons.build_outlined,
                    required: true,
                    maxLines: 2,
                  ),
                  _FormField(
                    controller: diagnosis,
                    label: 'Premier diagnostic',
                    icon: Icons.fact_check_outlined,
                    maxLines: 2,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _FormField(
                          controller: parts,
                          label: 'Pièces HT (€)',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _FormField(
                          controller: labor,
                          label: "Main-d'œuvre HT (€)",
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              if (key.currentState!.validate()) {
                Navigator.pop(dialogContext, true);
              }
            },
            child: const Text('Créer le dossier'),
          ),
        ],
      ),
    ),
  );
  if (ok == true) {
    double parse(String value) =>
        double.tryParse(value.replaceAll(',', '.')) ?? 0;
    final now = DateTime.now();
    await store.addRepair(
      Repair(
        id: 'REP-${now.millisecondsSinceEpoch.toString().substring(7)}',
        customerId: selected.id,
        customer: selected.name,
        phone: selected.phone,
        email: selected.email,
        deviceType: type,
        brand: brand.text.trim(),
        model: model.text.trim(),
        serialNumber: serial.text.trim().isEmpty
            ? 'Non renseigné'
            : serial.text.trim(),
        issue: issue.text.trim(),
        diagnosis: diagnosis.text.trim(),
        status: RepairStatus.received,
        createdAt: now,
        dueAt: now.add(const Duration(days: 3)),
        partsCost: parse(parts.text),
        laborCost: parse(labor.text),
        history: [
          StatusEvent(
            status: RepairStatus.received,
            date: now,
            note: 'Appareil enregistré dans l’atelier.',
          ),
        ],
      ),
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Dossier de réparation créé.')),
      );
    }
  }
}

Future<void> showRepairDetails(
  BuildContext context,
  AppStore store,
  Repair repair,
) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => _RepairDetails(store: store, repair: repair),
  );
}

class _RepairDetails extends StatefulWidget {
  const _RepairDetails({required this.store, required this.repair});
  final AppStore store;
  final Repair repair;
  @override
  State<_RepairDetails> createState() => _RepairDetailsState();
}

class _RepairDetailsState extends State<_RepairDetails> {
  late RepairStatus status = widget.repair.status;
  late final TextEditingController diagnosis = TextEditingController(
    text: widget.repair.diagnosis,
  );
  final note = TextEditingController();
  bool saving = false;

  @override
  void dispose() {
    diagnosis.dispose();
    note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repair = widget.repair;
    return DraggableScrollableSheet(
      initialChildSize: .88,
      minChildSize: .58,
      maxChildSize: .96,
      builder: (context, controller) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: ListView(
          controller: controller,
          padding: const EdgeInsets.all(24),
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFD9E2EC),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        repair.device,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      Text('${repair.id} • ${repair.customer}'),
                    ],
                  ),
                ),
                _StatusChip(status: repair.status),
              ],
            ),
            const SizedBox(height: 22),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _print(context, repair),
                  icon: const Icon(Icons.picture_as_pdf_rounded),
                  label: const Text('Générer le devis PDF'),
                ),
                OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.phone_outlined),
                  label: Text(repair.phone),
                ),
              ],
            ),
            const SizedBox(height: 22),
            _InfoCard(title: 'Problème signalé', child: Text(repair.issue)),
            _InfoCard(
              title: 'Appareil',
              child: Text(
                '${repair.deviceType} • ${repair.device}\nNuméro de série : ${repair.serialNumber}',
              ),
            ),
            _InfoCard(
              title: 'Diagnostic du technicien',
              child: TextField(
                controller: diagnosis,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Saisissez le diagnostic…',
                ),
              ),
            ),
            _InfoCard(
              title: 'Devis',
              child: Column(
                children: [
                  _priceLine('Pièces HT', repair.partsCost),
                  _priceLine("Main-d'œuvre HT", repair.laborCost),
                  const Divider(),
                  _priceLine('Sous-total HT', repair.subtotal),
                  _priceLine(
                    'TVA ${(repair.vatRate * 100).toStringAsFixed(0)} %',
                    repair.vatAmount,
                  ),
                  const Divider(),
                  _priceLine('Total TTC', repair.total, bold: true),
                ],
              ),
            ),
            _InfoCard(
              title: 'Changer le statut',
              child: Column(
                children: [
                  DropdownButtonFormField<RepairStatus>(
                    initialValue: status,
                    items: RepairStatus.values
                        .map(
                          (item) => DropdownMenuItem(
                            value: item,
                            child: Text(item.label),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => status = value);
                    },
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: note,
                    decoration: const InputDecoration(
                      labelText: 'Note pour l’historique (facultatif)',
                      prefixIcon: Icon(Icons.edit_note_rounded),
                    ),
                  ),
                ],
              ),
            ),
            _InfoCard(
              title: 'Historique',
              child: Column(
                children: repair.history
                    .map(
                      (event) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          radius: 15,
                          backgroundColor: _statusColor(
                            event.status,
                          ).withAlpha(25),
                          child: Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: _statusColor(event.status),
                          ),
                        ),
                        title: Text(
                          event.status.label,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${DateFormat('dd/MM/yyyy à HH:mm').format(event.date)} • ${event.note}',
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: saving ? null : _save,
              icon: saving
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_rounded),
              label: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Enregistrer les modifications'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    setState(() => saving = true);
    if (diagnosis.text.trim() != widget.repair.diagnosis) {
      await widget.store.updateDiagnosis(widget.repair, diagnosis.text);
    }
    if (status != widget.repair.status) {
      await widget.store.updateStatus(widget.repair, status, note: note.text);
    }
    if (mounted) {
      setState(() => saving = false);
      Navigator.pop(context);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Réparation mise à jour.')));
    }
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.child});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        child,
      ],
    ),
  );
}

class _FormField extends StatelessWidget {
  const _FormField({
    required this.controller,
    required this.label,
    this.icon,
    this.required = false,
    this.maxLines = 1,
    this.keyboardType,
  });
  final TextEditingController controller;
  final String label;
  final IconData? icon;
  final bool required;
  final int maxLines;
  final TextInputType? keyboardType;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: icon == null ? null : Icon(icon),
      ),
      validator: (value) {
        if (required && (value == null || value.trim().isEmpty)) {
          return 'Ce champ est obligatoire';
        }
        if (keyboardType == TextInputType.emailAddress &&
            value != null &&
            value.isNotEmpty &&
            !value.contains('@')) {
          return 'Adresse e-mail invalide';
        }
        return null;
      },
    ),
  );
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});
  final RepairStatus status;
  @override
  Widget build(BuildContext context) {
    final color = _statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withAlpha(22),
        borderRadius: BorderRadius.circular(40),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
  });
  final IconData icon;
  final String title;
  final String message;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 42, horizontal: 18),
    child: Column(
      children: [
        Icon(icon, size: 44, color: const Color(0xFF9FB3C8)),
        const SizedBox(height: 10),
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(message, textAlign: TextAlign.center),
      ],
    ),
  );
}

Color _statusColor(RepairStatus status) => switch (status) {
  RepairStatus.received => const Color(0xFF64748B),
  RepairStatus.diagnosis => const Color(0xFF8B5CF6),
  RepairStatus.waitingPart => const Color(0xFFF59E0B),
  RepairStatus.repairing => _blue,
  RepairStatus.ready => const Color(0xFF14B8A6),
  RepairStatus.delivered => const Color(0xFF22C55E),
};

Widget _priceLine(String label, double value, {bool bold = false}) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 5),
  child: Row(
    children: [
      Expanded(child: Text(label)),
      Text(
        _money(value),
        style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w600),
      ),
    ],
  ),
);

String _money(double value) => NumberFormat.currency(
  locale: 'fr_FR',
  symbol: '€',
  decimalDigits: 2,
).format(value);

String _initials(String value) => value
    .trim()
    .split(RegExp(r'\s+'))
    .take(2)
    .map((part) => part[0].toUpperCase())
    .join();

Future<void> _print(BuildContext context, Repair repair) async {
  try {
    await QuotePdfService.printQuote(repair);
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible de générer le PDF sur cet appareil.'),
        ),
      );
    }
  }
}
