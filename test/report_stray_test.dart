import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shelter/core/constants/app_assets.dart';
import 'package:shelter/data/models/shelter_request.dart';
import 'package:shelter/data/services/photo_service.dart';

import 'helpers.dart';

/// "Takes" a photo without a real camera.
class FakePhotoService extends PhotoService {
  @override
  Future<String?> pick(ImageSource source) async => AppAssets.strayCat;
}

void main() {
  testWidgets('A stray report needs a photo, a type and a place, then it is saved', (tester) async {
    final repository = await startApp(tester, loginAs: 'sara@email.com', photos: FakePhotoService());
    await openRoute(tester, '/report-stray');

    await tapText(tester, 'Submit Report');
    expect(find.text('Please add a photo'), findsOneWidget);
    expect(find.text('Location is required'), findsOneWidget);

    await tapText(tester, 'Upload Photo');
    await tapText(tester, 'Take a photo');
    await tapText(tester, 'Select type');
    await tapText(tester, 'Cat');
    await tapText(tester, 'Select condition');
    await tapText(tester, 'Injured');
    await fillField(tester, 'Enter location', 'Nasr City');
    expect(find.text('Please add a photo'), findsNothing);
    expect(find.text('Location is required'), findsNothing);
    await tapText(tester, 'Submit Report');
    expect(find.text('Request Submitted!'), findsOneWidget);

    final report = await tester.runAsync(() async {
      final user = await repository.getSavedUser();
      return (await repository.getRequests(user!)).single;
    });
    expect(report!.type, RequestType.rescue);
    expect(report.title, 'Stray cat report');
    expect(report.animalCondition, 'Injured');
    expect(report.location, 'Nasr City');
    expect(report.imagePath, AppAssets.strayCat);
  });
}
