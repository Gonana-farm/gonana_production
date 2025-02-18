import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gonana/consts.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';
import '../../../data/models/get_transaction_model.dart';

class ReceiptScreen extends StatefulWidget {
  final dynamic transaction;
  final bool crypto;

  ReceiptScreen({required this.transaction, this.crypto = false});

  @override
  State<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends State<ReceiptScreen> {
  final GlobalKey _globalKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('View Transaction'),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.black),
      ),
      body: Column(
        // mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: RepaintBoundary(
                key: _globalKey,
                child: Container(
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                            child: Center(
                                child: Image.asset(
                          'assets/images/whit1.png',
                          color: greenColor,
                        ))),
                        sizeVer(20),
                        Text(
                          ' ${widget.crypto ? "CCD " : "₦ "}${NumberFormat('#,##0.00', 'en_NG').format(widget.transaction.amountSettled)}',
                          style: TextStyle(
                            fontSize: 32,
                            color: widget.transaction.type == "CREDIT"
                                ? greenColor
                                : Colors.red[600],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        widget.crypto
                            ? Container()
                            : Text(
                                'In words: ${_convertAmountToWords(widget.transaction.amountSettled!)}',
                                style: TextStyle(
                                    fontSize: 14, color: Colors.grey[600]),
                              ),
                        widget.crypto ? Container() : SizedBox(height: 20),
                        widget.crypto
                            ? Container()
                            : _buildTransactionDetailRow(
                                icon: Icons.person,
                                label: 'Paid On:',
                                value: DateFormat('yyyy-MM-dd HH:mm')
                                    .format(widget.transaction.time!),
                              ),
                        widget.crypto
                            ? _buildTransactionDetailRow(
                                icon: Icons.text_snippet,
                                label: 'Wallet address:',
                                value: widget.transaction.recipientWallet ??
                                    "", // You can fetch this dynamically if needed
                              )
                            : _buildTransactionDetailRow(
                                icon: Icons.text_snippet,
                                label: 'Session id:',
                                value: widget.transaction.sessionId ?? "",
                              )
                        // _buildTransactionDetailRow(
                        //   icon: Icons.person,
                        //   label: 'From:',
                        //   value: widget.transaction.accountName ?? "",
                        // ),
                        // _buildTransactionDetailRow(
                        //   icon: Icons.person,
                        //   label: 'Account:',
                        //   value: widget.transaction?.accountName == null
                        //       ? " "
                        //       : '${widget.transaction.accountName ?? ""} - ${widget.transaction.bank ?? ""} - ${widget.transaction.accountNumber ?? ""}',
                        // ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          // _buildActionButton(context, 'Download Receipt', Icons.download),
          Padding(
            padding: const EdgeInsets.all(30.0),
            child: _buildActionButton(context, 'Share Receipt', Icons.share),
          ),
        ],
      ),
    );
  }

  // Widget to build transaction detail row
  Widget _buildTransactionDetailRow(
      {required IconData icon, required String label, required String value}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey[600]),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              '$label $value',
              style: TextStyle(fontSize: 16, color: Colors.grey[800]),
            ),
          ),
        ],
      ),
    );
  }

  // Widget to build the action button
  Widget _buildActionButton(BuildContext context, String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          foregroundColor:
              label != 'Download Receipt' ? greenColor : greenColor,
          backgroundColor:
              label != 'Download Receipt' ? greenColor : Colors.white,
          minimumSize: Size(double.infinity, 48),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        onPressed: () async {
          if (label == 'Download Receipt') {
            await _downloadReceipt(context);
          } else if (label == 'Share Receipt') {
            await _shareReceipt(context);
          }
        },
        icon: Icon(icon,
            color: label != 'Download Receipt' ? Colors.white : greenColor),
        label: Text(label,
            style: TextStyle(
                color:
                    label != 'Download Receipt' ? Colors.white : greenColor)),
      ),
    );
  }

  // Download receipt as a text file
  Future<void> _downloadReceipt(BuildContext context) async {
    try {
      // Request permission
      if (await Permission.storage.request().isGranted) {
        // Capture the widget as an image
        RenderRepaintBoundary boundary = _globalKey.currentContext
            ?.findRenderObject() as RenderRepaintBoundary;
        if (boundary == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text('Error capturing receipt. Please try again.')),
          );
          return;
        }
        var image = await boundary.toImage(pixelRatio: 3.0);
        ByteData? byteData =
            await image.toByteData(format: ImageByteFormat.png);
        final Uint8List pngBytes = byteData!.buffer.asUint8List();

        // Save the image to a file
        final directory = await getExternalStorageDirectory();
        final path =
            '${directory?.path}/receipt_${widget.transaction.sessionId}.png';
        final file = File(path);
        await file.writeAsBytes(pngBytes);

        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Receipt downloaded successfully to $path!'),
        ));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Storage permission denied'),
        ));
      }
    } catch (e) {
      print(e);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Error downloading receipt: $e'),
      ));
    }
  }

  // Share receipt
  Future<void> _shareReceipt(BuildContext context) async {
    try {
      // Capture the widget as an image
      RenderRepaintBoundary boundary = _globalKey.currentContext
          ?.findRenderObject() as RenderRepaintBoundary;
      var image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData = await image.toByteData(format: ImageByteFormat.png);
      final Uint8List pngBytes = byteData!.buffer.asUint8List();

      // Save the image to a temporary directory
      final directory = await getTemporaryDirectory();
      final path = widget.crypto
          ? '${directory.path}/receipt_${widget.transaction.recipientWallet}.png'
          : '${directory.path}/receipt_${widget.transaction.sessionId}.png';
      final file = File(path);
      await file.writeAsBytes(pngBytes);

      // Share the image
      await Share.shareFiles([path], text: 'Here is your transaction receipt.');

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Receipt shared successfully!'),
      ));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Error sharing receipt: $e'),
      ));
    }
  }

  // Helper function to build receipt content as a string
  String _buildReceiptContent() {
    return '''
Transaction Receipt
-----------------------------
Amount: ₦${NumberFormat('#,##0.00', 'en_NG').format(widget.transaction.amountSettled)}
In words: ${_convertAmountToWords(widget.transaction.amountSettled!)}

Paid On: ${DateFormat('yyyy-MM-dd HH:mm').format(widget.transaction.time!)}
Session ID: ${widget.transaction.sessionId}
From: ${widget.transaction.accountName ?? ""}
To: ${widget.transaction.accountName ?? ""} - ${widget.transaction.bank ?? ""} ${widget.transaction.accountNumber ?? ""}

-----------------------------
Thank you for your transaction!
''';
  }

  // Utility function to convert amount to words
  String _convertAmountToWords(dynamic amount) {
    if (amount == null) return '';

    // Ensure amount is treated as a double
    final double parsedAmount = amount is int ? amount.toDouble() : amount;

    // Extract naira and kobo
    final int naira = parsedAmount.floor(); // Whole naira amount
    final int kobo = ((parsedAmount - naira) * 100)
        .round(); // Get kobo by multiplying the fractional part

    final nairaWords = _numberToWords(naira) + " Naira";
    final koboWords = kobo > 0 ? " And ${_numberToWords(kobo)} Kobo" : " Only";

    return nairaWords + koboWords;
  }

  // Helper function to convert numbers to words
  String _numberToWords(int number) {
    if (number == 0) return 'Zero';

    final List<String> units = [
      '',
      'One',
      'Two',
      'Three',
      'Four',
      'Five',
      'Six',
      'Seven',
      'Eight',
      'Nine',
      'Ten',
      'Eleven',
      'Twelve',
      'Thirteen',
      'Fourteen',
      'Fifteen',
      'Sixteen',
      'Seventeen',
      'Eighteen',
      'Nineteen'
    ];

    final List<String> tens = [
      '',
      '',
      'Twenty',
      'Thirty',
      'Forty',
      'Fifty',
      'Sixty',
      'Seventy',
      'Eighty',
      'Ninety'
    ];

    final List<String> scales = ['', 'Thousand', 'Million', 'Billion'];

    String convertUnderThousand(int n) {
      if (n < 20) {
        return units[n];
      } else if (n < 100) {
        return tens[n ~/ 10] + (n % 10 != 0 ? ' ' + units[n % 10] : '');
      } else {
        return units[n ~/ 100] +
            ' Hundred' +
            (n % 100 != 0 ? ' and ' + convertUnderThousand(n % 100) : '');
      }
    }

    String words = '';
    int scaleCounter = 0;

    while (number > 0) {
      int remainder = number % 1000;
      if (remainder > 0) {
        words = convertUnderThousand(remainder) +
            ' ' +
            scales[scaleCounter] +
            (words.isNotEmpty ? ' ' + words : '');
      }
      number = number ~/ 1000;
      scaleCounter++;
    }

    return words.trim();
  }
}
