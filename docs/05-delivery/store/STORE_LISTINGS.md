# AVENOR Mobile — Store Listings & Screenshot Specification (M5-05)

> Copy follows `DESIGN_SYSTEM.md` §10, `frontend-design` (plain voice, verb + object, no hype/cliché), and `taste-skill` translation (`UI_SKILLS_PLAYBOOK.md` §4: show the real thing, realistic Indonesian residential data, equal edges, no captions under thumbnails).

---

## 1. AVENOR Field (`id.avenor.field`)

| Field | English (`en`) | Bahasa Indonesia (`id`) |
|---|---|---|
| **App Name** (≤ 30 chars) | `AVENOR Field` | `AVENOR Field` |
| **Subtitle / Short Description** (≤ 80 chars) | `Offline-first building inspections, defect repairs, and unit handover.` | `Inspeksi gedung offline-first, perbaikan defek, dan serah terima unit.` |
| **Category** | Business / Productivity | Bisnis / Produktivitas |
| **Age Rating** | 4+ / Everyone | 4+ / Semua Umur |

### Full Description (`en`)
AVENOR Field is the site-ready mobile app for building inspectors, repair contractors, and unit owners during property quality assurance and digital handover.

**For Inspectors**
- Complete versioned inspection checklists offline in basements and towers with no signal.
- Record defects with photos, vector annotations (arrows, circles, text) without altering original images, and floor-plan pins.
- Compare before-and-after repair photos side by side and verify or reject with a reason.

**For Contractors**
- View assigned repair tasks sorted by SLA deadline.
- Log repair progress, capture after-photos with optional ghost overlay alignment, and submit for verification.

**For Unit Owners**
- Review approved inspection summaries and defect resolution status for your unit.
- Accept or reject handover online with drawn signature capture and download verifiable handover PDFs.

**Built for site conditions**
- Encrypted local database (SQLCipher) with honest sync badges and Sync Center for pending, failed, and conflicting changes.
- Automatic background sync and conflict resolution when signal returns.
- Supports Bahasa Indonesia and English, light and dark themes, phones and tablets.

*Requires an organization account invited by your Project Manager.*

### Full Description (`id`)
AVENOR Field adalah aplikasi lapangan untuk inspektor bangunan, kontraktor perbaikan, dan pemilik unit dalam proses inspeksi kualitas serta serah terima digital.

**Untuk Inspektor**
- Kerjakan checklist inspeksi secara offline di basement atau lantai tinggi tanpa sinyal.
- Laporkan defek lengkap dengan foto, anotasi vektor (tanpa mengubah foto asli), dan pin lokasi pada denah lantai.
- Bandingkan foto sebelum dan sesudah perbaikan secara berdampingan untuk verifikasi atau penolakan dengan alasan.

**Untuk Kontraktor**
- Pantau tugas perbaikan berdasarkan tenggat SLA.
- Catat progres perbaikan, ambil foto sesudah dengan panduan *ghost overlay*, dan ajukan verifikasi.

**Untuk Pemilik Unit**
- Tinjau ringkasan inspeksi yang telah disetujui serta status perbaikan defek unit Anda.
- Terima atau tolak serah terima secara online dengan tanda tangan gambar dan unduh dokumen PDF yang dapat diverifikasi via QR.

**Dirancang untuk kondisi lapangan**
- Basis data lokal terenkripsi (SQLCipher) dengan status sinkronisasi yang transparan di Sync Center.
- Sinkronisasi latar belakang otomatis dan resolusi konflik saat koneksi kembali.
- Mendukung Bahasa Indonesia dan Inggris, mode terang/gelap, ponsel dan tablet.

*Memerlukan akun organisasi yang diundang oleh Project Manager Anda.*

---

## 2. AVENOR Admin (`id.avenor.admin`)

| Field | English (`en`) | Bahasa Indonesia (`id`) |
|---|---|---|
| **App Name** (≤ 30 chars) | `AVENOR Admin` | `AVENOR Admin` |
| **Subtitle / Short Description** (≤ 80 chars) | `Project setup, SLA monitoring, defect assignment, and handover approval.` | `Pengaturan proyek, pemantauan SLA, penugasan defek, dan persetujuan serah terima.` |
| **Category** | Business | Bisnis |
| **Age Rating** | 4+ / Everyone | 4+ / Semua Umur |

### Full Description (`en`)
AVENOR Admin puts full building QA and handover operations in the hands of Project Managers and Organization Admins on phones and tablets.

