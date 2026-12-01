import 'dart:convert';
import 'dart:typed_data';

import 'package:avenor/core/config/app_config.dart';
import 'package:avenor/core/domain/app_failure.dart';
import 'package:avenor/core/domain/result.dart';
import 'package:avenor/core/network/connectivity_guard.dart';
import 'package:avenor/core/services/deep_link_router.dart';
import 'package:avenor/design_system/components/k_signature_pad.dart';
import 'package:avenor/design_system/theme/avenor_theme.dart';
import 'package:avenor/features/documents/data/repositories/document_repository_impl.dart';
import 'package:avenor/features/documents/domain/entities/document_models.dart';
import 'package:avenor/features/documents/presentation/shared/document_verify_page.dart';
import 'package:avenor/features/handover/data/repositories/handover_repository_impl.dart';
import 'package:avenor/features/handover/domain/entities/handover_models.dart';
import 'package:avenor/features/handover/domain/state_machine/handover_state_machine.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide Response;

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.handler);

  final ResponseBody Function(RequestOptions options) handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonBody(Map<String, dynamic> map, {int status = 200}) {
  return ResponseBody.fromString(
    jsonEncode(map),
    status,
    headers: {
      Headers.contentTypeHeader: ['application/json'],
    },
  );
}

Map<String, dynamic> _handoverJson({
  String status = 'eligible',
  bool passed = true,
  List<String> reasons = const [],
}) =>
    {
      'id': 'hnd-1',
      'project_id': 'prj-1',
      'unit_id': 'unit-1',
      'status': status,
      'eligibility': {'passed': passed, 'reasons': reasons},
      'checklist': [
        {
          'id': 'keys',
          'label': 'Keys handed over (3 sets)',
          'done': true,
          'note': '3 sets signed',
        },
      ],
      'opened_by': 'usr-pm',
      'approvals': [
        {
          'id': 'apr-1',
          'approver_role': 'inspector',
          'decision': 'approved',
          'decided_by': 'usr-insp',
          'signed_at': '2026-12-01T10:00:00Z',
          'created_at': '2026-12-01T10:00:00Z',
        },
      ],
      'allowed_actions': const <String>[],
      'created_at': '2026-12-01T09:00:00Z',
      'updated_at': '2026-12-01T10:00:00Z',
      'version': 2,
    };

