import "package:flutter/material.dart";
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:gonana/consts.dart';
import 'package:gonana/features/controllers/fiat_wallet/transaction_controller.dart';
import 'package:gonana/features/data/models/get_transaction_model.dart'
    as Transaction;
import 'package:gonana/features/presentation/page/fiat_wallet/deposit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../controllers/user/user_controller.dart';
import '../../widgets/warning_widget.dart';
import 'fiat_withdrawal.dart';
import 'transaction_receipt_page.dart';

class FiatWalletHome extends StatefulWidget {
  const FiatWalletHome({super.key});

  @override
  State<FiatWalletHome> createState() => _FiatWalletHomeState();
}

class _FiatWalletHomeState extends State<FiatWalletHome> {
  bool? BVNisSubmited = false;
  getBVNStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    BVNisSubmited = prefs.getBool('bvnSubmission');
  }

  getBalance() async {
    await transactionController.fetchBalance();
    await transactionController.fetchTransactions();
  }

  ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    getBalance();
    getBVNStatus();
    scrollController.addListener(() {
      if (scrollController.position.pixels >=
          scrollController.position.maxScrollExtent - 200) {
        // Load more when 200px from bottom
        if (!transactionController.isLoadingMore.value &&
            transactionController.hasMoreTransactions) {
          transactionController.fetchMoreTransactions();
        }
      }
    });
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return 'Just now';
        }
        return '${difference.inMinutes}m ago';
      }
      return '${difference.inHours}h ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  String _formatTime(DateTime? date) {
    if (date == null) return '';
    final hour = date.hour;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:$minute $period';
  }

  TransactionController transactionController =
      Get.put(TransactionController());
  UserController userController = Get.put(UserController());
  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
        backgroundColor: const Color(0xffF1F1F1),
        body: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: Column(mainAxisAlignment: MainAxisAlignment.start, children: [
            Container(
              width: double.infinity,
              height: MediaQuery.of(context).size.height * 0.35,
              decoration: const BoxDecoration(
                  gradient: LinearGradient(
                      colors: [Color(0xff29844B), Color(0xff072C27)],
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft)),
              child: Center(
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Padding(
                        padding:
                            EdgeInsets.only(top: size.height * 0.0, left: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            IconButton(
                                onPressed: () {
                                  Get.back();
                                },
                                icon: const Icon(Icons.arrow_back,
                                    color: Colors.white)),
                          ],
                        ),
                      ),
                      const Padding(
                          padding: EdgeInsets.only(top: 20.0, bottom: 10),
                          child: Text('Fiat Wallet',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400))),
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 10.0),
                        child: Obx(() {
                          return Text(
                              'NGN ${transactionController.balanceModel.value.balance ?? 0}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w600));
                        }),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10.0),
                        child: Center(
                          child: SizedBox(
                            width: 180,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                InkWell(
                                  onTap: () {
                                    Get.to(() => const FiatWithdrawal());
                                  },
                                  child: SizedBox(
                                    height: 50,
                                    child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceEvenly,
                                        children: [
                                          SvgPicture.asset(
                                            'assets/svgs/withdrawal.svg',
                                            colorFilter: const ColorFilter.mode(
                                                Colors.white, BlendMode.srcIn),
                                          ),
                                          const Text(
                                            'Withdraw',
                                            style: TextStyle(
                                                color: primaryColor,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w400),
                                          )
                                        ]),
                                  ),
                                ),
                                InkWell(
                                  onTap: () {
                                    Get.to(() => const Deposit());
                                  },
                                  child: SizedBox(
                                    height: 50,
                                    child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceEvenly,
                                        children: [
                                          SvgPicture.asset(
                                            'assets/svgs/money1.svg',
                                            colorFilter: const ColorFilter.mode(
                                                Colors.white, BlendMode.srcIn),
                                          ),
                                          const Text(
                                            'Deposit',
                                            style: TextStyle(
                                                color: primaryColor,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w400),
                                          )
                                        ]),
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                      ),
                    ]),
              ),
            ),
            ((BVNisSubmited != null && BVNisSubmited!) ||
                        (userController.userModel != null &&
                            userController
                                    .userModel.value.virtualAccountNumber !=
                                null &&
                            userController.userModel.value.virtualAccountNumber!
                                .isNotEmpty)) ||
                    (userController.userModel != null &&
                        userController.userModel.value.country != null &&
                        !userController.userModel.value.country!
                            .contains("Nigeria"))
                ? sizeVer(1)
                : sizeVer(20),
            ((BVNisSubmited != null && BVNisSubmited!) ||
                        (userController.userModel != null &&
                            userController
                                    .userModel.value.virtualAccountNumber !=
                                null &&
                            userController.userModel.value.virtualAccountNumber!
                                .isNotEmpty)) ||
                    (userController.userModel != null &&
                        userController.userModel.value.country != null &&
                        !userController.userModel.value.country!
                            .contains("Nigeria"))
                ? Container(height: 1)
                : WarningWidget(),
            ((BVNisSubmited != null && BVNisSubmited!) ||
                        (userController.userModel != null &&
                            userController
                                    .userModel.value.virtualAccountNumber !=
                                null &&
                            userController.userModel.value.virtualAccountNumber!
                                .isNotEmpty)) ||
                    (userController.userModel != null &&
                        userController.userModel.value.country != null &&
                        !userController.userModel.value.country!
                            .contains("Nigeria"))
                ? sizeVer(1)
                : sizeVer(20),
            Obx(() {
              final transactions =
                  transactionController.transactionModel.value.transactions;
              if (transactions == null || transactions.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      sizeVer(MediaQuery.of(context).size.height * 0.05),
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
                );
              }

              // Sort transactions by date (most recent first)
              final sortedTransactions =
                  List<Transaction.Transaction>.from(transactions);
              sortedTransactions.sort((a, b) {
                final aTime =
                    a.transactions?.time ?? a.createdAt ?? DateTime(1970);
                final bTime =
                    b.transactions?.time ?? b.createdAt ?? DateTime(1970);
                return bTime.compareTo(aTime); // Descending order
              });

              return Container(
                height: MediaQuery.of(context).size.height * 0.65,
                child: Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        controller: scrollController,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        itemCount: sortedTransactions.length +
                            (transactionController.isLoadingMore.value ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index == sortedTransactions.length) {
                            // Loading indicator at the bottom
                            return Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: greenColor,
                                ),
                              ),
                            );
                          }

                          final transaction = sortedTransactions[index];
                          final tx = transaction.transactions;
                          final isDebit = tx?.type == "DEBIT";
                          final amount = tx?.amountSettled ?? 0;
                          final date = tx?.time ?? transaction.createdAt;
                          final narration = tx?.narration ?? '';

                          return GestureDetector(
                            onTap: () {
                              Get.to(() => TransactionReceiptPage(
                                    transaction: transaction,
                                  ));
                            },
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        color: isDebit
                                            ? redColor.withOpacity(0.1)
                                            : greenColor.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Center(
                                        child: isDebit
                                            ? SvgPicture.asset(
                                                'assets/svgs/credit_icon.svg',
                                                color: redColor,
                                                width: 24,
                                                height: 24,
                                              )
                                            : SvgPicture.asset(
                                                'assets/svgs/debit_icon.svg',
                                                color: greenColor,
                                                width: 24,
                                                height: 24,
                                              ),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            isDebit ? 'Debit' : 'Credit',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: isDebit
                                                  ? redColor
                                                  : greenColor,
                                            ),
                                          ),
                                          if (narration.isNotEmpty) ...[
                                            const SizedBox(height: 4),
                                            Text(
                                              narration,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w400,
                                                color: Color(0xff5F5E5E),
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                          const SizedBox(height: 4),
                                          Row(
                                            children: [
                                              Text(
                                                _formatDate(date),
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w400,
                                                  color: Color(0xff5F5E5E),
                                                ),
                                              ),
                                              if (date != null) ...[
                                                const Text(' • ',
                                                    style: TextStyle(
                                                        color:
                                                            Color(0xff5F5E5E))),
                                                Text(
                                                  _formatTime(date),
                                                  style: const TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w400,
                                                    color: Color(0xff5F5E5E),
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          '${isDebit ? '-' : '+'}₦${amount.toStringAsFixed(2)}',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            color:
                                                isDebit ? redColor : greenColor,
                                          ),
                                        ),
                                        if (tx?.amountSent != null &&
                                            tx!.amountSent != amount) ...[
                                          const SizedBox(height: 2),
                                          Text(
                                            '₦${tx.amountSent.toStringAsFixed(2)}',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w400,
                                              color: Color(0xff5F5E5E),
                                              decoration:
                                                  TextDecoration.lineThrough,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            }),
            // Transactions are null or empty, display a message or placeholder content

            // CreditWidget(),
            // DebitWidget(),
            // CreditWidget(),
            // DebitWidget(),
            // CreditWidget(),
            // DebitWidget(),
          ]),
        ));
  }
}

