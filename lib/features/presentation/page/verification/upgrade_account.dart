import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:gonana/features/presentation/page/settings/settings.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../consts.dart';
import '../../../controllers/fiat_wallet/account_upgrade_controller.dart';
import '../../widgets/widgets.dart';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image/image.dart' as img;
import 'package:mime/mime.dart';

class AccountUpgradeScreen extends StatefulWidget {
  @override
  _AccountUpgradeScreenState createState() => _AccountUpgradeScreenState();
}

class _AccountUpgradeScreenState extends State<AccountUpgradeScreen> {
  bool isLoading = false;
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();
  String? _selectedTier;
  String? _selectedIdType;
  String? _pepStatus;

  // Controllers for text fields
  final Map<String, TextEditingController> _controllers = {
    // 'accountNumber': TextEditingController(),
    // 'bvn': TextEditingController(),
    // 'nin': TextEditingController(),
    // 'accountName': TextEditingController(),
    'phoneNumber': TextEditingController(),
    // 'email': TextEditingController(),
    'idNumber': TextEditingController(),
    'idIssueDate': TextEditingController(),
    'idExpiryDate': TextEditingController(),
    'houseNumber': TextEditingController(),
    'streetName': TextEditingController(),
    'state': TextEditingController(),
    'city': TextEditingController(),
    'localGovernment': TextEditingController(),
    'nearestLandmark': TextEditingController(),
    'placeOfBirth': TextEditingController(),
  };

  // Image storage
  final Map<String, String> _imageData = {
    'userPhoto': '',
    'idCardFront': '',
    'idCardBack': '',
    'customerSignature': '',
    'utilityBill': '',
    'proofOfAddressVerification': '',
  };

  Future<void> _pickImage(String fieldName) async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      File file = File(image.path);

      // Optional: Check file size (100KB limit)
      final int fileSize = await file.length();
      if (fileSize > 100 * 1024) {
        // 100KB in bytes
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Image size too large! Maximum 100KB')),
        );
        return;
      }

      setState(() {
        _imageData[fieldName] = file.path; // Store file path instead of Base64
      });
    }
  }

  // Method to build a section title
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  // Method to build text fields
  Widget _buildTextField(String label, String key, bool mandatory) {
    return TextFormField(
      controller: _controllers[key],
      decoration: InputDecoration(
        labelText: '$label${mandatory ? '*' : ''}',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Color.fromRGBO(41, 132, 75, 1)),
        ),
      ),
      validator: (value) =>
          mandatory && (value?.isEmpty ?? true) ? 'Required' : null,
    );
  }

  // Method to build date fields
  Widget _buildDateField(String label, String key) {
    return TextFormField(
      controller: _controllers[key],
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Color.fromRGBO(41, 132, 75, 1)),
        ),
      ),
      readOnly: true,
      onTap: () async {
        final DateTime? selectedDate = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(1900),
          lastDate: DateTime(3000),
        );
        if (selectedDate != null) {
          _controllers[key]?.text = '${selectedDate.toLocal()}'.split(' ')[0];
        }
      },
    );
  }

  // Method to build image upload buttons
  Widget _buildImageUpload(String label, String fieldName) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        SizedBox(height: 10),
        ElevatedButton(
          onPressed: () => _pickImage(fieldName),
          child: Text('Upload Image'),
        ),
        SizedBox(height: 10),
        _imageData[fieldName]?.isNotEmpty ?? false
            ? Image.file(
                File(_imageData[fieldName]!),
                height: 100,
                width: 100,
                fit: BoxFit.cover,
              )
            : SizedBox(),
      ],
    );
  }