- **Property & Templates:** Set up buildings, floors, bulk units with dry-run preview, floor plans, unit QR codes, and versioned conditional inspection templates.
- **Defect & SLA Control:** Filter defects by severity, status, contractor, or overdue state; bulk-assign repairs; configure severity SLA hours and L1–L3 escalation rules.
- **Analytics & Audit:** Track inspection completion, overdue defects, and contractor SLA compliance; inspect full project audit logs with state transitions and field diffs.
- **Digital Handover:** Monitor unit eligibility, review blocking reasons, approve handovers, and issue server-generated PDF documents with public QR verification.

*Requires a Project Manager or Organization Admin account.*

### Full Description (`id`)
AVENOR Admin menghadirkan kendali penuh operasional inspeksi bangunan dan serah terima bagi Project Manager dan Organization Admin di ponsel maupun tablet.

- **Properti & Template:** Kelola gedung, lantai, pembuatan unit massal dengan pratinjau *dry-run*, denah lantai, kode QR unit, serta template inspeksi berversi dengan item kondisional.
- **Kendali Defek & SLA:** Filter defek berdasarkan tingkat keparahan, status, kontraktor, atau keterlambatan; tugaskan perbaikan massal; atur SLA dan aturan eskalasi L1–L3.
- **Analitik & Audit:** Pantau progres inspeksi, defek terlambat, kepatuhan SLA kontraktor, serta log audit proyek lengkap dengan perubahan status dan perbedaan field.
- **Serah Terima Digital:** Pantau kelayakan unit, tinjau alasan penghambat, setujui serah terima, dan terbitkan dokumen PDF resmi dengan verifikasi QR.

*Memerlukan akun Project Manager atau Organization Admin.*

---

## 3. Realistic Screenshot Shot List (`taste-skill` translation)

All store screenshots MUST be captured from real rendered screens (never mockups with lorem ipsum or abstract illustrations), using realistic Indonesian residential fixtures (`Menara Menteng`, `Tower A`, `Unit A-1203`, `Kamar mandi 1`, `"Retak rambut pada keramik dinding kamar mandi, 30 cm"`).

### Framing & Visual Rules
- Ground: AVENOR Limestone `#F4F0E8` (light) or Warm Charcoal `#1D1A18` (dark); never generic gradient blobs or tilted 3D phone mockups.
- Equal left/right framing edges; max 1 short headline above the device frame (plain verb + noun, sentence case, no ALL-CAPS eyebrows).
- Capture sets for:
  - **iOS:** 6.7" iPhone (1290×2796), 6.5" iPhone (1284×2778), 12.9" iPad Pro (2048×2732)
  - **Android:** Phone 9:16 (1080×1920), 7" Tablet (1200×1920), 10" Tablet (1600×2560)

### AVENOR Field — 6 Shots
1. **Inspector Today (`F-INS-01`):** Scheduled units `A-1203`, `A-1204`, `B-0802` with `KProgressRuler` and honest sync indicator.
2. **Offline Checklist (`F-INS-03`):** Room `"Kamar mandi 1"`, `KAnswerControl` (Pass / Fail / N/A) with `"Report defect"` prompt on failed item.
3. **Photo Annotation & Floor Plan Pin (`F-EVD-02` / `F-LOC-01`):** Real tile/wall finish photo with crisp vector arrow annotation (original untouched) and severity pin on 2BR floor plan.
4. **Before / After Verification (`F-VER-02`):** Side-by-side comparison of bathroom wall repair with `Verify` / `Reject` actions.
5. **Sync Center & Conflict Resolution (`F-SYN-01` / `F-SYN-02`):** Transparent pending queue + field-by-field server comparison.
6. **Digital Handover Signing (`F-HND-03`):** Clean `"Signature"` pad with signer identity, document hash context, and verified PDF preview.

### AVENOR Admin — 5 Shots
1. **PM Overview (`A-HOME-01`, Tablet Landscape):** Building & date filters, real backend aggregate tiles linking to filtered lists.
2. **Defects Triage & Escalation (`A-DEF-01`):** Filtered defect list with severity icons + `L1`/`L2` escalation badges and bulk assign.
3. **Contractor Performance Analytics (`A-ANL-01`, Tablet):** SLA compliance table with `KProgressRuler` bars and drill-down.
4. **Handover Board & Eligibility (`A-HND-01` / `A-HND-02`):** Unit readiness with server-computed blocking reasons.
5. **Project Audit Log (`A-AUD-01`, Expanded `ListDetailLayout`):** Actor, resource, `from_state → to_state` chips, and field diff panel.