void main() {
  tearDown(() {
    Get.reset();
  });

  group('Phase 3 Handover State Machine (M3-01..04)', () {
    test('enforces Inspector -> PM -> Owner order and permissions', () {
      final eligible = Handover.fromJson(_handoverJson(status: 'eligible'));
      expect(
        HandoverStateMachine.allowedActions(
          handover: eligible,
          canPermission: (p, _) => p == 'handover.approve.inspector',
        ),
        ['approve_inspector'],
      );
      expect(
        HandoverStateMachine.allowedActions(
          handover: eligible,
          canPermission: (p, _) => p == 'handover.approve.pm',
        ),
        isEmpty,
      );

      final inspApproved =
          Handover.fromJson(_handoverJson(status: 'inspector_approved'));
      expect(
        HandoverStateMachine.allowedActions(
          handover: inspApproved,
          canPermission: (p, _) => p == 'handover.approve.pm',
        ),
        ['approve_pm'],
      );

      final ownerReview =
          Handover.fromJson(_handoverJson(status: 'owner_review'));
      expect(
        HandoverStateMachine.allowedActions(
          handover: ownerReview,
          canPermission: (p, _) => p == 'handover.owner.decide',
          isUnitOwner: false,
        ),
        isEmpty,
      );
      expect(
        HandoverStateMachine.allowedActions(
          handover: ownerReview,
          canPermission: (p, _) => p == 'handover.owner.decide',
          isUnitOwner: true,
        ),
        ['accept', 'reject'],
      );

      final rejected =
          Handover.fromJson(_handoverJson(status: 'owner_rejected'));
      expect(
        HandoverStateMachine.allowedActions(
          handover: rejected,
          canPermission: (p, _) => p == 'handover.prepare',
        ),
        ['resume'],
      );

      final completed = Handover.fromJson(_handoverJson(status: 'completed'));
      expect(
        HandoverStateMachine.canEditChecklist(
          completed,
          canPermission: (_, _) => true,
        ),
        isFalse,
      );
    });
  });

  group('Phase 3 Real API Repositories (M3-01..06)', () {
    test('HandoverRepository sends Idempotency-Key and expected_status',
        () async {
      final adapter = _StubAdapter((opts) {
        if (opts.path == '/v1/units/unit-1/handover' &&
            opts.method == 'POST') {
          return _jsonBody({'data': _handoverJson(status: 'preparing')},
              status: 201);
        }
        if (opts.path == '/v1/handovers/hnd-1/checklist/keys' &&
            opts.method == 'PUT') {
          return _jsonBody({'data': _handoverJson(status: 'eligible')});
        }
        if (opts.path == '/v1/handovers/hnd-1/transitions' &&
            opts.method == 'POST') {
          final body = opts.data as Map<String, dynamic>;
          expect(body['action'], 'accept');
          expect(body['expected_status'], 'owner_review');
          expect(body['document_version_id'], 'ver-2');
          expect((body['signature'] as Map)['image_png_base64'], 'iVBORw0KGgo=');
          return _jsonBody({'data': _handoverJson(status: 'accepted')});
        }
        return _jsonBody({'error': {'code': 'NOT_FOUND'}}, status: 404);
      });

      final dio = Dio(BaseOptions(baseUrl: 'https://api.staging.avenor.id'))
        ..httpClientAdapter = adapter;
      final repo = HandoverRepositoryImpl(dio);

      final opened = await repo.openHandover(
        unitId: 'unit-1',
        id: 'hnd-1',
        checklist: Handover.defaultChecklist(),
      );
      expect(opened, isA<Ok<Handover>>());
      expect(adapter.requests.last.headers['Idempotency-Key'], isNotEmpty);

      final updated = await repo.updateChecklistItem(
        handoverId: 'hnd-1',
        itemKey: 'keys',
        done: true,
        note: '3 sets',
      );
      expect((updated as Ok<Handover>).value.status, HandoverStatus.eligible);

      final accepted = await repo.transitionHandover(
        handoverId: 'hnd-1',
        action: HandoverAction.accept,
        expectedStatus: HandoverStatus.ownerReview,
        documentVersionId: 'ver-2',
        signaturePngBase64: 'iVBORw0KGgo=',
      );
      expect((accepted as Ok<Handover>).value.status, HandoverStatus.accepted);
    });

    test('DocumentRepository polls pending -> ready, downloads PDF, verifies QR',
        () async {
      var pollCount = 0;
      final adapter = _StubAdapter((opts) {
        if (opts.path == '/v1/documents/generate' && opts.method == 'POST') {
          return _jsonBody(
            {
              'data': {
                'document_id': 'doc-1',
                'version_id': 'ver-1',
                'version_no': 1,
                'number': 'AVN/HND/2026/000001',
                'status': 'pending',
              },
            },
            status: 202,
          );
        }
        if (opts.path == '/v1/documents/doc-1' && opts.method == 'GET') {
          pollCount++;
          final status = pollCount < 2 ? 'pending' : 'ready';
          return _jsonBody({
            'data': {
              'id': 'doc-1',
              'project_id': 'prj-1',
              'doc_type': 'handover_report',
              'resource_type': 'handover',
              'resource_id': 'hnd-1',
              'number': 'AVN/HND/2026/000001',
              'created_at': '2026-12-01T10:00:00Z',
              'latest_version': {
                'id': 'ver-1',
                'version_no': 1,
                'status': status,
                'qr_token': 'qr-tok-99',
                'sha256': 'abcd1234',
                'requested_by': 'usr-pm',
                'created_at': '2026-12-01T10:00:00Z',
                if (status == 'ready')
                  'download_url':
                      'https://api.staging.avenor.id/v1/files/f-1?sig=ok',
              },
              'versions': [
                {
                  'id': 'ver-1',
                  'version_no': 1,
                  'status': status,
                  'qr_token': 'qr-tok-99',
                  'sha256': 'abcd1234',
                  'requested_by': 'usr-pm',
                  'created_at': '2026-12-01T10:00:00Z',
                  if (status == 'ready')
                    'download_url':
                        'https://api.staging.avenor.id/v1/files/f-1?sig=ok',
                },
              ],
            },
          });
        }
        if (opts.path.contains('/v1/files/f-1')) {
          expect(opts.headers['Authorization'], isNull);
          return ResponseBody.fromBytes(
            utf8.encode('%PDF-1.4\n%%EOF'),
            200,
            headers: {
              Headers.contentTypeHeader: ['application/pdf'],
            },
          );
        }
        if (opts.path == '/v1/documents/verify/qr-tok-99') {
          expect(opts.headers['Authorization'], isNull);
          return _jsonBody({
            'data': {
              'number': 'AVN/HND/2026/000001',
              'doc_type': 'handover_report',
              'version_no': 1,
              'status': 'ready',
              'is_current': true,
              'issued_at': '2026-12-01T10:05:00Z',
              'project_code': 'AVN-01',
              'unit_code': 'A-1203',
              'sha256': 'abcd1234',
            },
          });
        }
        return _jsonBody({'error': {'code': 'NOT_FOUND'}}, status: 404);
      });

      final dio = Dio(BaseOptions(baseUrl: 'https://api.staging.avenor.id'))
        ..httpClientAdapter = adapter;
      final repo = DocumentRepositoryImpl(dio);

      final gen = await repo.generateDocument(
        docType: DocumentType.handoverReport,
        resourceType: 'handover',
        resourceId: 'hnd-1',
      );
      expect((gen as Ok<GenerateDocumentAccepted>).value.status,
          DocumentVersionStatus.pending);

      final ready = await repo.pollUntilReady(
        'doc-1',
        versionId: 'ver-1',
        interval: Duration.zero,
        maxAttempts: 3,
      );
      final doc = (ready as Ok<DocumentItem>).value;
      expect(doc.latestVersion!.status, DocumentVersionStatus.ready);
      expect(pollCount, 2);

      final pdfRes = await repo.downloadPdfBytes(doc.latestVersion!.downloadUrl!);
      final bytes = (pdfRes as Ok<Uint8List>).value;
      expect(utf8.decode(bytes.sublist(0, 5)), '%PDF-');

      final verRes = await repo.verifyByQrToken('qr-tok-99');
      final verified = (verRes as Ok<DocumentVerifyResult>).value;
      expect(verified.isCurrent, isTrue);
      expect(verified.unitCode, 'A-1203');

      final missing = await repo.verifyByQrToken('nonexistent');
      expect((missing as Err<DocumentVerifyResult>).failure,
          isA<NotFoundFailure>());
    });
  });

  group('Phase 3 Signature Pad & QR Verify Widgets (M3-02, M3-06)', () {
    testWidgets('KSignaturePad draws, undoes, exports PNG <= 200 KB, respects offline',
        (tester) async {
      final ctrl = KSignatureController();
      addTearDown(ctrl.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: AvenorTheme.light(),
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: KSignaturePad(
                controller: ctrl,
                signerName: 'Budi Santoso',
                documentContext: 'AVN/HND/2026/000001 · v1',
                isOnline: true,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Signature'), findsOneWidget);
      expect(find.text('Budi Santoso'), findsOneWidget);
      expect(find.text('AVN/HND/2026/000001 · v1'), findsOneWidget);
      expect(find.textContaining('certified'), findsNothing);

      ctrl.startStroke(const Offset(20, 40));
      ctrl.appendPoint(const Offset(120, 60));
      await tester.pump();
      expect(ctrl.hasSignature, isTrue);

      final pngBytes = await tester.runAsync(() => ctrl.exportPngBytes());
      expect(pngBytes, isNotNull);
      expect(pngBytes!.length, lessThan(200 * 1024));
      // PNG magic bytes: 89 50 4E 47
      expect(pngBytes.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]);

      ctrl.undo();
      await tester.pump();
      expect(ctrl.isEmpty, isTrue);

      // Offline state
      await tester.pumpWidget(
        MaterialApp(
          theme: AvenorTheme.light(),
          home: Scaffold(
            body: KSignaturePad(
              controller: ctrl,
              signerName: 'Budi Santoso',
              isOnline: false,
            ),
          ),
        ),
      );
      expect(find.text('Connect to the internet to sign'), findsWidgets);
    });

    test('DeepLinkRouter resolves /l/verify/{qrToken} and handover links', () {
      final verifyDec = DeepLinkRouter.resolveUri(
        Uri.parse('https://app.avenor.id/l/verify/qr-tok-99'),
        flavor: AppFlavor.field,
      );
      expect(verifyDec, isA<OpenRouteDecision>());
      expect((verifyDec as OpenRouteDecision).route, '/verify/qr-tok-99');

      expect(
        DocumentVerifyController.extractToken(
          'https://app.avenor.id/l/verify/qr-tok-99',
        ),
        'qr-tok-99',
      );
    });

    test('OnlineStatusChecker uses injectable override', () async {
      final offline = OnlineStatusChecker(overrideCheck: () async => false);
      expect(await offline.isOnline(), isFalse);
      final online = OnlineStatusChecker(overrideCheck: () async => true);
      expect(await online.isOnline(), isTrue);
    });
  });
}