// Method to submit the form
  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() => isLoading = true);

      try {
        final controller = Get.put(AccountUpgradeController());

        // Convert image paths to Files
        final imageFiles = <String, File>{};
        for (var entry in _imageData.entries) {
          if (entry.value.isNotEmpty) {
            final file = File(entry.value);
            if (await file.exists()) {
              imageFiles[entry.key] = file;
            }
          }
        }

        // Prepare form data
        final formData = {
          ..._controllers.map((key, value) => MapEntry(key, value.text)),
          'tier': _selectedTier,
          'idType': _selectedIdType,
          'pep': _pepStatus,
        };
        print(imageFiles);
        final success = await controller.submitUpgradeRequest(
          formData,
          imageFiles,
        );

        if (success) {
          Get.offAll(() => const Settings());
        }
      } catch (e) {
        Get.snackbar("Error", e.toString(), backgroundColor: Colors.red);
      } finally {
        setState(() => isLoading = false);
      }
    }
  }

  bool isValidFileType(String filePath) {
    final allowedExtensions = ['jpg', 'jpeg', 'png', 'pdf'];
    final fileExtension = filePath.split('.').last.toLowerCase();
    return allowedExtensions.contains(fileExtension);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Account Upgrade'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Basic Information Section
              _buildSectionTitle('Basic Information'),
              // SizedBox(height: 10),
              // _buildTextField('Account Number', 'accountNumber', true),
              // SizedBox(height: 10),
              // _buildTextField('BVN', 'bvn', true),
              // SizedBox(height: 10),
              // _buildTextField('NIN', 'nin', true),
              // SizedBox(height: 10),
              // _buildTextField('Account Name', 'accountName', true),
              SizedBox(height: 10),
              _buildTextField('Phone Number', 'phoneNumber', true),
              // SizedBox(height: 10),
              // _buildTextField('Email', 'email', true),

              // Tier Selection
              _buildSectionTitle('Select KYC Tier'),
              sizeVer(10),
              _buildKycInfoCard(),
              sizeVer(10),
              DropdownButtonFormField<String>(
                value: _selectedTier,
                decoration: InputDecoration(labelText: 'Tier*'),
                items: ['2', '3'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text('Tier $value'),
                  );
                }).toList(),
                onChanged: (value) => setState(() => _selectedTier = value),
                validator: (value) => value == null ? 'Required' : null,
              ),

              // ID Information Section
              _buildSectionTitle('ID Information'),
              SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _selectedIdType,
                decoration: InputDecoration(labelText: 'ID Type*'),
                items: [
                  '1 - National ID (NIN)',
                  '2 - Driver’s License',
                  '3 - Voter’s Card',
                  '4 - International Passport',
                ].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value.split(' - ')[0],
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (value) => setState(() => _selectedIdType = value),
                validator: (value) => value == null ? 'Required' : null,
              ),
              SizedBox(height: 10),
              _buildTextField('ID Number', 'idNumber', true),
              SizedBox(height: 10),
              _buildDateField('ID Issue Date', 'idIssueDate'),
              SizedBox(height: 10),
              _buildDateField('ID Expiry Date', 'idExpiryDate'),
              SizedBox(height: 10),
              _buildImageUpload('User Photo*', 'userPhoto'),
              SizedBox(height: 10),
              _buildImageUpload('ID Front*', 'idCardFront'),
              SizedBox(height: 10),
              _buildImageUpload('ID Back', 'idCardBack'),

              // Address Section
              _buildSectionTitle('Address Information'),
              SizedBox(height: 10),
              _buildTextField('House Number', 'houseNumber', true),
              SizedBox(height: 10),
              _buildTextField('Street Name', 'streetName', true),
              SizedBox(height: 10),
              _buildTextField('State', 'state', true),
              SizedBox(height: 10),
              _buildTextField('City', 'city', true),
              SizedBox(height: 10),
              _buildTextField('Local Government', 'localGovernment', true),
              SizedBox(height: 10),
              _buildTextField('Nearest Landmark', 'nearestLandmark', true),

              // PEP Status
              _buildSectionTitle('Politically Exposed Person'),
              DropdownButtonFormField<String>(
                value: _pepStatus,
                decoration:
                    InputDecoration(labelText: 'Politically Exposed Person*'),
                items: ['YES', 'NO'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (value) => setState(() => _pepStatus = value),
                validator: (value) => value == null ? 'Required' : null,
              ),

              // Additional Documents
              _buildSectionTitle('Additional Documents'),
              _buildImageUpload('Utility Bill*', 'utilityBill'),
              sizeVer(20),
              _buildTextField('Place of Birth', 'placeOfBirth', false),
              if (_selectedTier == '3')
                _buildImageUpload('Proof of Address Verification*',
                    'proofOfAddressVerification'),

              // Signature
              _buildImageUpload('Customer Signature*', 'customerSignature'),

              SizedBox(height: 40),
              Center(
                child: LongGradientButton(
                    title: "Submit Form",
                    onPressed: _submitForm,
                    isLoading: isLoading),
              ),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKycInfoCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'KYC Tier Information',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Divider(),
            Text("\u2022 Tier 1: Max inflow N50,000, balance limit N300,000."),
            Text("\u2022 Tier 2: Max inflow N200,000, balance limit N500,000."),
            Text("\u2022 Tier 3: Max inflow N5 million, no balance limit."),
            SizedBox(height: 10),
            Text("\u2022 Transactions up to N500k: PIN only."),
            Text("\u2022 N500k - N1m: PIN + 2FA."),
            Text("\u2022 Above N1m: Indemnity required."),
            SizedBox(height: 10),
            Text("Note: Creation of virtual account alone means you're tier 1"),
          ],
        ),
      ),
    );
  }
}
