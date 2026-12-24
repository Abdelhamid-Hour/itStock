import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/stock_provider.dart';
import '../services/availability_pdf.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});
  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  bool exporting = false;
  Future<void> save() async {
    final stock = context.read<StockProvider>();
    if (exporting || stock.isLoading || stock.error != null) return;
    final items = stock.availableEquipments;
    final now = DateTime.now();
    setState(() => exporting = true);
    try {
      final bytes = await availabilityPdf(items, now);
      if (!mounted) return;
      final saved = await const MethodChannel('itstock/pdf').invokeMethod<bool>(
        'save',
        {
          'bytes': bytes,
          'name':
              'ENIAD-disponibles-${now.toIso8601String().substring(0, 10)}.pdf',
        },
      );
      if (mounted && saved == true)
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('PDF enregistré.')));
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Enregistrement impossible. Vérifiez le dossier et réessayez.',
            ),
          ),
        );
    } finally {
      if (mounted) setState(() => exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final stock = context.watch<StockProvider>();
    final items = stock.availableEquipments;
    final ready = !stock.isLoading && stock.error == null;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Disponibilités PDF'),
        actions: [
          IconButton(
            tooltip: 'Actualiser',
            onPressed: stock.isLoading || exporting ? null : stock.loadAll,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (stock.isLoading) const LinearProgressIndicator(),
            if (stock.error != null)
              Center(
                child: TextButton(
                  onPressed: stock.loadAll,
                  child: const Text('Chargement impossible. Réessayer'),
                ),
              )
            else if (ready) ...[
              Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    Image.asset('assets/images/itstock_logo.png', width: 88),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ENIAD Berkane',
                            style: theme.textTheme.titleMedium,
                          ),
                          Text(
                            '${items.length} sur ${stock.totalCount} disponibles',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: items.isEmpty
                    ? const Center(child: Text('Aucun équipement disponible.'))
                    : ListView.separated(
                        itemCount: items.length,
                        separatorBuilder: (_, _) =>
                            const Divider(height: 1, indent: 16),
                        itemBuilder: (_, i) {
                          final e = items[i];
                          return ListTile(
                            title: Text(e.name),
                            subtitle: Text('${e.reference} · ${e.category}'),
                            trailing: Text(e.condition),
                          );
                        },
                      ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: exporting ? null : save,
                    icon: const Icon(Icons.download_outlined),
                    label: Text(
                      exporting ? 'Préparation…' : 'Enregistrer le PDF',
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
