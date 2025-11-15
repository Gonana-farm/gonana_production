import 'dart:developer';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gonana/consts.dart';
import 'package:gonana/core/mixins/biometric_auth_mixin.dart';
import 'package:gonana/features/controllers/fiat_wallet/transaction_controller.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../../controllers/auth/passcode_controller.dart';
import '../../../controllers/fiat_wallet/bank_controller.dart';
import '../../../controllers/user/user_controller.dart';
import '../../widgets/numpad.dart';
import '../../widgets/widgets.dart';
import '../home.dart';

class RegisterBank extends StatefulWidget {
  const RegisterBank({Key? key}) : super(key: key);

  @override
  State<RegisterBank> createState() => _RegisterBankState();
}

class _RegisterBankState extends State<RegisterBank> {
  final TextEditingController _accountNumber = TextEditingController();
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _narration = TextEditingController();
  final TextEditingController _bankSearchController = TextEditingController();
  BankController bankController = Get.put(BankController());
  final userController = Get.find<UserController>();
  String selectedBank = "";
  bool isLoading = false;
  bool isLoadingAccountName = false;
  final _sendBankKey = GlobalKey<FormState>();
  String dropDownError = "";

  @override
  void initState() {
    super.initState();
    // Fetch banks immediately without blocking UI
    bankController.fetchBank();
    _bankSearchController.addListener(() {
      bankController.filterBanks(_bankSearchController.text);
    });
  }

