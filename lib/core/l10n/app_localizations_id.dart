// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitleField => 'AVENOR Field';

  @override
  String get appTitleAdmin => 'AVENOR Admin';

  @override
  String get retry => 'Coba lagi';

  @override
  String get cancel => 'Batal';

  @override
  String get syncLocalOnly => 'Draf di ponsel ini';

  @override
  String get syncPending => 'Menunggu sinkron';

  @override
  String get syncSyncing => 'Menyinkronkan';

  @override
  String get syncSynced => 'Tersinkron';

  @override
  String get syncFailed => 'Gagal sinkron, ketuk untuk detail';

  @override
  String get syncConflict => 'Perlu keputusan Anda';

  @override
  String get msgSavedOnPhone => 'Tersimpan di ponsel ini';

  @override
  String get msgSyncCompleted => 'Sinkronisasi selesai';

  @override
  String get msgInspectionSubmitted => 'Inspeksi dikirim';

  @override
  String get msgRepairVerified => 'Perbaikan diverifikasi';

  @override
  String get msgRepairRejected => 'Perbaikan ditolak';

  @override
  String get msgHandoverOpened => 'Serah terima dibuka';

  @override
  String get msgHandoverApproved => 'Serah terima disetujui';

  @override
  String get msgHandoverAccepted => 'Serah terima unit diterima';

  @override
  String get msgHandoverRejected => 'Serah terima ditolak';

  @override
  String get msgHandoverResumed => 'Persiapan serah terima dilanjutkan';

  @override
  String get msgDocumentReady => 'Dokumen siap';

  @override
  String get msgDocumentDownloaded => 'PDF tersimpan di perangkat';

  @override
  String get msgActionFailed => 'Tindakan tidak dapat diproses. Coba lagi.';

  @override
  String get errNetwork =>
      'Anda sedang offline. Pekerjaan tersimpan di ponsel ini dan akan disinkronkan saat online.';

  @override
  String get errUnauthenticated =>
      'Sesi Anda berakhir. Masuk kembali untuk melanjutkan.';

  @override
  String get errInvalidCredentials => 'Email atau kata sandi salah.';

  @override
  String get errForbidden => 'Anda tidak memiliki izin untuk tindakan ini.';

  @override
  String get errNotFound => 'Data ini sudah tidak tersedia.';

  @override
  String get errValidation => 'Periksa bagian yang ditandai lalu coba lagi.';

  @override
  String get errConflict =>
      'Data ini telah berubah di server. Tinjau versi terbaru.';

  @override
  String get errRateLimited =>
      'Terlalu banyak permintaan. Tunggu sebentar lalu coba lagi.';

  @override
  String get errUpdateRequired =>
      'Perbarui aplikasi AVENOR untuk melanjutkan. Data yang menunggu sinkron tetap aman di ponsel ini.';

  @override
  String get errStorage =>
      'Gagal menyimpan data di ponsel ini. Periksa ruang penyimpanan.';

  @override
  String get errServer => 'Terjadi kendala pada server. Coba lagi.';

  @override
  String errServerWithRef(String ref) {
    return 'Terjadi kendala pada server. Coba lagi. (Ref $ref)';
  }

  @override
  String get inboxTitle => 'Kotak masuk';

  @override
  String get resolveConflictTitle => 'Selesaikan konflik';

  @override
  String get prepareOfflineTitle => 'Siapkan mode offline';

  @override
  String get floorPlansTitle => 'Denah lantai';

  @override
  String get scanUnitQrTitle => 'Pindai QR unit';

  @override
  String get biometricUnlockTitle => 'Kunci biometrik';

  @override
  String get deviceReportedLabel => 'Dilaporkan perangkat';
}
