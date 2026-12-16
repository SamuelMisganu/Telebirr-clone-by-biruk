import 'package:flutter/material.dart';
import 'bank_amount_page.dart';

class TransferToBankPage extends StatefulWidget {
  const TransferToBankPage({super.key});

  @override
  State<TransferToBankPage> createState() => _TransferToBankPageState();
}

class _TransferToBankPageState extends State<TransferToBankPage> {
  static const _primaryGreen = Color(0xFF8CC63F);

  String _selectedBank = 'Commercial Bank of Ethiopia';
  final TextEditingController _accountController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();

  final List<String> _banks = const [
    'Commercial Bank of Ethiopia',
    'Dashen Bank',
    'Awash Bank',
    'Bank of Abyssinia',
    'Cooperative Bank of Oromia',
    'Siinqee Bank',
  ];

  final List<Map<String, String>> _recentTransfers = const [
    {
      'name': 'Mr Sagni Efa Besha',
      'bank': 'Commercial Bank of Ethiopia',
      'account': '1000549418',
    },
    {
      'name': 'Ebrahim Nuredin Jemal',
      'bank': 'Commercial Bank of Ethiopia',
      'account': '1000223486',
    },
    {
      'name': 'Mr Samuel Misganaw Fikadu',
      'bank': 'Commercial Bank of Ethiopia',
      'account': '1000696208887',
    },
    {
      'name': 'Mrs Shetu Ahmedin Saliya',
      'bank': 'Commercial Bank of Ethiopia',
      'account': '1000727337',
    },
  ];

  void _goToAmountPage({
    String? presetName,
    String? presetAccount,
    String? presetBank,
  }) {
    final account = (presetAccount ?? _accountController.text).trim();
    final name = (presetName ?? _nameController.text).trim();
    final bank = presetBank ?? _selectedBank;

    if (account.isEmpty || name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter Account No and Account Name'),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BankAmountPage(
          bankName: bank,
          accountNumber: account,
          accountName: name,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _accountController.dispose();
    _nameController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        title: const Text(
          'Transfer to Bank',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                'images/fayda_banner.jpg',
                width: double.infinity,
                fit: BoxFit.fitWidth,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Select Bank',
                    style: TextStyle(fontSize: 13, color: Colors.black54),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.black26),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedBank,
                        isExpanded: true,
                        items: _banks
                            .map((bank) => DropdownMenuItem(
                                  value: bank,
                                  child: Text(
                                    bank,
                                    style: const TextStyle(fontSize: 14.5),
                                  ),
                                ))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedBank = val);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Account No',
                    style: TextStyle(fontSize: 13, color: Colors.black54),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _accountController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: 'Enter bank account number',
                      hintStyle:
                          const TextStyle(color: Colors.black38, fontSize: 14),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 14),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide:
                            const BorderSide(color: _primaryGreen, width: 1.5),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide:
                            const BorderSide(color: _primaryGreen, width: 1.8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Account Name',
                    style: TextStyle(fontSize: 13, color: Colors.black54),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      hintText: 'Enter recipient full name',
                      hintStyle:
                          const TextStyle(color: Colors.black38, fontSize: 14),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 14),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Colors.black26),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide:
                            const BorderSide(color: _primaryGreen, width: 1.8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () => _goToAmountPage(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryGreen,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Next',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Recent',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _recentTransfers.length,
                separatorBuilder: (_, __) =>
                    const Divider(height: 1, indent: 56),
                itemBuilder: (context, index) {
                  final item = _recentTransfers[index];
                  return ListTile(
                    leading: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: _primaryGreen.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.credit_card,
                        color: _primaryGreen,
                        size: 18,
                      ),
                    ),
                    title: Text(
                      item['name']!,
                      style: const TextStyle(
                          fontSize: 14.5, fontWeight: FontWeight.w500),
                    ),
                    subtitle: Text(
                      '${item['bank']} (${item['account']})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 12.5, color: Colors.black54),
                    ),
                    trailing: const Icon(
                      Icons.chevron_right,
                      color: Colors.black38,
                      size: 20,
                    ),
                    onTap: () => _goToAmountPage(
                      presetName: item['name'],
                      presetAccount: item['account'],
                      presetBank: item['bank'],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

