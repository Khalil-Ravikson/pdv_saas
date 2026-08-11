import 'package:flutter_test/flutter_test.dart';
import 'package:pdv_saas/features/sales/application/sales_authorization.dart';

void main() {
  group('canCancelSale', () {
    test('owner pode cancelar venda de outro usuário', () {
      expect(
        canCancelSale(
          isOwner: true,
          currentUserId: 'owner-1',
          saleCreatedBy: 'employee-1',
        ),
        isTrue,
      );
    });

    test('não-owner pode cancelar a própria venda', () {
      expect(
        canCancelSale(
          isOwner: false,
          currentUserId: 'employee-1',
          saleCreatedBy: 'employee-1',
        ),
        isTrue,
      );
    });

    test('não-owner não pode cancelar venda de outro', () {
      expect(
        canCancelSale(
          isOwner: false,
          currentUserId: 'employee-1',
          saleCreatedBy: 'other-employee',
        ),
        isFalse,
      );
    });
  });
}
