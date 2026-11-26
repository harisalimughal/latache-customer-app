import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:latache/Home/widgets/brand_top_bar.dart';
import 'package:latache/Utils/app_spinner.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/services/invoice_service.dart';
import 'package:printing/printing.dart';

/// An invoice or payment receipt, opened from its card in the chat: the PDF
/// itself, ready to share (WhatsApp, email, Files) or print.
class InvoicePdfScreen extends StatefulWidget {
  const InvoicePdfScreen({
    super.key,
    required this.invoiceId,
    required this.title,
    this.number = '',
    this.service = const InvoiceService(),
  });

  final String invoiceId;
  final String title;

  /// The document's own number; names the shared file.
  final String number;
  final InvoiceService service;

  static Future<void> open(
    BuildContext context, {
    required String invoiceId,
    required String title,
    String number = '',
  }) => Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(
      builder: (_) =>
          InvoicePdfScreen(invoiceId: invoiceId, title: title, number: number),
    ),
  );

  @override
  State<InvoicePdfScreen> createState() => _InvoicePdfScreenState();
}

class _InvoicePdfScreenState extends State<InvoicePdfScreen> {
  Future<Uint8List>? _pdf;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Starts the download, then shows it loading. The block body matters:
  /// `setState` must not be handed back the Future it is given.
  void _load() {
    final Future<Uint8List> pdf = widget.service.pdf(widget.invoiceId);
    setState(() {
      _pdf = pdf;
    });
  }

  String get _fileName {
    final String base = widget.number.trim().isEmpty
        ? 'latache-${widget.invoiceId}'
        : widget.number.trim();
    return '${base.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '-')}.pdf';
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColor.page,
      body: Column(
        children: [
          BrandTopBar(title: widget.title),
          Expanded(
            child: FutureBuilder<Uint8List>(
              future: _pdf,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.description_outlined,
                            size: 40,
                            color: AppColor.textSecondary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            text.invoiceOpenFailed,
                            textAlign: TextAlign.center,
                            style: AppFonts.body(
                              fontSize: 14,
                              color: AppColor.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextButton(
                            onPressed: _load,
                            child: Text(
                              text.actionRetry,
                              style: AppFonts.body(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColor.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                final Uint8List? bytes = snapshot.data;
                if (bytes == null) {
                  return const Center(
                    child: SizedBox(width: 44, height: 44, child: AppSpinner()),
                  );
                }
                return PdfPreview(
                  build: (_) async => bytes,
                  pdfFileName: _fileName,
                  canChangePageFormat: false,
                  canChangeOrientation: false,
                  canDebug: false,
                  loadingWidget: const Center(
                    child: SizedBox(width: 44, height: 44, child: AppSpinner()),
                  ),
                  pdfPreviewPageDecoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x22000000),
                        blurRadius: 12,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  scrollViewDecoration: BoxDecoration(color: AppColor.page),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
