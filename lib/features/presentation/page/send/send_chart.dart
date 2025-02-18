import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:gonana/consts.dart';
import 'package:gonana/features/presentation/page/home.dart';
import 'package:gonana/features/presentation/page/send/send_page.dart';
import 'package:gonana/features/presentation/page/send/send_receive.dart';
import 'package:gonana/features/presentation/page/staking/stake.dart';
import 'package:gonana/features/presentation/page/wallet/wallet_page.dart';
import 'package:gonana/features/presentation/widgets/widgets.dart';
import 'package:intl/intl.dart';

import '../../../controllers/fiat_wallet/transaction_controller.dart';
import '../fiat_wallet/transactions_detail_screen.dart';

class SendChart extends StatefulWidget {
  Coin coin;

  SendChart({super.key, required this.coin});

  @override
  State<SendChart> createState() => _SendChartState();
}

class _SendChartState extends State<SendChart> {
  TransactionController transactionController =
      Get.put(TransactionController());

  static String formatAmount(dynamic amount) {
    final value = NumberFormat('#,##0.0000', 'en_US');
    if (amount is! num) {
      final format = double.tryParse(amount);
      if (format == null) return '0.00';
      return value.format(format);
    }
    // final format = amount as double?;
    // if (format == null) return '0.00';
    return value.format(amount);
  }

  void initState() {
    super.initState();
    _balanceFuture = getTransactions();
    getDollarValue();
  }

  Future<void>? _balanceFuture;

  getTransactions() async {
    await transactionController.ccdTransactions();
    await transactionController.gnTransactions();
  }

  double converted = 0.0;

  getDollarValue() async {
    converted = await transactionController.tokenToDolls(
        "1", widget.coin == Coin.ETH ? Coin.ETH : Coin.CCD);
    if (converted != 0.0) {
      setState(() {
        converted = converted;
      });
    }
    return converted;
  }