  void _showBankSelectionBottomSheet() {
    // Clear search when opening bottom sheet
    _bankSearchController.clear();
    bankController.filterBanks('');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext bottomSheetContext,
              StateSetter bottomSheetSetState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.85,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Column(
                children: [
                  // Handle bar
                  Container(
                    margin: const EdgeInsets.only(top: 12),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  // Header
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Select Bank',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                  ),
                  // Search field
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: TextField(
                      controller: _bankSearchController,
                      autofocus: true,
                      onChanged: (value) {
                        bottomSheetSetState(
                            () {}); // Update UI to show/hide clear button
                        bankController.filterBanks(value);
                      },
                      decoration: InputDecoration(
                        hintText: 'Search banks...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _bankSearchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _bankSearchController.clear();
                                  bottomSheetSetState(() {}); // Update UI
                                  bankController.filterBanks('');
                                },
                              )
                            : null,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: Color(0xFF444444)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: greenColor, width: 2),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: Color(0xFF444444)),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        filled: true,
                        fillColor: Colors.grey[50],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Bank list
                  Expanded(
                    child: Obx(() {
                      if (bankController.banks.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircularProgressIndicator(color: greenColor),
                              const SizedBox(height: 16),
                              const Text(
                                'Loading banks...',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF444444),
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      if (bankController.filteredBanks.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.search_off,
                                  size: 48, color: Colors.grey[400]),
                              const SizedBox(height: 16),
                              const Text(
                                'No banks found',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF444444),
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Try a different search term',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF444444),
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: bankController.filteredBanks.length,
                        itemBuilder: (context, index) {
                          final bank = bankController.filteredBanks[index];
                          final isSelected = bank == selectedBank;

                          return InkWell(
                            onTap: () {
                              // Close bottom sheet first
                              Navigator.pop(bottomSheetContext);
                              // Update parent widget state after bottom sheet closes
                              Future.microtask(() {
                                if (mounted) {
                                  setState(() {
                                    selectedBank = bank;
                                    dropDownError = "";
                                  });
                                }
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 16, horizontal: 12),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? greenColor.withOpacity(0.1)
                                    : Colors.transparent,
                                border: Border(
                                  bottom: BorderSide(
                                    color: Colors.grey[200]!,
                                    width: 0.5,
                                  ),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      bank,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: isSelected
                                            ? FontWeight.w600
                                            : FontWeight.w400,
                                        color: isSelected
                                            ? greenColor
                                            : const Color(0xFF444444),
                                      ),
                                    ),
                                  ),
                                  if (isSelected)
                                    Icon(
                                      Icons.check_circle,
                                      color: greenColor,
                                      size: 20,
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    }),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _bankSearchController.dispose();
    super.dispose();
  }

  Future fetchAccountDetails() async {
    return bankController.resolveBankModel!.data!.data!.accountName;
  }

  final transactionController = Get.find<TransactionController>();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
            onPressed: () {
              Get.back();
            },
            icon: const Icon(
              Icons.arrow_back,
              color: Colors.black,
            )),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ListView(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: greenColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.account_balance_wallet,
                            color: greenColor,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Send to bank',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1A1A1A),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Transfer funds to your bank account',
                                style: TextStyle(
                                  color:
                                      const Color(0xFF444444).withOpacity(0.7),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    sizeVer(20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.orange.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: Colors.orange[700],
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'A withdrawal fee of NGN 15 will be charged',
                              style: TextStyle(
                                color: Colors.orange[700],
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    sizeVer(20),
                    Form(
                      key: _sendBankKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Bank',
                            style: TextStyle(
                              color: Color(0xFF444444),
                              fontSize: 16,
                              fontFamily: 'Proxima Nova',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          sizeVer(8),
                          // Bank selection field
                          InkWell(
                            onTap: _showBankSelectionBottomSheet,
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 18),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: dropDownError.isNotEmpty
                                      ? Colors.red
                                      : selectedBank.isNotEmpty
                                          ? greenColor
                                          : const Color(0xFF444444),
                                  width: selectedBank.isNotEmpty ? 2 : 1,
                                ),
                                borderRadius: BorderRadius.circular(12),
                                color: selectedBank.isNotEmpty
                                    ? greenColor.withOpacity(0.05)
                                    : Colors.transparent,
                              ),
                              child: Row(
                                children: [
                                  if (selectedBank.isNotEmpty) ...[
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: greenColor.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(
                                        Icons.account_balance,
                                        color: greenColor,
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                  ],
                                  Expanded(
                                    child: Text(
                                      selectedBank.isEmpty
                                          ? 'Select your bank'
                                          : selectedBank,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: selectedBank.isNotEmpty
                                            ? FontWeight.w600
                                            : FontWeight.w400,
                                        color: selectedBank.isEmpty
                                            ? const Color(0xff444444)
                                                .withOpacity(0.6)
                                            : greenColor,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    Icons.keyboard_arrow_down,
                                    color: selectedBank.isNotEmpty
                                        ? greenColor
                                        : const Color(0xFF444444),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Text(
                            dropDownError,
                            style: const TextStyle(color: Colors.red),
                          ),
                          sizeVer(15),
                          EnterFormText(
                            onChanged: (value) async {
                              _accountNumber.text = value;
                              if (_accountNumber.text.length == 10 &&
                                  selectedBank.isNotEmpty) {
                                setState(() {
                                  isLoadingAccountName = true;
                                });
                                try {
                                  String? bankName =
                                      await bankController.fetchAccountName(
                                    selectedBank,
                                    _accountNumber.text.trim(),
                                  );

                                  setState(() {
                                    if (bankController.resolveBankModel !=
                                            null &&
                                        bankController.resolveBankModel!.data !=
                                            null &&
                                        bankController
                                                .resolveBankModel!.data!.data !=
                                            null) {
                                      bankController.resolveBankModel!.data!
                                          .data!.accountName = bankName;
                                    }
                                    isLoadingAccountName = false;
                                  });
                                } catch (error) {
                                  setState(() {
                                    isLoadingAccountName = false;
                                  });
                                }
                              } else {
                                setState(() {
                                  isLoadingAccountName = false;
                                });
                              }
                            },
                            controller: _accountNumber,
                            keyboardType: TextInputType.number,
                            label: 'Account number',
                            hint: 'Enter your account number',
                            validator: inputValidator,
                          ),
                          if (isLoadingAccountName ||
                              (bankController.resolveBankModel != null &&
                                  bankController.resolveBankModel!.data !=
                                      null &&
                                  bankController.resolveBankModel!.data!.data !=
                                      null &&
                                  bankController.resolveBankModel!.data!.data!
                                          .accountName !=
                                      null &&
                                  bankController.resolveBankModel!.data!.data!
                                      .accountName!.isNotEmpty))
                            Container(
                              margin: const EdgeInsets.only(top: 8),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: greenColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: greenColor.withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  if (isLoadingAccountName) ...[
                                    SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: greenColor,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      'Resolving account name...',
                                      style: TextStyle(
                                        color: greenColor,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ] else ...[
                                    Icon(
                                      Icons.verified,
                                      color: greenColor,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Account Name',
                                            style: TextStyle(
                                              color:
                                                  greenColor.withOpacity(0.7),
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            bankController.resolveBankModel!
                                                .data!.data!.accountName!,
                                            style: TextStyle(
                                              color: greenColor,
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          sizeVer(5),
                          EnterFormText(
                            controller: _amount,
                            keyboardType: TextInputType.number,
                            label: 'Amount',
                            hint: 'Enter the amount you want to transfer',
                            validator: inputValidator,
                          ),
                          sizeVer(10),
                          EnterFormText(
                            controller: _narration,
                            keyboardType: TextInputType.number,
                            label: 'Narration (optional)',
                            hint: 'Enter your narration',
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ),
              LongGradientButton(
                  isLoading: isLoading,
                  title: "Proceed",
                  onPressed: () async {
                    selectedBank.isEmpty
                        ? setState(() {
                            dropDownError = "Select a bank";
                          })
                        : setState(() {
                            dropDownError = "";
                          });
                    String balance =
                        transactionController.balanceModel!.value.balance ?? '';
                    if (bankController
                                .resolveBankModel?.data?.data?.accountName! ==
                            null ||
                        bankController.resolveBankModel!.data!.data!
                            .accountName!.isEmpty) {
                      ErrorSnackbar.show(
                          context, "Account name retrieval failed");
                    }
                    if (int.parse(_amount.text) < 0) {
                      ErrorSnackbar.show(
                          context, "You can't withdraw this amount");
                    } else if (_amount.text.compareTo(balance) > 0) {
                      ErrorSnackbar.show(context, "Insufficient fund");
                    } else {
                      bool isValid = _sendBankKey.currentState!.validate();
                      if (bankController.resolveBankModel != null &&
                          bankController.resolveBankModel!.data != null &&
                          bankController.resolveBankModel!.data!.data != null &&
                          bankController
                                  .resolveBankModel!.data!.data!.accountName !=
                              null &&
                          bankController.resolveBankModel!.data!.data!
                              .accountName!.isNotEmpty) {
                        if (isValid! &&
                            bankController.resolveBankModel!.data!.data!
                                .accountName!.isNotEmpty &&
                            selectedBank.isNotEmpty) {
                          setState(() {
                            isLoading = true;
                          });
                          try {
                            await Get.to(() => SendPasscode(), arguments: {
                              "bankName": selectedBank,
                              "accountNumber": _accountNumber.text,
                              "amount": _amount.text,
                              "narration": _narration.text
                            });
                            // Reset loading when returning from passcode screen
                            if (mounted) {
                              setState(() {
                                isLoading = false;
                              });
                            }
                          } catch (e) {
                            if (mounted) {
                              setState(() {
                                isLoading = false;
                              });
                            }
                          }
                        }
                      }
                    }
                  })
            ],
          ),
        ),
      ),
    );
  }
}

class SendPasscode extends StatefulWidget {
  @override
  State<SendPasscode> createState() => _SendPasscodeState();
}

class _SendPasscodeState extends State<SendPasscode> with BiometricAuthMixin {
  bool isLoading = false;
  bool _biometricAvailable = false;

  PasscodeController passcodeController = Get.put(PasscodeController());

  TransactionController transactionController =
      Get.put(TransactionController());

  final TextEditingController _passCodeController = TextEditingController();
  final bankController = Get.find<BankController>();

  dynamic argument = Get.arguments;

  late String bankName = argument['bankName'];

  late String accountNumber = argument['accountNumber'];

  late String amount = argument['amount'];

  late String narration = argument['narration'];

  @override
  void initState() {
    super.initState();
    // Check biometric availability asynchronously and update state
    _checkBiometricAvailability();
  }

  Future<void> _checkBiometricAvailability() async {
    await checkBiometricAvailability();
    if (mounted) {
      setState(() {
        _biometricAvailable = isBiometricAvailable;
      });
    }

    // If still not available, try one more time after a delay
    if (!_biometricAvailable && mounted) {
      await Future.delayed(const Duration(milliseconds: 500));
      await checkBiometricAvailability();
      if (mounted) {
        setState(() {
          _biometricAvailable = isBiometricAvailable;
        });
      }
    }
  }

  Future<void> _executeTransaction() async {
    setState(() {
      isLoading = true;
    });

    try {
      bool transactionSucces = await transactionController.transferFunds(
          double.parse(amount),
          accountNumber,
          bankName,
          narration,
          bankController.resolveBankModel!.data!.data!.accountName!);

      if (mounted) {
        setState(() {
          isLoading = false;
        });

        if (transactionSucces == true) {
          log("Successful Transaction");
          SuccessSnackbar.show(context, 'Successful Transaction');
          _showSuccessDialog();
        } else {
          log("Failed Transaction");
          ErrorSnackbar.show(context, 'Transaction Failed');
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
        ErrorSnackbar.show(context, 'Transaction error: $e');
      }
    }
  }

  Future<void> _handleBiometricAuth() async {
    await handleBiometricAuth(
      onSuccess: _executeTransaction,
      onError: (error) {
        if (mounted) {
          ErrorSnackbar.show(context, error);
        }
      },
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            height: 100,
            child: AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Center(
                child: Icon(
                  Icons.check_circle_outlined,
                  size: 60,
                  color: greenColor,
                ),
              ),
              content: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Text(
                  'Transaction Successful',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xff292D32),
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 30.0),
                  child: DialogGradientButton(
                    title: 'Finish',
                    onPressed: () async {
                      print("Proceeded");
                      Get.offAll(() => HomePage(navIndex: 1));
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: const Color(0xffF1F1F1),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
              onPressed: () {
                Get.back();
              },
              icon: const Icon(
                Icons.arrow_back,
                size: 20,
                color: Color(0xff292D32),
              )),
        ),
        body: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: ListView(
                  children: [
                    Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 0.0),
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                // crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Four Digit Passcode',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                          fontSize: 26,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF1A1A1A))),
                                  const SizedBox(height: 12),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 20.0),
                                    child: const Text(
                                        'Enter your four digit password to withdraw from your account',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w400,
                                            color: Color(0xFF444444),
                                            height: 1.5)),
                                  ),
                                  const SizedBox(height: 40),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 40.0),
                                    child: PinCodeTextField(
                                      controller: _passCodeController,
                                      obscureText: true,
                                      pinTheme: PinTheme(
                                        shape: PinCodeFieldShape.box,
                                        borderRadius: BorderRadius.circular(5),
                                        borderWidth: 1,
                                        fieldHeight: 60.0,
                                        fieldWidth: 52.0,
                                        activeColor: greenColor,
                                        selectedColor: greenColor,
                                        inactiveColor: const Color(0xff444444),
                                        disabledColor: const Color(0xff444444),
                                      ),
                                      appContext: context,
                                      length: 4,
                                      onChanged: (String value) {
                                        print(value);
                                      },
                                    ),
                                  ),
                                  SizedBox(
                                      // height: 400,
                                      // width: 310,
                                      child: NumPad(
                                    controller: _passCodeController,
                                    delete: () {},
                                    faceIdFunction: _biometricAvailable
                                        ? _handleBiometricAuth
                                        : null,
                                  )),
                                ],
                              ),
                            ),
                          ],
                        )),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: LongGradientButton(
                  isLoading: isLoading,
                  onPressed: () async {
                    setState(() {
                      isLoading = true;
                    });
                    try {
                      // Verify passcode first
                      bool isPasscode = await passcodeController.verifyPasscode(
                          _passCodeController.text, context);
                      if (isPasscode == true) {
                        // Passcode verified, execute transaction
                        await _executeTransaction();
                      } else {
                        if (mounted) {
                          setState(() {
                            isLoading = false;
                          });
                        }
                        ErrorSnackbar.show(context, 'Incorrect passcode');
                      }
                    } catch (e) {
                      debugPrint("Transaction error: $e");
                      if (mounted) {
                        setState(() {
                          isLoading = false;
                        });
                      }
                    }
                  },
                  title: 'Proceed',
                ),
              )
            ],
          ),
        ));
  }
}
