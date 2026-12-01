import 'app/admin/admin_pages.dart';
import 'bootstrap/bootstrap.dart';
import 'core/config/app_config.dart';

Future<void> main() => bootstrap(
      AppFlavor.admin,
      pages: AdminPages.pages,
    );
