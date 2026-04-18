import 'dart:convert';
import 'dart:io';

import 'package:mtg_card_api/src/edhrec/models/edhrec_card_data.dart';
import 'package:mtg_card_api/src/edhrec/models/edhrec_commander_data.dart';
import 'package:test/test.dart';

/// Loads the Ur-Dragon commander JSON fixture from disk.
Map<String, dynamic> loadUrDragonFixture() {
  final file = File('test/fixtures/the_ur_dragon.json');
  return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
}

void main() {
  late Map<String, dynamic> fixtureJson;
  late EdhrecCommanderData commanderData;

  setUpAll(() {
    fixtureJson = loadUrDragonFixture();
    commanderData = EdhrecCommanderData.fromJson(fixtureJson);
  });

  group('EdhrecCommanderData.fromJson', () {
    test('parses commander name from header', () {
      expect(commanderData.name, equals('The Ur-Dragon'));
    });

    test('parses sanitized slug', () {
      expect(commanderData.sanitized, equals('the-ur-dragon'));
    });

    test('parses numDecks from card data', () {
      expect(commanderData.numDecks, equals(45856));
    });

    test('parses type distribution from piechart', () {
      expect(commanderData.typeDistribution, isNotEmpty);
      expect(commanderData.typeDistribution['Land'], equals(35));
      expect(commanderData.typeDistribution['Creature'], equals(32));
      expect(commanderData.typeDistribution.length, equals(7));
    });

    test('parses similar cards', () {
      expect(commanderData.similarCards, isNotEmpty);
      expect(commanderData.similarCards.length, equals(6));
    });

    test('parses card lists by tag', () {
      expect(commanderData.cardLists, isNotEmpty);
      expect(commanderData.cardLists.containsKey('newcards'), isTrue);
      expect(commanderData.cardLists.containsKey('creatures'), isTrue);
      expect(commanderData.cardLists.containsKey('instants'), isTrue);
      expect(commanderData.cardLists.containsKey('lands'), isTrue);

      final newCards = commanderData.cardLists['newcards']!;
      expect(newCards, isNotEmpty);
      expect(newCards.first.name, equals('Quandrix, the Proof'));
    });

    test('parses combos', () {
      expect(commanderData.combos, isNotEmpty);
      expect(commanderData.combos.length, equals(4));
      expect(
        commanderData.combos.first.description,
        equals('Dragon Tempest + Ancient Gold Dragon'),
      );
    });

    test('parses links from View and Links sections only', () {
      expect(commanderData.links, isNotEmpty);
      // "View" section has 3 items, "Links" section has 1 (Scryfall)
      // Plus one separator section with empty header and precon link
      final scryfallLink = commanderData.links.firstWhere(
        (l) => l.label == 'Scryfall',
      );
      expect(scryfallLink.external, isTrue);
      expect(scryfallLink.href, contains('scryfall.com'));
    });

    test('parses theme/tribe tags', () {
      expect(commanderData.tags, isNotEmpty);
      final dragonsTag = commanderData.tags.firstWhere(
        (t) => t.slug == 'dragons',
      );
      expect(dragonsTag.name, equals('Dragons'));
      expect(dragonsTag.count, greaterThan(0));
    });

    test('parses mana curve', () {
      expect(commanderData.manaCurve, isNotEmpty);
      expect(commanderData.manaCurve.containsKey(1), isTrue);
      expect(commanderData.manaCurve.containsKey(5), isTrue);
      expect(commanderData.manaCurve[1], isA<double>());
    });

    test('parses rank over time', () {
      expect(commanderData.rankOverTime, isNotEmpty);
      expect(
        commanderData.rankOverTime.keys.first,
        matches(RegExp(r'^\d{4}-\d{2}-\d{2}$')),
      );
      expect(commanderData.rankOverTime.values.first, isA<int>());
    });
  });

  group('EdhrecTag.fromJson', () {
    test('parses tag with all fields', () {
      final tag = EdhrecTag.fromJson({
        'value': 'Dragons',
        'slug': 'dragons',
        'count': 8802,
      });
      expect(tag.name, equals('Dragons'));
      expect(tag.slug, equals('dragons'));
      expect(tag.count, equals(8802));
    });

    test('defaults to empty strings and zero', () {
      final tag = EdhrecTag.fromJson({});
      expect(tag.name, equals(''));
      expect(tag.slug, equals(''));
      expect(tag.count, equals(0));
    });
  });

  group('EdhrecCommanderData edge cases', () {
    test('handles empty JSON gracefully', () {
      final data = EdhrecCommanderData.fromJson({});
      expect(data.name, equals(''));
      expect(data.sanitized, equals(''));
      expect(data.numDecks, equals(0));
      expect(data.typeDistribution, isEmpty);
      expect(data.similarCards, isEmpty);
      expect(data.cardLists, isEmpty);
      expect(data.combos, isEmpty);
      expect(data.links, isEmpty);
      expect(data.tags, isEmpty);
      expect(data.manaCurve, isEmpty);
      expect(data.rankOverTime, isEmpty);
    });

    test('handles missing panels gracefully', () {
      final data = EdhrecCommanderData.fromJson({
        'header': 'Test (Commander)',
        'container': {
          'json_dict': {
            'card': {'sanitized': 'test', 'num_decks': 100},
            'cardlists': [],
          },
        },
      });
      expect(data.name, equals('Test'));
      expect(data.sanitized, equals('test'));
      expect(data.numDecks, equals(100));
      expect(data.typeDistribution, isEmpty);
      expect(data.combos, isEmpty);
      expect(data.tags, isEmpty);
      expect(data.manaCurve, isEmpty);
      expect(data.rankOverTime, isEmpty);
    });
  });
}
