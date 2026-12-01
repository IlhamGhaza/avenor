import 'bootstrap/bootstrap.dart';
import 'core/config/app_config.dart';
import 'dev/component_gallery_page.dart';
import 'dev/fake_remote_data_source.dart';

Future<void> main() => bootstrap(
      AppFlavor.field,
      remoteAdapterOverride: FakeRemoteDataSource(),
      devHomeBuilder: (onToggleTheme, isDark) => ComponentGalleryPage(
        onToggleTheme: onToggleTheme,
        isDarkMode: isDark,
        variantLabel: 'fieldDevFake',
      ),
    );
