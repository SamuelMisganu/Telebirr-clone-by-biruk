import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/balance_info.dart';
import 'bank_success_page.dart';

class BankAmountPage extends StatefulWidget {
  final String bankName;
  final String accountNumber;
  final String accountName;

  const BankAmountPage({
    super.key,
    required this.bankName,
    required this.accountNumber,
    required this.accountName,
  });

  @override
  State<BankAmountPage> createState() => _BankAmountPageState();
}

class _BankAmountPageState extends State<BankAmountPage> {
  static const _primaryGreen = Color(0xFF8CC63F);
  static const _headerPurple = Color(0xFF8E24AA);

  String _amount = '';
  final TextEditingController _feeController =
      TextEditingController(text: '1.00');
  final TextEditingController _notesController = TextEditingController();

  double get _parsedFee => double.tryParse(_feeController.text.trim()) ?? 0.0;

  void _onKeyPress(String value) {
    setState(() {
      if (value == '.' && _amount.contains('.')) return;
      if (_amount.contains('.') && _amount.split('.')[1].length >= 2) return;
      _amount = (_amount == '0' && value != '.') ? value : '$_amount$value';
    });
  }

  void _onBackspace() {
    if (_amount.isNotEmpty) {
      setState(() => _amount = _amount.substring(0, _amount.length - 1));
    }
  }

