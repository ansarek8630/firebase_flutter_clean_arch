import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_flutter_clean_arch/features/masters/data/firestore_master_repository.dart';
import 'package:firebase_flutter_clean_arch/features/masters/domain/entities/entities.dart';

void main() {
  test('item inventory settings survive Firestore mapping', () {
    const item = Item(
      code: 'ITEM-1',
      description: 'Sample',
      unit: 'PCS',
      cost: 4,
      price: 8,
      stockTracked: true,
      stockOnHand: 12,
      reorderLevel: 3,
    );

    final restored = itemFromMap(item.code, itemToMap(item));

    expect(restored.stockTracked, isTrue);
    expect(restored.stockOnHand, 12);
    expect(restored.reorderLevel, 3);
  });

  test('legacy items remain untracked with zero stock', () {
    final item = itemFromMap('LEGACY', {'description': 'Old item'});

    expect(item.stockTracked, isFalse);
    expect(item.stockOnHand, 0);
    expect(item.reorderLevel, 0);
  });
}
