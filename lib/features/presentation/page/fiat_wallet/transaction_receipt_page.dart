import 'dart:developer';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../consts.dart';
import '../../../data/models/get_transaction_model.dart' as Transaction;
import '../../widgets/widgets.dart';

class TransactionReceiptPage extends StatefulWidget {
  final Transaction.Transaction transaction;

  const TransactionReceiptPage({super.key, required this.transaction});

  @override
  State<TransactionReceiptPage> createState() => _TransactionReceiptPageState();
}

class _TransactionReceiptPageState extends State<TransactionReceiptPage> {
  final GlobalKey _receiptKey = GlobalKey();
  bool _isProcessing = false;

  Transaction.Transactions? get tx => widget.transaction.transactions;

  String _formatDate(DateTime? date) {
    if (date == null) return '--';
    return DateFormat('EEEE, dd MMM yyyy • hh:mm a').format(date.toLocal());
  }

  Color _statusColor(String type) {
    return type.toUpperCase() == 'DEBIT' ? redColor : greenColor;
  }

  Future<Uint8List?> _captureReceipt() async {
    try {
      final boundary = _receiptKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return null;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (e) {
      log('Receipt capture error: $e');
      return null;
    }
  }

  Future<File?> _saveReceipt() async {
    final bytes = await _captureReceipt();
    if (bytes == null) {
      ErrorSnackbar.show(context, 'Unable to capture receipt. Please retry.');
      return null;
    }

    final baseDir = await getTemporaryDirectory();
    final receiptDir = Directory('${baseDir.path}/Gonana Receipts');
    if (!await receiptDir.exists()) {
      await receiptDir.create(recursive: true);
    }
    final file = File(
        '${receiptDir.path}/receipt_${widget.transaction.id ?? DateTime.now().millisecondsSinceEpoch}.png');
    await file.writeAsBytes(bytes);
    return file;
  }

  Future<void> _shareReceipt() async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);
    try {
      final file = await _saveReceipt();
      if (file != null) {
        try {
          await Share.shareXFiles(
            [XFile(file.path)],
            text: 'Gonana transaction receipt',
          );
        } on MissingPluginException {
          try {
            await Share.shareFiles(
              [file.path],
              text: 'Gonana transaction receipt',
            );
          } on MissingPluginException {
            ErrorSnackbar.show(context,
                'Sharing plugin not available. Please rebuild the mobile app after running flutter clean & flutter pub get.');
          }
        }
      }
    } catch (e) {
      ErrorSnackbar.show(
          context, 'Unable to share receipt${kDebugMode ? ': $e' : '.'}');
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final type = (tx?.type ?? 'N/A').toUpperCase();
    final amount = tx?.amountSettled ?? tx?.amountSent ?? 0;
    final amountText = 'NGN ${NumberFormat('#,##0.00').format(amount)}';
    final date = tx?.time ?? widget.transaction.createdAt;

    return Scaffold(
      backgroundColor: const Color(0xffF1F1F1),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Transaction Receipt',
          style: TextStyle(
            color: Color(0xff1A1A1A),
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xff1A1A1A)),
          onPressed: () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Column(
          children: [
            RepaintBoundary(
              key: _receiptKey,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Column(
                        children: [
                          Image.asset(
                            'assets/images/whit1.png',
                            height: 70,
                            color: greenColor,
                          ),
                          const SizedBox(height: 20),
                          Icon(
                            type == 'DEBIT'
                                ? Icons.south_east_rounded
                                : Icons.north_east_rounded,
                            color: _statusColor(type),
                            size: 48,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            type,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: _statusColor(type),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            amountText,
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: Color(0xff1A1A1A),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    _ReceiptRow(
                      label: 'Narration',
                      value: tx?.narration?.isNotEmpty == true
                          ? tx!.narration!
                          : 'N/A',
                    ),
                    _ReceiptRow(
                      label: 'Session ID',
                      value: tx?.sessionId ?? 'N/A',
                    ),
                    _ReceiptRow(
                      label: 'Transaction ID',
                      value: tx?.id ?? widget.transaction.id ?? 'N/A',
                    ),
                    _ReceiptRow(
                      label: 'Date & Time',
                      value: _formatDate(date),
                    ),
                    _ReceiptRow(
                      label: 'Amount Sent',
                      value: tx?.amountSent != null
                          ? 'NGN ${NumberFormat('#,##0.00').format(tx!.amountSent)}'
                          : 'N/A',
                    ),
                    _ReceiptRow(
                      label: 'Amount Settled',
                      value: amountText,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _ActionButton(
                    icon: Icons.share_rounded,
                    label: 'Share',
                    isLoading: _isProcessing,
                    onTap: _shareReceipt,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  final String label;
  final String value;

  const _ReceiptRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Color(0xff6A6D75),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xff1A1A1A),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isLoading;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.isLoading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xff178154),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: isLoading ? null : onTap,
        icon: Icon(icon, color: Colors.white),
        label: isLoading
            ? const SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }
}