  ScrollController scrollController = ScrollController();
  bool loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: const Color(0xffF1F1F1),
        body: Padding(
          padding: const EdgeInsets.symmetric(vertical: 0.0),
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Container(
                    width: double.infinity,
                    // height: MediaQuery.of(context).size.height * 0.3,
                    height: 300,
                    decoration: const BoxDecoration(
                        gradient: LinearGradient(
                            begin: Alignment.topRight,
                            end: Alignment.bottomLeft,
                            colors: [Color(0xff29844B), Color(0xff003633)])),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 40.0),
                      child: Column(
                        children: [
                          SizedBox(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                IconButton(
                                    onPressed: () {
                                      Get.back();
                                    },
                                    icon: const Icon(
                                      Icons.arrow_back,
                                      color: Colors.white,
                                    )),
                              ],
                            ),
                          ),
                          widget.coin == Coin.ETH
                              ? Text(
                                  'ETH ${formatAmount(transactionController.ethBalanceModel.cryptoWalletBalanceInEth ?? 0)}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 35,
                                      fontWeight: FontWeight.w600))
                              : widget.coin == Coin.GN
                                  ? Text(
                                      'GONA ${formatAmount(transactionController.gnBalanceModel.balance ?? 0)}',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 35,
                                          fontWeight: FontWeight.w600))
                                  : Text(
                                      'CCD ${formatAmount(transactionController.ccdBalanceModel.cryptoWalletBalanceInCcd ?? 1)}',
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 35,
                                          fontWeight: FontWeight.w600)),

                          Padding(
                            padding: const EdgeInsets.only(
                                top: 20, left: 10, right: 10),
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 10.0,
                                    // Space between items horizontally
                                    runSpacing: 10.0,
                                    // Space between items vertically when wrapped
                                    alignment: WrapAlignment.spaceBetween,
                                    children: [
                                      widget.coin == Coin.GN
                                          ? ShortWhiteButton(
                                              title: 'Send',
                                              onPressed: () {
                                                Get.to(() => const SendPage(
                                                      coin: Coin.GN,
                                                      withdraw: false,
                                                    ));
                                              })
                                          : ShortWhiteButton(
                                              title: 'Transfer',
                                              onPressed: () {
                                                Get.to(() => SendPage(
                                                      coin: widget.coin ==
                                                              Coin.ETH
                                                          ? Coin.ETH
                                                          : widget.coin ==
                                                                  Coin.GN
                                                              ? Coin.GN
                                                              : Coin.CCD,
                                                      withdraw: false,
                                                    ));
                                              }),
                                      widget.coin == Coin.CCD
                                          ? ShortWhiteButton(
                                              title: 'Withdraw',
                                              onPressed: () {
                                                Get.to(() => SendPage(
                                                      coin: widget.coin ==
                                                              Coin.ETH
                                                          ? Coin.ETH
                                                          : widget.coin ==
                                                                  Coin.GN
                                                              ? Coin.GN
                                                              : Coin.CCD,
                                                      withdraw: true,
                                                    ));
                                              })
                                          : Container(),
                                      // ShortWhiteButton(
                                      //     title: 'Stake',
                                      //     onPressed: () {
                                      //       SuccessSnackbar.show(context,
                                      //           "Not available now. Coming soon...");
                                      //     }),
                                      ShortWhiteButton(
                                          title: 'Receive',
                                          onPressed: () {
                                            Get.to(() => SendReceiveQR(
                                                  coin: widget.coin == Coin.ETH
                                                      ? Coin.ETH
                                                      : Coin.CCD,
                                                ));
                                          }),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // SizedBox(
                          //   width: MediaQuery.of(context).size.width * 0.8,
                          //   height: MediaQuery.of(context).size.height * 0.3,
                          //   child: LineChart(LineChartData(
                          //       lineBarsData: [
                          //         LineChartBarData(
                          //             spots: const [
                          //               FlSpot(0, 2),
                          //               FlSpot(2.5, 2.1),
                          //               FlSpot(4.9, 2.3),
                          //               FlSpot(6.8, 2.5),
                          //               FlSpot(8, 3),
                          //               FlSpot(9.5, 3),
                          //               FlSpot(10, 3.5),
                          //             ],
                          //             isCurved: true,
                          //             dotData: const FlDotData(show: false),
                          //             color: Colors.white,
                          //             barWidth: 2,
                          //             belowBarData: BarAreaData(
                          //                 show: true,
                          //                 color: Colors.white.withOpacity(0.3)))
                          //       ],
                          //       minX: 0,
                          //       maxX: 10,
                          //       minY: 2,
                          //       maxY: 5,
                          //       titlesData: FlTitlesData(
                          //           show: true,
                          //           bottomTitles: AxisTitles(
                          //               axisNameWidget: const Text("Date Axis"),
                          //               sideTitles: SideTitles(
                          //                 showTitles: false,
                          //               ))))),
                          // ),
                        ],
                      ),
                    )),
                Padding(
                    padding: EdgeInsets.all(
                        MediaQuery.of(context).size.width * 0.04),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.vertical,
                      child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Staking",
                              style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black),
                            ),
                            GestureDetector(
                              onTap: () {
                                SuccessSnackbar.show(context,
                                    "Not available now. Coming soon...");
                                // Get.to(() => const Stake());
                              },
                              child: Container(
                                // height: 70,
                                width: MediaQuery.of(context).size.width,
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    gradient: const LinearGradient(
                                        begin: Alignment.topRight,
                                        end: Alignment.bottomLeft,
                                        colors: [
                                          Color(0xff29844B),
                                          Color(0xff003633)
                                        ])),
                                child: Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(10.0),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          decoration: const BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: Colors.white),
                                          child: const Padding(
                                            padding: EdgeInsets.all(8.0),
                                            child: Icon(
                                              Icons.show_chart,
                                              color: Colors.green,
                                            ),
                                          ),
                                        ),
                                        Flexible(
                                          child: Padding(
                                            padding:
                                                EdgeInsets.only(left: 10.0),
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.spaceAround,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                widget.coin == Coin.ETH
                                                    ? const Text(
                                                        "Start earning  ETH",
                                                        style: TextStyle(
                                                            fontSize: 20,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color:
                                                                Colors.white),
                                                      )
                                                    : widget.coin == Coin.GN
                                                        ? const Text(
                                                            "Start earning  GONA",
                                                            style: TextStyle(
                                                                fontSize: 20,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                                color: Colors
                                                                    .white),
                                                          )
                                                        : const Text(
                                                            "Start earning  CCD",
                                                            style: TextStyle(
                                                                fontSize: 20,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                                color: Colors
                                                                    .white),
                                                          ),
                                                const Text(
                                                  "Stake tokens and earn rewards",
                                                  style: TextStyle(
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                      color: Colors.grey),
                                                ),
                                              ],
                                            ),
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            if (widget.coin == Coin.CCD) ...[
                              sizeVer(30),
                              const Text(
                                "Transaction History",
                                style: TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 20),
                              ),
                              (transactionController.transactionModel != null &&
                                      transactionController.ccdTransactionModel!
                                              .value.transactions !=
                                          null &&
                                      transactionController.ccdTransactionModel!
                                          .value.transactions!.isNotEmpty)
                                  ? Container(
                                      height:
                                          MediaQuery.of(context).size.height *
                                              0.65,
                                      child: Column(
                                        children: [
                                          Expanded(
                                            child: Padding(
                                              padding: EdgeInsets.only(
                                                  bottom: MediaQuery.of(context)
                                                          .size
                                                          .height *
                                                      0.12),
                                              child: FutureBuilder<void>(
                                                future:
                                                    _balanceFuture, // Use the cached future here
                                                builder: (context, snapshot) {
                                                  if (snapshot
                                                          .connectionState ==
                                                      ConnectionState.done) {
                                                    // Once data is fetched, use the ListView builder
                                                    return ListView.builder(
                                                      controller:
                                                          scrollController,
                                                      itemCount:
                                                          transactionController
                                                                  .ccdTransactionModel
                                                                  ?.value
                                                                  .transactions
                                                                  ?.length ??
                                                              0,
                                                      itemBuilder:
                                                          (context, index) {
                                                        final transactions =
                                                            transactionController
                                                                    .ccdTransactionModel
                                                                    ?.value
                                                                    .transactions ??
                                                                [];
                                                        final reversedIndex =
                                                            (transactions
                                                                        .length -
                                                                    1) -
                                                                index;

                                                        if (reversedIndex < 0 ||
                                                            reversedIndex >=
                                                                transactions
                                                                    .length) {
                                                          return Container(); // Return an empty container if index is out of range
                                                        }

                                                        final transaction =
                                                            transactions[
                                                                reversedIndex];
                                                        if (transaction == null)
                                                          return Container(
                                                            color: Colors.red,
                                                            height: 20,
                                                            width: 20,
                                                          );

                                                        // Wrap transaction UI with GestureDetector to make it clickable
                                                        return GestureDetector(
                                                          onTap: () {
                                                            // Navigate to the detailed screen with transaction details
                                                            Navigator.push(
                                                              context,
                                                              MaterialPageRoute(
                                                                builder:
                                                                    (context) =>
                                                                        ReceiptScreen(
                                                                  transaction:
                                                                      transaction,
                                                                  crypto: true,
                                                                ),
                                                              ),
                                                            );
                                                          },
                                                          child: transaction
                                                                      .type ==
                                                                  "DEBIT"
                                                              ? Padding(
                                                                  padding: const EdgeInsets
                                                                      .symmetric(
                                                                      horizontal:
                                                                          10,
                                                                      vertical:
                                                                          8),
                                                                  child:
                                                                      Container(
                                                                    height: 56,
                                                                    decoration:
                                                                        BoxDecoration(
                                                                      color: Colors
                                                                          .white,
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                              5),
                                                                    ),
                                                                    child: Row(
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .spaceEvenly,
                                                                      children: [
                                                                        SvgPicture.asset(
                                                                            'assets/svgs/debit_icon.svg'),
                                                                        SizedBox(
                                                                          width:
                                                                              MediaQuery.of(context).size.width * 0.5,
                                                                          child:
                                                                              Text(
                                                                            transaction.recipientWallet ??
                                                                                "",
                                                                            overflow:
                                                                                TextOverflow.ellipsis,
                                                                            style:
                                                                                const TextStyle(
                                                                              fontSize: 10,
                                                                              fontWeight: FontWeight.w400,
                                                                              color: Color(0xff5F5E5E),
                                                                            ),
                                                                          ),
                                                                        ),
                                                                        Column(
                                                                          mainAxisAlignment:
                                                                              MainAxisAlignment.center,
                                                                          children: [
                                                                            const Text(
                                                                              'Debit',
                                                                              style: TextStyle(
                                                                                fontSize: 12,
                                                                                fontWeight: FontWeight.w600,
                                                                                color: Colors.red,
                                                                              ),
                                                                            ),
                                                                            Text(
                                                                              '${widget.coin == Coin.CCD ? "CCD" : widget.coin == Coin.ETH ? "ETH" : widget.coin == Coin.GN ? "GN" : "₦"} ${transaction.amountSettled}',
                                                                              style: const TextStyle(
                                                                                fontSize: 11,
                                                                                fontWeight: FontWeight.w600,
                                                                                color: Colors.black,
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  ),
                                                                )
                                                              : Padding(
                                                                  padding: const EdgeInsets
                                                                      .symmetric(
                                                                      horizontal:
                                                                          10,
                                                                      vertical:
                                                                          8),
                                                                  child:
                                                                      Container(
                                                                    height: 56,
                                                                    decoration:
                                                                        BoxDecoration(
                                                                      color: Colors
                                                                          .white,
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                              5),
                                                                    ),
                                                                    child: Row(
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .spaceEvenly,
                                                                      children: [
                                                                        SvgPicture.asset(
                                                                            'assets/svgs/credit_icon.svg'),
                                                                        Column(
                                                                          mainAxisAlignment:
                                                                              MainAxisAlignment.center,
                                                                          children: [
                                                                            Text(
                                                                              transaction.recipientWallet ?? "",
                                                                              style: const TextStyle(
                                                                                fontSize: 10,
                                                                                fontWeight: FontWeight.w400,
                                                                                color: Color(0xff5F5E5E),
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                        Column(
                                                                          mainAxisAlignment:
                                                                              MainAxisAlignment.center,
                                                                          children: [
                                                                            const Text(
                                                                              'Credit',
                                                                              style: TextStyle(
                                                                                fontSize: 12,
                                                                                fontWeight: FontWeight.w600,
                                                                                color: Colors.green,
                                                                              ),
                                                                            ),
                                                                            Text(
                                                                              '${widget.coin == Coin.CCD ? "CCD" : widget.coin == Coin.ETH ? "ETH" : widget.coin == Coin.GN ? "GN" : "₦"} ${transaction.amountSettled}',
                                                                              style: const TextStyle(
                                                                                fontSize: 11,
                                                                                fontWeight: FontWeight.w600,
                                                                                color: Colors.black,
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  ),
                                                                ),
                                                        );
                                                      },
                                                    );
                                                  } else if (snapshot
                                                      .hasError) {
                                                    return Center(
                                                      child: Column(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .center,
                                                        children: [
                                                          SvgPicture.asset(
                                                              "assets/svgs/empty_product.svg",
                                                              width: 189.71,
                                                              height: 156.03),
                                                          const Text(
                                                            'ERROR',
                                                            textAlign: TextAlign
                                                                .center,
                                                            style: TextStyle(
                                                                color: Colors
                                                                    .black,
                                                                fontSize: 24,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600),
                                                          ),
                                                          const Text(
                                                            'AN ERROR OCCURRED, TRY AGAIN LATER',
                                                            textAlign: TextAlign
                                                                .center,
                                                            style: TextStyle(
                                                                color: Colors
                                                                    .black,
                                                                fontSize: 14,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400),
                                                          ),
                                                        ],
                                                      ),
                                                    );
                                                  } else {
                                                    return Center(
                                                      child:
                                                          CircularProgressIndicator(
                                                        color: Colors.green,
                                                      ),
                                                    );
                                                  }
                                                },
                                              ),
                                            ),
                                          ),
                                          sizeVer(10),
                                          !loading
                                              ? Container(height: 1)
                                              : const SizedBox(
                                                  height: 30,
                                                  width: 30,
                                                  child:
                                                      CircularProgressIndicator(
                                                    color: Color.fromRGBO(
                                                        41, 132, 75, 1),
                                                  ))
                                        ],
                                      ),
                                    )
                                  : Center(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          sizeVer(MediaQuery.of(context)
                                                  .size
                                                  .height *
                                              0.05),
                                          SvgPicture.asset(
                                            "assets/svgs/empty_product.svg",
                                            width: 189.71,
                                            height: 156.03,
                                          ),
                                          const Text(
                                            'Sorry! no transaction yet',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color: Colors.black,
                                              fontSize: 24,
                                              fontFamily: 'Proxima Nova',
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          sizeVer(10),
                                          const Text(
                                            'All transactions would show here',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color: Colors.black,
                                              fontSize: 14,
                                              fontFamily: 'Proxima Nova',
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                            ],

                            if (widget.coin == Coin.GN) ...[
                              sizeVer(30),
                              const Text(
                                "Transaction History",
                                style: TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 20),
                              ),
                              (transactionController.transactionModel != null &&
                                      transactionController.gnTransactionModel!
                                              .value.transactions !=
                                          null &&
                                      transactionController.gnTransactionModel!
                                          .value.transactions!.isNotEmpty)
                                  ? Container(
                                      height:
                                          MediaQuery.of(context).size.height *
                                              0.65,
                                      child: Column(
                                        children: [
                                          Expanded(
                                            child: Padding(
                                              padding: EdgeInsets.only(
                                                  bottom: MediaQuery.of(context)
                                                          .size
                                                          .height *
                                                      0.12),
                                              child: FutureBuilder<void>(
                                                future:
                                                    _balanceFuture, // Use the cached future here
                                                builder: (context, snapshot) {
                                                  if (snapshot
                                                          .connectionState ==
                                                      ConnectionState.done) {
                                                    // Once data is fetched, use the ListView builder
                                                    return ListView.builder(
                                                      controller:
                                                          scrollController,
                                                      itemCount:
                                                          transactionController
                                                                  .gnTransactionModel
                                                                  ?.value
                                                                  .transactions
                                                                  ?.length ??
                                                              0,
                                                      itemBuilder:
                                                          (context, index) {
                                                        final transactions =
                                                            transactionController
                                                                    .gnTransactionModel
                                                                    ?.value
                                                                    .transactions ??
                                                                [];
                                                        final reversedIndex =
                                                            (transactions
                                                                        .length -
                                                                    1) -
                                                                index;

                                                        if (reversedIndex < 0 ||
                                                            reversedIndex >=
                                                                transactions
                                                                    .length) {
                                                          return Container(); // Return an empty container if index is out of range
                                                        }

                                                        final transaction =
                                                            transactions[
                                                                reversedIndex];
                                                        if (transaction == null)
                                                          return Container(
                                                            color: Colors.red,
                                                            height: 20,
                                                            width: 20,
                                                          );

                                                        // Wrap transaction UI with GestureDetector to make it clickable
                                                        return GestureDetector(
                                                          onTap: () {
                                                            // Navigate to the detailed screen with transaction details
                                                            Navigator.push(
                                                              context,
                                                              MaterialPageRoute(
                                                                builder:
                                                                    (context) =>
                                                                        ReceiptScreen(
                                                                  transaction:
                                                                      transaction,
                                                                  crypto: true,
                                                                ),
                                                              ),
                                                            );
                                                          },
                                                          child: transaction
                                                                      .type ==
                                                                  "DEBIT"
                                                              ? Padding(
                                                                  padding: const EdgeInsets
                                                                      .symmetric(
                                                                      horizontal:
                                                                          10,
                                                                      vertical:
                                                                          8),
                                                                  child:
                                                                      Container(
                                                                    height: 56,
                                                                    decoration:
                                                                        BoxDecoration(
                                                                      color: Colors
                                                                          .white,
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                              5),
                                                                    ),
                                                                    child: Row(
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .spaceEvenly,
                                                                      children: [
                                                                        SvgPicture.asset(
                                                                            'assets/svgs/debit_icon.svg'),
                                                                        SizedBox(
                                                                          width:
                                                                              MediaQuery.of(context).size.width * 0.5,
                                                                          child:
                                                                              Text(
                                                                            transaction.recipientWallet ??
                                                                                "",
                                                                            overflow:
                                                                                TextOverflow.ellipsis,
                                                                            style:
                                                                                const TextStyle(
                                                                              fontSize: 10,
                                                                              fontWeight: FontWeight.w400,
                                                                              color: Color(0xff5F5E5E),
                                                                            ),
                                                                          ),
                                                                        ),
                                                                        Column(
                                                                          mainAxisAlignment:
                                                                              MainAxisAlignment.center,
                                                                          children: [
                                                                            const Text(
                                                                              'Debit',
                                                                              style: TextStyle(
                                                                                fontSize: 12,
                                                                                fontWeight: FontWeight.w600,
                                                                                color: Colors.red,
                                                                              ),
                                                                            ),
                                                                            Text(
                                                                              '${widget.coin == Coin.CCD ? "CCD" : widget.coin == Coin.ETH ? "ETH" : widget.coin == Coin.GN ? "GN" : "₦"} ${transaction.amountSettled}',
                                                                              style: const TextStyle(
                                                                                fontSize: 11,
                                                                                fontWeight: FontWeight.w600,
                                                                                color: Colors.black,
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  ),
                                                                )
                                                              : Padding(
                                                                  padding: const EdgeInsets
                                                                      .symmetric(
                                                                      horizontal:
                                                                          10,
                                                                      vertical:
                                                                          8),
                                                                  child:
                                                                      Container(
                                                                    height: 56,
                                                                    decoration:
                                                                        BoxDecoration(
                                                                      color: Colors
                                                                          .white,
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                              5),
                                                                    ),
                                                                    child: Row(
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .spaceEvenly,
                                                                      children: [
                                                                        SvgPicture.asset(
                                                                            'assets/svgs/credit_icon.svg'),
                                                                        Column(
                                                                          mainAxisAlignment:
                                                                              MainAxisAlignment.center,
                                                                          children: [
                                                                            Text(
                                                                              transaction.recipientWallet ?? "",
                                                                              style: const TextStyle(
                                                                                fontSize: 10,
                                                                                fontWeight: FontWeight.w400,
                                                                                color: Color(0xff5F5E5E),
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                        Column(
                                                                          mainAxisAlignment:
                                                                              MainAxisAlignment.center,
                                                                          children: [
                                                                            const Text(
                                                                              'Credit',
                                                                              style: TextStyle(
                                                                                fontSize: 12,
                                                                                fontWeight: FontWeight.w600,
                                                                                color: Colors.green,
                                                                              ),
                                                                            ),
                                                                            Text(
                                                                              '${widget.coin == Coin.CCD ? "CCD" : widget.coin == Coin.ETH ? "ETH" : widget.coin == Coin.GN ? "GN" : "₦"} ${transaction.amountSettled}',
                                                                              style: const TextStyle(
                                                                                fontSize: 11,
                                                                                fontWeight: FontWeight.w600,
                                                                                color: Colors.black,
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  ),
                                                                ),
                                                        );
                                                      },
                                                    );
                                                  } else if (snapshot
                                                      .hasError) {
                                                    return Center(
                                                      child: Column(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .center,
                                                        children: [
                                                          SvgPicture.asset(
                                                              "assets/svgs/empty_product.svg",
                                                              width: 189.71,
                                                              height: 156.03),
                                                          const Text(
                                                            'ERROR',
                                                            textAlign: TextAlign
                                                                .center,
                                                            style: TextStyle(
                                                                color: Colors
                                                                    .black,
                                                                fontSize: 24,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600),
                                                          ),
                                                          const Text(
                                                            'AN ERROR OCCURRED, TRY AGAIN LATER',
                                                            textAlign: TextAlign
                                                                .center,
                                                            style: TextStyle(
                                                                color: Colors
                                                                    .black,
                                                                fontSize: 14,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400),
                                                          ),
                                                        ],
                                                      ),
                                                    );
                                                  } else {
                                                    return Center(
                                                      child:
                                                          CircularProgressIndicator(
                                                        color: Colors.green,
                                                      ),
                                                    );
                                                  }
                                                },
                                              ),
                                            ),
                                          ),
                                          sizeVer(10),
                                          !loading
                                              ? Container(height: 1)
                                              : const SizedBox(
                                                  height: 30,
                                                  width: 30,
                                                  child:
                                                      CircularProgressIndicator(
                                                    color: Color.fromRGBO(
                                                        41, 132, 75, 1),
                                                  ))
                                        ],
                                      ),
                                    )
                                  : Center(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          sizeVer(MediaQuery.of(context)
                                                  .size
                                                  .height *
                                              0.05),
                                          SvgPicture.asset(
                                            "assets/svgs/empty_product.svg",
                                            width: 189.71,
                                            height: 156.03,
                                          ),
                                          const Text(
                                            'Sorry! no transaction yet',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color: Colors.black,
                                              fontSize: 24,
                                              fontFamily: 'Proxima Nova',
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          sizeVer(10),
                                          const Text(
                                            'All transactions would show here',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color: Colors.black,
                                              fontSize: 14,
                                              fontFamily: 'Proxima Nova',
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                            ]
                            // const Text(
                            //   "Price Details",
                            //   style: TextStyle(
                            //       fontSize: 20,
                            //       fontWeight: FontWeight.w600,
                            //       color: Colors.black),
                            // ),
                            // Container(
                            //   // height: 70,
                            //   width: MediaQuery.of(context).size.width,
                            //   decoration: BoxDecoration(
                            //       borderRadius: BorderRadius.circular(20),
                            //       gradient: LinearGradient(
                            //           begin: Alignment.topRight,
                            //           end: Alignment.bottomLeft,
                            //           colors: [
                            //             Color(0xff29844B),
                            //             Color(0xff003633)
                            //           ])),
                            //   child: Center(
                            //     child: Padding(
                            //       padding: EdgeInsets.all(
                            //           MediaQuery.of(context).size.width * 0.01),
                            //       child: Column(
                            //         mainAxisAlignment: MainAxisAlignment.start,
                            //         crossAxisAlignment:
                            //             CrossAxisAlignment.start,
                            //         children: [
                            //           Row(
                            //             mainAxisAlignment:
                            //                 MainAxisAlignment.start,
                            //             crossAxisAlignment:
                            //                 CrossAxisAlignment.center,
                            //             children: [
                            //               // Container(
                            //               //   decoration: const BoxDecoration(
                            //               //       shape: BoxShape.circle,
                            //               //       color: Colors.white),
                            //               //   child: const Padding(
                            //               //     padding: EdgeInsets.all(8.0),
                            //               //     child: Icon(
                            //               //       Icons.show_chart,
                            //               //       color: Colors.green,
                            //               //     ),
                            //               //   ),
                            //               // ),
                            //               Row(
                            //                 children: [
                            //                   Padding(
                            //                     padding: EdgeInsets.only(
                            //                       top: MediaQuery.of(context)
                            //                               .size
                            //                               .height *
                            //                           0.025,
                            //                     ),
                            //                     child: widget.coin == Coin.ETH
                            //                         ? Padding(
                            //                             padding:
                            //                                 const EdgeInsets
                            //                                     .all(8.0),
                            //                             child: SvgPicture.asset(
                            //                                 height: 55,
                            //                                 width: 30,
                            //                                 "assets/svgs/eth.svg"),
                            //                           )
                            //                         : SvgPicture.asset(
                            //                             "assets/svgs/ccd.svg"),
                            //                   ),
                            //                 ],
                            //               ),
                            //               Flexible(
                            //                 child: Padding(
                            //                   padding: EdgeInsets.only(
                            //                       left: MediaQuery.of(context)
                            //                               .size
                            //                               .width *
                            //                           0.01),
                            //                   child: widget.coin == Coin.ETH
                            //                       ? Padding(
                            //                           padding:
                            //                               const EdgeInsets.only(
                            //                                   top: 9.0),
                            //                           child: Text(
                            //                             "Etherium",
                            //                             style: TextStyle(
                            //                                 fontSize: MediaQuery.of(
                            //                                             context)
                            //                                         .size
                            //                                         .width *
                            //                                     0.045,
                            //                                 fontWeight:
                            //                                     FontWeight.w600,
                            //                                 color:
                            //                                     Colors.white),
                            //                           ),
                            //                         )
                            //                       : Text(
                            //                           "Concordium",
                            //                           style: TextStyle(
                            //                               fontSize: MediaQuery.of(
                            //                                           context)
                            //                                       .size
                            //                                       .width *
                            //                                   0.045,
                            //                               fontWeight:
                            //                                   FontWeight.w600,
                            //                               color: Colors.white),
                            //                         ),
                            //                 ),
                            //               ),
                            //               sizeHor(MediaQuery.of(context)
                            //                       .size
                            //                       .width *
                            //                   0.18),
                            //               Text(
                            //                 "24h Price",
                            //                 style: TextStyle(
                            //                     fontSize: MediaQuery.of(context)
                            //                             .size
                            //                             .width *
                            //                         0.04,
                            //                     fontWeight: FontWeight.w400,
                            //                     color: Colors.grey),
                            //               ),
                            //             ],
                            //           ),
                            //           const Divider(
                            //             thickness: 1,
                            //             height: 5,
                            //             color: Colors.grey,
                            //           ),
                            //           sizeVer(10),
                            //           Padding(
                            //             padding: EdgeInsets.only(left: 15.0),
                            //             child: Column(
                            //               children: [
                            //                 Text(
                            //                   "\$${formatAmount(converted)}",
                            //                   style: const TextStyle(
                            //                       fontSize: 20,
                            //                       fontWeight: FontWeight.w600,
                            //                       color: Colors.white),
                            //                 ),
                            //                 // Text(
                            //                 //   "+\$${15.2}",
                            //                 //   style: TextStyle(
                            //                 //       fontSize: 15,
                            //                 //       fontWeight: FontWeight.w600,
                            //                 //       color: Colors.green),
                            //                 // ),
                            //               ],
                            //             ),
                            //           ),
                            //         ],
                            //       ),
                            //     ),
                            //   ),
                            // )
                            // Row(
                            //     mainAxisAlignment: MainAxisAlignment.start,
                            //     crossAxisAlignment: CrossAxisAlignment.center,
                            //     children: [
                            //       SvgPicture.asset(
                            //           height: 50,
                            //           width: 30,
                            //           'assets/svgs/ccd.svg'),
                            //       sizeHor(20),
                            //       Expanded(
                            //         child: Column(children: [
                            //           Text(
                            //               'CCD ${transactionController.cryptoBalanceModel.cryptoWalletBalanceInEth ?? 0}',
                            //               style: const TextStyle(
                            //                   fontSize: 24,
                            //                   fontWeight: FontWeight.w600)),
                            //         ]),
                            //       )
                            //     ]),
                            // Padding(
                            //   padding: const EdgeInsets.symmetric(vertical: 6.0),
                            //   child: ListTile(
                            //       leading:
                            //           SvgPicture.asset('assets/svgs/Arrow.svg'),
                            //       title: const Text(
                            //         'Gona Bought',
                            //         style: TextStyle(
                            //           color: greenColor,
                            //           fontSize: 14,
                            //           fontWeight: FontWeight.w600,
                            //         ),
                            //       ),
                            //       subtitle: const Text(
                            //         '500,000 GNX bought with NGN 500,000',
                            //         style: TextStyle(
                            //           fontSize: 10,
                            //           fontWeight: FontWeight.w400,
                            //         ),
                            //       ),
                            //       trailing: const Text('Jan 25')),
                            // ),
                            // Padding(
                            //   padding: const EdgeInsets.symmetric(vertical: 6.0),
                            //   child: ListTile(
                            //       leading:
                            //           SvgPicture.asset('assets/svgs/Arrow2.svg'),
                            //       title: const Text(
                            //         'Gona Sold',
                            //         style: TextStyle(
                            //           color: redColor,
                            //           fontSize: 14,
                            //           fontWeight: FontWeight.w600,
                            //         ),
                            //       ),
                            //       subtitle: const Text(
                            //         '100,000 GNX worth NGN 100,000',
                            //         style: TextStyle(
                            //           fontSize: 10,
                            //           fontWeight: FontWeight.w400,
                            //         ),
                            //       ),
                            //       trailing: const Text('Jan 25')),
                            // ),
                          ]),
                    )),
              ],
            ),
          ),
        ));
  }
}
