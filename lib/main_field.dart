import 'app/field/field_pages.dart';
import 'bootstrap/bootstrap.dart';
import 'core/config/app_config.dart';

Future<void> main() => bootstrap(
      AppFlavor.field,
      pages: FieldPages.pages,
    );
