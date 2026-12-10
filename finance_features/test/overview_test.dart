import 'dart:convert';

import 'package:finance_features/finance_features.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> row(String kind, String id, Map<String, dynamic> p) => {
  'kind': kind,
  'id': id,
  'payload': jsonEncode(p),
  'deletedAt': null,
};

void main() {
  final now = DateTime(2026, 12, 10);
  const date = '2026-12-01';
  test('empty space', () {
    final result = Overview.calculate([], now);
    expect(result.total.agorot, 0);
    expect(result.used.agorot, 0);
  });
  test('physical balance, savings movements, transfers and monthly totals', () {
    final result = Overview.calculate([
      row('opening_balance_setup', 'initial', {
        'bankAgorot': 100000,
        'cashAgorot': 20000,
        'bankSavingsAgorot': 30000,
      }),
      row('transactions', 'income', {
        'kind': 'income',
        'amountAgorot': 100000,
        'occurredAt': date,
      }),
      row('transactions', 'expense', {
        'kind': 'expense',
        'amountAgorot': 20000,
        'occurredAt': date,
      }),
      row('transactions', 'transfer', {
        'kind': 'transfer',
        'amountAgorot': 5000,
        'occurredAt': date,
      }),
      row('savings_events', 'allocate', {
        'action': 'allocate',
        'amountAgorot': 10000,
        'occurredAt': date,
      }),
      row('savings_events', 'release', {
        'action': 'release',
        'amountAgorot': 4000,
        'occurredAt': date,
      }),
    ], now);
    expect(result.total.agorot, 230000);
    expect(result.income.agorot, 100000);
    expect(result.used.agorot, 26000);
    expect(result.wealthChange.agorot, 80000);
  });
  test(
    'month filtering, negative results, credit settlement not double counted',
    () {
      final result = Overview.calculate([
        row('transactions', 'old', {
          'kind': 'income',
          'amountAgorot': 1000,
          'occurredAt': '2026-11-01',
        }),
        row('credit_purchases', 'purchase', {
          'amountAgorot': 5000,
          'purchasedAt': date,
        }),
        row('installment_payments', 'payment', {'amountAgorot': 5000}),
        row('historical_correction', 'correction', {
          'kind': 'expense',
          'previousAgorot': 100,
          'correctedAgorot': 200,
          'recordedAt': date,
        }),
      ], now);
      expect(result.total.agorot, -4100);
      expect(result.income.agorot, 0);
      expect(result.used.agorot, 5000);
      expect(result.wealthChange.agorot, -5100);
    },
  );
}
