import 'dart:convert';
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:finance_core/finance_core.dart';
import 'package:flutter/foundation.dart';

/// Read-only projection of the financial records required by PRD 03.
/// Internal transfers never change total physical money.
class Overview {
  final Money total, income, used, wealthChange;
  Overview(int total, int income, int used, int wealth)
    : total = Money.fromAgorot(total),
      income = Money.fromAgorot(income),
      used = Money.fromAgorot(used),
      wealthChange = Money.fromAgorot(wealth);

  static Overview calculate(
    Iterable<Map<String, dynamic>> records,
    DateTime now,
  ) {
    var total = 0, income = 0, refunds = 0, spending = 0;
    var allocated = 0, released = 0, corrections = 0;
    final ids = <(String, String)>{};
    bool inMonth(String value) {
      final date = DateTime.parse(value);
      return date.year == now.year && date.month == now.month;
    }

    for (final record in records) {
      if (record['deletedAt'] != null) continue;
      final kind = record['kind'] as String;
      if (!const {
        'opening_balance_setup',
        'transactions',
        'savings_events',
        'historical_correction',
        'credit_purchases',
        'installment_payments',
      }.contains(kind)) {
        continue;
      }
      if (!ids.add((kind, record['id'] as String))) {
        throw StateError('Duplicate financial record');
      }
      final p = Map<String, dynamic>.from(
        jsonDecode(record['payload'] as String) as Map,
      );
      switch (kind) {
        case 'opening_balance_setup':
          if (record['id'] != 'initial') break;
          total +=
              (p['bankAgorot'] as int) +
              (p['cashAgorot'] as int) +
              (p['bankSavingsAgorot'] as int? ?? 0);
        case 'transactions':
          final amount = p['amountAgorot'] as int;
          if (amount <= 0) throw StateError('Invalid transaction amount');
          final monthly = inMonth(p['occurredAt'] as String);
          switch (p['kind']) {
            case 'income':
              total += amount;
              if (monthly) income += amount;
            case 'refund':
              total += amount;
              if (monthly) refunds += amount;
            case 'expense':
              if (p['paymentMethod'] != 'creditCard') total -= amount;
              if (monthly) spending += amount;
            case 'transfer':
              break;
            default:
              throw StateError('Unknown transaction kind');
          }
        case 'savings_events':
          if (!inMonth(p['occurredAt'] as String)) break;
          final amount = p['amountAgorot'] as int;
          if (amount <= 0) throw StateError('Invalid savings amount');
          if (p['action'] == 'allocate') allocated += amount;
          if (p['action'] == 'release') released += amount;
        case 'historical_correction':
          final delta =
              ((p['correctedAgorot'] as int) - (p['previousAgorot'] as int)) *
              (p['kind'] == 'expense' ? -1 : 1);
          total += delta;
          if (inMonth(p['recordedAt'] as String)) corrections += delta;
        case 'credit_purchases':
          if (inMonth(p['purchasedAt'] as String)) {
            spending += p['amountAgorot'] as int;
          }
        case 'installment_payments':
          total -= p['amountAgorot'] as int;
      }
    }
    return Overview(
      total,
      income,
      spending + allocated - math.min(allocated, released),
      income + refunds - spending + corrections,
    );
  }
}

class OverviewStore extends ChangeNotifier {
  OverviewStore(this._records);
  final List<Map<String, dynamic>> _records;
  DateTime _clock = DateTime.now();
  Overview get overview => Overview.calculate(_records, _clock);

  static Future<OverviewStore> loadFirestore({required String spaceId}) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('spaces')
        .doc(spaceId)
        .collection('records')
        .get(const GetOptions(source: Source.server));
    final store = OverviewStore(
      snapshot.docs.map((doc) => doc.data()).toList(),
    );
    // Validate before presenting the dashboard; never substitute fake totals.
    Overview.calculate(store._records, store._clock);
    return store;
  }

  void refreshCalendarMonth() {
    final now = DateTime.now();
    if (now.year != _clock.year || now.month != _clock.month) {
      _clock = now;
      notifyListeners();
    }
  }
}