class DebitWidget extends StatefulWidget {
  const DebitWidget({
    super.key,
  });

  @override
  State<DebitWidget> createState() => _DebitWidgetState();
}

class _DebitWidgetState extends State<DebitWidget> {
  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Container(
            height: 56,
            width: 342,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(5),
            ),
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  SvgPicture.asset('assets/svgs/debit_icon.svg'),
                  const Column(children: [
                    Text('Sent to Jane Doe',
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.black)),
                    Text('07:06 PM THU, Sep 14 2023',
                        style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w400,
                            color: Color(0xff5F5E5E)))
                  ]),
                  const Column(children: [
                    Text('Debit',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: redColor)),
                    Text('₦ 11,000',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.black)),
                  ])
                ])));
  }
}

class CreditWidget extends StatefulWidget {
  const CreditWidget({
    super.key,
  });

  @override
  State<CreditWidget> createState() => _CreditWidgetState();
}

class _CreditWidgetState extends State<CreditWidget> {
  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Container(
            height: 56,
            width: 342,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(5),
            ),
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  SvgPicture.asset('assets/svgs/credit_icon.svg'),
                  const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('07:06 PM THU, Sep 14 2023',
                            style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w400,
                                color: Color(0xff5F5E5E)))
                      ]),
                  const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Credit',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: greenColor)),
                        Text('₦ 11,000',
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Colors.black)),
                      ])
                ])));
  }
}
