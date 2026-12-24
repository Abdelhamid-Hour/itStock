import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/env.dart';
import 'account.dart';
import '../providers/stock_provider.dart';
import '../widgets/status_badge.dart';

String _normalize(String value) => value
    .toLowerCase()
    .replaceAll(RegExp('[éèêë]'), 'e')
    .replaceAll('à', 'a')
    .replaceAll('ç', 'c')
    .replaceAll(RegExp('[^a-z0-9]+'), ' ')
    .trim();

class StockQuery {
  final String status;
  final String search;
  const StockQuery(this.status, [this.search = '']);

  static StockQuery parse(String input) {
    final q = _normalize(input);
    if (q.contains('pdf') || q.contains('rapport'))
      return const StockQuery('pdf');
    final status = RegExp(r'\b(maintenance|panne|reparation)').hasMatch(q)
        ? 'maintenance'
        : RegExp(r'\b(non affecte|dispo|libre|non attribue|a preter|available)')
              .hasMatch(q)
        ? 'available'
        : RegExp(r'\b(affecte|prete|emprunt|attribue|occupe|utilise|assigned)')
              .hasMatch(q)
        ? 'assigned'
        : 'all';
    if (status == 'all' &&
        RegExp(r'\b(resume|bilan|statistiques|total|synthese)').hasMatch(q))
      return const StockQuery('summary');
    final filter = q
        .replaceAll(
          RegExp(
            r'\b(est ce que|non affectes?|non attribues?|a preter|en panne|en reparation|en maintenance|s il te plait|il y a|y a t il|combien|quels?|quelles?|sont|ils|elles|est|qui|que|reste|restent|y|a|t|il|le|la|au|les|de|du|des|un|une|pour|en|d|l|et|moi|me|montre|affiche|donne|trouve|cherche|liste|materiels?|equipements?|stock|inventaire|maintenant|actuellement|eniad|berkane|dispos?|disponibles?|libres?|affectes?|pretes?|empruntes?|attribues?|occupes?|utilises?|maintenance|available|assigned|reference|etat|statut|svp)\b',
          ),
          ' ',
        )
        .trim();
    if (filter.isEmpty &&
        status == 'all' &&
        !RegExp(r'stock|inventaire|equipement|materiel').hasMatch(q))
      return const StockQuery('help');
    return StockQuery(status, filter);
  }

  String answer(StockProvider stock) {
    if (status == 'pdf')
      return 'Ouvrez « Disponibilités PDF » avec le bouton en haut de cet écran, puis choisissez « Enregistrer le PDF ».';
    if (status == 'help')
      return 'Je peux rechercher un équipement par nom ou référence, ou filtrer par statut. Essayez « PC disponibles » ou « Bilan du stock ».';
    if (stock.isLoading || stock.error != null)
      return 'Stock indisponible. Actualisez les données et réessayez.';
    if (status == 'summary')
      return 'Parc ENIAD : ${stock.totalCount} au total.\nDisponibles : ${stock.availableCount}\nAffectés : ${stock.assignedCount}\nEn maintenance : ${stock.maintenanceCount}';
    final terms = _normalize(search)
        .split(' ')
        .where((s) => s.isNotEmpty)
        .map(
          (word) => switch (word) {
            'ordinateur' ||
            'ordinateurs' ||
            'pcs' ||
            'laptop' ||
            'laptops' => 'pc',
            'ecrans' ||
            'imprimantes' ||
            'serveurs' ||
            'portables' => word.substring(0, word.length - 1),
            'reseaux' => 'reseau',
            _ => word,
          },
        );
    final results = stock.equipments.where((e) {
      final haystack = _normalize(
        '${e.reference} ${e.name} ${e.category} ${e.condition}',
      );
      return (status == 'all' || stock.getStatus(e).name == status) &&
          terms.every(haystack.contains);
    }).toList();
    if (results.isEmpty)
      return 'Aucun résultat pour cette recherche. Essayez une référence, « PC disponibles » ou « Bilan du stock ».';
    return [
      '${results.length} résultat(s) dans le parc ENIAD',
      for (final e in results.take(20))
        '${e.name} (${e.reference})\n${statusLabel(stock.getStatus(e))} · ${e.condition}',
      if (results.length > 20)
        'Affinez la recherche pour voir les autres résultats.',
    ].join('\n\n');
  }
}

Future<StockQuery> interpretQuestion(String question) async {
  final url = Uri.parse('${Env.supabaseUrl}/functions/v1/stock-chat');
  if (url.scheme != 'https') throw const FormatException();
  final response = await http
      .post(
        url,
        headers: {
          'apikey': Env.supabasePublishableKey,
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${Account.token}',
        },
        body: jsonEncode({'question': question}),
      )
      .timeout(const Duration(seconds: 15));
  if (response.statusCode != 200) throw const FormatException();
  final json = jsonDecode(utf8.decode(response.bodyBytes));
  return StockQuery(json['status'] as String, json['search'] as String);
}