  void _showConfirmationBottomSheet() {
    final originalAmount = double.tryParse(_amount) ?? 0.0;
    if (originalAmount <= 0) return;

    final serviceFee = _parsedFee;
    final totalAmount = originalAmount + serviceFee;
    final availableBalance = BalanceNotifier.currentBalance.value;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFFF5F6F8),
          borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
        ),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.black87, size: 26),
                onPressed: () => Navigator.pop(sheetContext),
              ),
            ),
            const Text(
              'Transfer To Bank',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 10),
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: totalAmount.toStringAsFixed(2),
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const TextSpan(
                    text: 'ETB',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _buildCard(
              Column(
                children: [
                  _buildFeeRow(
                    'Original Amount',
                    '${originalAmount.toStringAsFixed(2)}ETB',
                  ),
                  const SizedBox(height: 16),
                  _buildFeeRow(
                    'Service fee',
                    '${serviceFee.toStringAsFixed(2)}ETB',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _buildCard(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Payment Method',
                    style: TextStyle(fontSize: 15, color: Colors.black54),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: _primaryGreen.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.account_balance_wallet,
                          color: _primaryGreen,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Balance',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '(Available Balance:${availableBalance.toStringAsFixed(2)}ETB)',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.check_circle,
                        color: _primaryGreen,
                        size: 24,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(sheetContext);
                  _showPinBottomSheet(originalAmount, serviceFee, totalAmount);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryGreen,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Transfer',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  void _showPinBottomSheet(
      double originalAmount, double serviceFee, double totalAmount) {
    String enteredPin = '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (pinContext) => StatefulBuilder(
        builder: (modalContext, setModalState) {
          void onPinDigit(String digit) {
            if (enteredPin.length >= 6) return;
            setModalState(() => enteredPin += digit);

            if (enteredPin.length == 6) {
              Future.delayed(const Duration(milliseconds: 180), () {
                if (!mounted) return;
                Navigator.pop(pinContext);
                BalanceNotifier.deduct(totalAmount);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BankSuccessPage(
                      amount: originalAmount,
                      accountName: widget.accountName,
                      accountNumber: widget.accountNumber,
                      bankName: widget.bankName,
                      serviceFee: serviceFee,
                    ),
                  ),
                );
              });
            }
          }

          void onPinBackspace() {
            if (enteredPin.isEmpty) return;
            setModalState(() {
              enteredPin = enteredPin.substring(0, enteredPin.length - 1);
            });
          }

          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 16, 4),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.close,
                              color: Colors.black87, size: 24),
                          onPressed: () => Navigator.pop(pinContext),
                        ),
                        const Expanded(
                          child: Text(
                            'Enter PIN',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        const SizedBox(width: 40),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: Color(0xFFEEEEEE)),
                  const SizedBox(height: 22),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(6, (index) {
                        final isFilled = index < enteredPin.length;
                        return Container(
                          width: 42,
                          height: 44,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF9FAFB),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: isFilled
                                  ? _primaryGreen
                                  : const Color(0xFFD0D5DD),
                              width: 1.4,
                            ),
                          ),
                          child: isFilled
                              ? Container(
                                  width: 10,
                                  height: 10,
                                  decoration: const BoxDecoration(
                                    color: Colors.black87,
                                    shape: BoxShape.circle,
                                  ),
                                )
                              : null,
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Forgot PIN?',
                    style: TextStyle(
                      color: _primaryGreen,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    color: const Color(0xFFECEEF1),
                    padding: const EdgeInsets.all(4),
                    child: Column(
                      children: [
                        for (final row in [
                          ['1', '2', '3'],
                          ['4', '5', '6'],
                          ['7', '8', '9'],
                        ])
                          Row(
                            children: row
                                .map((d) => _buildPinKey(
                                      label: d,
                                      onTap: () => onPinDigit(d),
                                    ))
                                .toList(),
                          ),
                        Row(
                          children: [
                            const Expanded(child: SizedBox(height: 50)),
                            _buildPinKey(
                                label: '0', onTap: () => onPinDigit('0')),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(3),
                                child: SizedBox(
                                  height: 50,
                                  child: ElevatedButton(
                                    onPressed: onPinBackspace,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: Colors.black87,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                    child: const Icon(Icons.backspace_outlined,
                                        size: 20),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
  Widget _buildPinKey({required String label, required VoidCallback onTap}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: SizedBox(
          height: 50,
          child: ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black87,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            child: Text(
              label,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCard(Widget child) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: child,
      );

  Widget _buildFeeRow(String label, String value) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 15, color: Colors.black54)),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ],
      );

  Widget _buildDigitKey(String label, {int flex = 1}) => Expanded(
        flex: flex,
        child: Padding(
          padding: const EdgeInsets.all(3.0),
          child: SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: () => _onKeyPress(label),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black87,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              child: Text(
                label,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
              ),
            ),
          ),
        ),
      );

  Widget _buildSideKey({
    required Widget child,
    required VoidCallback? onPressed,
    Color bg = Colors.white,
    Color fg = Colors.black87,
  }) =>
      Padding(
        padding: const EdgeInsets.all(3.0),
        child: SizedBox(
          height: 110,
          width: double.infinity,
          child: ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: bg,
              foregroundColor: fg,
              disabledBackgroundColor: bg.withOpacity(0.45),
              disabledForegroundColor: fg.withOpacity(0.8),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            child: child,
          ),
        ),
      );

  @override
  void dispose() {
    _feeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final availableBalance = BalanceNotifier.currentBalance.value;

    return Scaffold(
      resizeToAvoidBottomInset: false,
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
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    color: _headerPurple,
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.credit_card,
                              color: _primaryGreen, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.accountName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${widget.bankName} (${widget.accountNumber})',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Amount',
                          style: TextStyle(fontSize: 13, color: Colors.black54),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Expanded(
                              child: Text(
                                _amount.isEmpty ? '0.00' : _amount,
                                style: TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: _amount.isEmpty
                                      ? Colors.black26
                                      : Colors.black,
                                ),
                              ),
                            ),
                            const Text(
                              '(ETB)',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.black45,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 20),
                        Text(
                          'Balance: ${availableBalance.toStringAsFixed(2)}(ETB)',
                          style: const TextStyle(
                              fontSize: 12.5, color: Colors.black54),
                        ),
                        const Divider(height: 20),
                        Row(
                          children: [
                            const Text(
                              'Service fee (ETB): ',
                              style: TextStyle(
                                  fontSize: 13, color: Colors.black54),
                            ),
                            Expanded(
                              child: TextField(
                                controller: _feeController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                        decimal: true),
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r'^\d*\.?\d{0,2}')),
                                ],
                                onChanged: (_) => setState(() {}),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                                decoration: const InputDecoration(
                                  hintText: '0.00',
                                  hintStyle: TextStyle(
                                      color: Colors.black38, fontSize: 14),
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: TextField(
              controller: _notesController,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                hintText: 'Add notes(optional)',
                hintStyle: TextStyle(color: _primaryGreen, fontSize: 14),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          const Spacer(),
          SafeArea(
            top: false,
            child: Container(
              color: const Color(0xFFECEEF1),
              padding: const EdgeInsets.all(4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      children: [
                        for (final row in [
                          ['1', '2', '3'],
                          ['4', '5', '6'],
                          ['7', '8', '9'],
                        ])
                          Row(
                            children:
                                row.map((d) => _buildDigitKey(d)).toList(),
                          ),
                        Row(
                          children: [
                            _buildDigitKey('0', flex: 2),
                            _buildDigitKey('.'),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Column(
                      children: [
                        _buildSideKey(
                          onPressed: _onBackspace,
                          child: const Icon(Icons.backspace_outlined),
                        ),
                        _buildSideKey(
                          onPressed: (double.tryParse(_amount) ?? 0) > 0
                              ? _showConfirmationBottomSheet
                              : null,
                          bg: _primaryGreen,
                          fg: Colors.white,
                          child: const Text(
                            'Transfer',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

