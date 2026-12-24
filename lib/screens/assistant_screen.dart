import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/stock_provider.dart';
import '../services/stock_assistant.dart';
import 'report_screen.dart';

class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});
  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final input = TextEditingController();
  final messages = <(bool, String)>[];
  bool online = false;
  bool busy = false;
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  Future<void> settings() async {
    final useAI = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Interprétation OpenAI'),
        content: const Text(
          'Le mode local utilise les données déjà chargées. En mode OpenAI, votre question passe par Supabase et OpenAI. Évitez les données personnelles.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Mode local'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Utiliser OpenAI'),
          ),
        ],
      ),
    );
    if (mounted && useAI != null) setState(() => online = useAI);
  }

  Future<void> send(String text) async {
    final q = text.trim();
    if (q.isEmpty || busy) return;
    input.clear();
    final stock = context.read<StockProvider>();
    setState(() {
      busy = true;
      messages.insert(0, (true, q));
    });
    var query = StockQuery.parse(q);
    var prefix = '';
    if (online) {
      try {
        query = await interpretQuestion(q);
      } catch (_) {
        prefix = 'OpenAI indisponible. Réponse locale.\n\n';
      }
    }
    if (!mounted) return;
    setState(() {
      busy = false;
      messages.insert(0, (false, prefix + query.answer(stock)));
    });
  }

  @override
  Widget build(BuildContext context) {
    final stock = context.watch<StockProvider>();
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Assistant ITStock'),
        actions: [
          IconButton(
            tooltip: 'Disponibilités PDF',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ReportScreen()),
            ),
            icon: const Icon(Icons.picture_as_pdf_outlined),
          ),
          IconButton(
            tooltip: 'Configurer OpenAI',
            onPressed: busy ? null : settings,
            icon: const Icon(Icons.tune),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.inventory_2_outlined),
              title: Text(
                !online ? 'ENIAD · Mode local' : 'ENIAD · OpenAI activé',
              ),
              subtitle: Text(
                stock.isLoading
                    ? 'Chargement…'
                    : stock.error != null
                    ? 'Stock indisponible'
                    : '${stock.availableCount} disponibles sur ${stock.totalCount}',
              ),
              trailing: IconButton(
                tooltip: 'Actualiser',
                onPressed: stock.isLoading || busy ? null : stock.loadAll,
                icon: const Icon(Icons.refresh),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: messages.isEmpty
                  ? Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            Icon(
                              Icons.forum_outlined,
                              size: 48,
                              color: colors.primary,
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Que cherchez-vous ?',
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Indiquez un nom, une référence ou un statut du matériel.',
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.builder(
                      reverse: true,
                      padding: const EdgeInsets.all(12),
                      itemCount: messages.length,
                      itemBuilder: (_, i) {
                        final (mine, text) = messages[i];
                        return Align(
                          alignment: mine
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            constraints: BoxConstraints(
                              maxWidth: MediaQuery.sizeOf(context).width * .83,
                            ),
                            padding: const EdgeInsets.all(14),
                            margin: const EdgeInsets.symmetric(vertical: 5),
                            decoration: BoxDecoration(
                              color: mine
                                  ? colors.primary
                                  : colors.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: SelectableText(
                              text,
                              style: TextStyle(
                                color: mine
                                    ? colors.onPrimary
                                    : colors.onSurface,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            if (busy) const LinearProgressIndicator(),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  for (final label in [
                    'Bilan du stock',
                    'PC disponibles',
                    'En maintenance',
                    'Affectés',
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        label: Text(label),
                        onPressed: busy ? null : () => send(label),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: input,
                      maxLength: 400,
                      textInputAction: TextInputAction.send,
                      onSubmitted: send,
                      decoration: const InputDecoration(
                        counterText: '',
                        hintText: 'Votre question…',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(26)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: 'Envoyer',
                    onPressed: busy ? null : () => send(input.text),
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
