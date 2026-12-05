import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/catalogue/catalogue_model.dart';
import 'package:travel_planner/features/catalogue/fake_country_repository.dart';

void main() {
  test('load → items from the repository', () async {
    final model = CatalogueModel(FakeCountryRepository());
    await model.load();
    expect((model.items.length, model.loading, model.error), (4, false, null));
  });

  test('load → NoConnection sets error and clears loading', () async {
    final model = CatalogueModel(FakeCountryRepository(fail: true));
    await model.load();
    expect(model.error, isA<NoConnectionException>());
    expect(model.loading, isFalse);
  });

  test('default region filters the list', () async {
    final model = CatalogueModel(FakeCountryRepository(), region: 'Asia');
    await model.load();
    expect(model.items.map((c) => c.code), ['KZ', 'JP']);
  });

  test('disposed mid-flight → answer ignored, no exception', () async {
    final model = CatalogueModel(
      FakeCountryRepository(delay: const Duration(milliseconds: 10)),
    );
    final pending = model.load();
    model.dispose();
    await expectLater(pending, completes);
  });
}
