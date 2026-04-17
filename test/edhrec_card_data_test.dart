import 'dart:convert';
import 'dart:io';

import 'package:mtg_card_api/src/edhrec/models/edhrec_card_data.dart';
import 'package:test/test.dart';

/// Loads the Sol Ring JSON fixture from disk.
Map<String, dynamic> loadSolRingFixture() {
  final file = File('test/fixtures/sol_ring.json');
  return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
}

void main() {
  late Map<String, dynamic> fixtureJson;
  late EdhrecCardData cardData;

  setUpAll(() {
    fixtureJson = loadSolRingFixture();
    cardData = EdhrecCardData.fromJson(fixtureJson);
  });

  group('EdhrecCardData.fromJson', () {
    test('parses card name from header, stripping "(Card)" suffix', () {
      expect(cardData.name, equals('Sol Ring'));
    });

    test('parses sanitized slug from container card data', () {
      expect(cardData.sanitized, equals('sol-ring'));
    });

    test('parses type distribution from piechart panel', () {
      expect(cardData.typeDistribution, isNotEmpty);
      expect(cardData.typeDistribution['Land'], equals(35));
      expect(cardData.typeDistribution['Creature'], equals(26));
      expect(cardData.typeDistribution['Instant'], equals(11));
      expect(cardData.typeDistribution['Sorcery'], equals(8));
      expect(cardData.typeDistribution['Artifact'], equals(11));
      expect(cardData.typeDistribution['Enchantment'], equals(7));
      expect(cardData.typeDistribution['Planeswalker'], equals(1));
      expect(cardData.typeDistribution.length, equals(7));
    });

    test('parses similar cards', () {
      expect(cardData.similarCards, isNotEmpty);
      expect(cardData.similarCards.length, equals(6));
      expect(cardData.similarCards.first.name, equals('Mana Vault'));
      expect(cardData.similarCards.first.sanitized, equals('mana-vault'));
    });

    test('parses top commanders from cardlists', () {
      expect(cardData.topCommanders, isNotEmpty);
      expect(cardData.topCommanders.length, equals(20));

      final first = cardData.topCommanders.first;
      expect(first.name, equals('The Ur-Dragon'));
      expect(first.sanitized, equals('the-ur-dragon'));
      expect(first.url, equals('/commanders/the-ur-dragon'));
      expect(first.numDecks, equals(41016));
      expect(first.potentialDecks, equals(45856));
    });

    test('parses card lists by tag, excluding topcommanders', () {
      expect(cardData.cardLists, isNotEmpty);
      expect(cardData.cardLists.containsKey('topcommanders'), isFalse);
      expect(cardData.cardLists.containsKey('creatures'), isTrue);
      expect(cardData.cardLists.containsKey('instants'), isTrue);
      expect(cardData.cardLists.containsKey('sorceries'), isTrue);
      expect(cardData.cardLists.containsKey('enchantments'), isTrue);
      expect(cardData.cardLists.containsKey('utilityartifacts'), isTrue);
      expect(cardData.cardLists.containsKey('manaartifacts'), isTrue);
      expect(cardData.cardLists.containsKey('lands'), isTrue);
      expect(cardData.cardLists.containsKey('utilitylands'), isTrue);
      expect(cardData.cardLists.containsKey('battles'), isTrue);
      expect(cardData.cardLists.containsKey('planeswalkers'), isTrue);
      expect(cardData.cardLists.containsKey('topcards'), isTrue);
      expect(cardData.cardLists.containsKey('gamechangers'), isTrue);
      expect(cardData.cardLists.containsKey('newcards'), isTrue);
    });

    test('parses combos from combocounts panel', () {
      expect(cardData.combos, isNotEmpty);
      expect(cardData.combos.length, equals(3));
      expect(
        cardData.combos.first.description,
        equals('Hullbreaker Horror + Sol Ring'),
      );
      expect(
        cardData.combos.first.href,
        equals('/combos/mono-blue/513-5034--46'),
      );
    });

    test('parses links from links panel', () {
      expect(cardData.links, isNotEmpty);
      expect(cardData.links.length, equals(2));

      final comboLink = cardData.links.firstWhere((l) => l.label == 'Combos');
      expect(comboLink.href, equals('/combos/sol-ring'));

      final scryfallLink = cardData.links.firstWhere(
        (l) => l.label == 'Scryfall',
      );
      expect(scryfallLink.external, isTrue);
      expect(scryfallLink.href, contains('scryfall.com'));
    });
  });

  group('EdhrecCardEntry.fromJson', () {
    test('parses a top commander entry with deck stats', () {
      final json = {
        'id': '10d42b35-844f-4a64-9981-c6118d45e826',
        'name': 'The Ur-Dragon',
        'sanitized': 'the-ur-dragon',
        'url': '/commanders/the-ur-dragon',
        'num_decks': 41016,
        'potential_decks': 45856,
      };

      final entry = EdhrecCardEntry.fromJson(json);
      expect(entry.id, equals('10d42b35-844f-4a64-9981-c6118d45e826'));
      expect(entry.name, equals('The Ur-Dragon'));
      expect(entry.sanitized, equals('the-ur-dragon'));
      expect(entry.url, equals('/commanders/the-ur-dragon'));
      expect(entry.numDecks, equals(41016));
      expect(entry.potentialDecks, equals(45856));
    });

    test('falls back to "inclusion" field for numDecks', () {
      final json = {
        'id': 'abc',
        'name': 'Test Card',
        'sanitized': 'test-card',
        'url': '/cards/test-card',
        'inclusion': 12345,
        'potential_decks': 50000,
      };

      final entry = EdhrecCardEntry.fromJson(json);
      expect(entry.numDecks, equals(12345));
    });

    test('parses synergy score', () {
      final json = {
        'id': 'abc',
        'name': 'Test Card',
        'sanitized': 'test-card',
        'url': '/cards/test-card',
        'synergy': -0.75,
      };

      final entry = EdhrecCardEntry.fromJson(json);
      expect(entry.synergy, equals(-0.75));
    });

    test('synergy is null when absent', () {
      final json = {
        'id': 'abc',
        'name': 'Test Card',
        'sanitized': 'test-card',
        'url': '/cards/test-card',
      };

      final entry = EdhrecCardEntry.fromJson(json);
      expect(entry.synergy, isNull);
    });

    test('inclusionRate computes correctly', () {
      final entry = EdhrecCardEntry(
        id: 'abc',
        name: 'Test',
        sanitized: 'test',
        url: '/test',
        numDecks: 100,
        potentialDecks: 400,
      );
      expect(entry.inclusionRate, equals(0.25));
    });

    test('inclusionRate returns 0 when potentialDecks is 0', () {
      final entry = EdhrecCardEntry(
        id: 'abc',
        name: 'Test',
        sanitized: 'test',
        url: '/test',
        numDecks: 0,
        potentialDecks: 0,
      );
      expect(entry.inclusionRate, equals(0));
    });

    test('defaults to empty strings and zero when fields missing', () {
      final entry = EdhrecCardEntry.fromJson({});
      expect(entry.id, equals(''));
      expect(entry.name, equals(''));
      expect(entry.sanitized, equals(''));
      expect(entry.url, equals(''));
      expect(entry.numDecks, equals(0));
      expect(entry.potentialDecks, equals(0));
      expect(entry.synergy, isNull);
    });
  });

  group('EdhrecCombo.fromJson', () {
    test('parses combo from fixture data', () {
      final json = {
        'value': 'Hullbreaker Horror + Sol Ring',
        'href': '/combos/mono-blue/513-5034--46',
      };

      final combo = EdhrecCombo.fromJson(json);
      expect(combo.description, equals('Hullbreaker Horror + Sol Ring'));
      expect(combo.href, equals('/combos/mono-blue/513-5034--46'));
    });

    test('defaults to empty strings when fields missing', () {
      final combo = EdhrecCombo.fromJson({});
      expect(combo.description, equals(''));
      expect(combo.href, equals(''));
    });
  });

  group('EdhrecLink.fromJson', () {
    test('parses external link', () {
      final json = {
        'external': true,
        'href': 'https://scryfall.com/card/soc/128/sol-ring?utm_source=api',
        'value': 'Scryfall',
      };

      final link = EdhrecLink.fromJson(json);
      expect(link.label, equals('Scryfall'));
      expect(link.href, contains('scryfall.com'));
      expect(link.external, isTrue);
    });

    test('parses internal link', () {
      final json = {'href': '/combos/sol-ring', 'value': 'Combos'};

      final link = EdhrecLink.fromJson(json);
      expect(link.label, equals('Combos'));
      expect(link.href, equals('/combos/sol-ring'));
      expect(link.external, isFalse);
    });

    test('defaults to empty strings and false when fields missing', () {
      final link = EdhrecLink.fromJson({});
      expect(link.label, equals(''));
      expect(link.href, equals(''));
      expect(link.external, isFalse);
    });
  });

  group('EdhrecCardData edge cases', () {
    test('handles empty JSON gracefully', () {
      final data = EdhrecCardData.fromJson({});
      expect(data.name, equals(''));
      expect(data.sanitized, equals(''));
      expect(data.typeDistribution, isEmpty);
      expect(data.similarCards, isEmpty);
      expect(data.topCommanders, isEmpty);
      expect(data.cardLists, isEmpty);
      expect(data.combos, isEmpty);
      expect(data.links, isEmpty);
    });

    test('handles missing panels gracefully', () {
      final data = EdhrecCardData.fromJson({
        'header': 'Test (Card)',
        'container': {
          'json_dict': {
            'card': {'sanitized': 'test'},
            'cardlists': [],
          },
        },
      });
      expect(data.name, equals('Test'));
      expect(data.sanitized, equals('test'));
      expect(data.typeDistribution, isEmpty);
      expect(data.combos, isEmpty);
      expect(data.links, isEmpty);
    });
  });
}
