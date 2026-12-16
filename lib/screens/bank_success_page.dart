
import 'dart:math';
import 'package:flutter/material.dart';
import '../widgets/transaction detail.dart';

class BankSuccessPage extends StatefulWidget {
  final double amount;
  final String accountName;
  final String accountNumber;
  final String bankName;
  final double serviceFee;

  const BankSuccessPage({
    super.key,
    required this.amount,
    required this.accountName,
    required this.accountNumber,
    required this.bankName,
    this.serviceFee = 1.00,
  });

  @override
  State<BankSuccessPage> createState() => _BankSuccessPageState();
}

class _BankSuccessPageState extends State<BankSuccessPage> {
  late final String _transactionTime;
  late final String _transactionNumber;

  // Amount + Service Fee
  double get totalAmount => widget.amount + widget.serviceFee;

  @override
  void initState() {
    super.initState();

    _transactionTime = _formatCurrentTime();
    _transactionNumber = _generateTransactionId();

    TransactionHistoryNotifier.add(
      TransactionRecord(
        recipientName: widget.accountName,
        amount: widget.amount,
        time: _transactionTime,
        transactionNumber: _transactionNumber,
      ),
    );
  }

  String _formatCurrentTime() {
    final now = DateTime.now();

    String twoDigits(int n) =>
        n.toString().padLeft(2, '0');

    return '${now.year}/${twoDigits(now.month)}/${twoDigits(now.day)} '
        '${twoDigits(now.hour)}:${twoDigits(now.minute)}:${twoDigits(now.second)}';
  }

  String _generateTransactionId() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random();

    final suffix = List.generate(
      8,
      (index) => chars[random.nextInt(chars.length)],
    ).join();

    return 'DL$suffix';
  }

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF8CC63F);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 22, 18, 22),
          child: Column(
            children: [
              // 1. Download and Share
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () {},
                    child: const Row(
                      children: [
                        Icon(
                          Icons.download_outlined,
                          color: primaryGreen,
                          size: 18,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Download',
                          style: TextStyle(
                            color: primaryGreen,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () {},
                    child: const Row(
                      children: [
                        Icon(
                          Icons.share_outlined,
                          color: primaryGreen,
                          size: 18,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Share',
                          style: TextStyle(
                            color: primaryGreen,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // 2. Successful Checkmark
              Container(
                width: 50,
                height: 50,
                decoration: const BoxDecoration(
                  color: primaryGreen,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 29,
                ),
              ),

              const SizedBox(height: 9),

              const Text(
                'Successful',
                style: TextStyle(
                  color: primaryGreen,
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),

              const SizedBox(height: 36),

              // 3. Total Amount (Amount + Service Fee)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '-${totalAmount.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF1A1A1A),
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(width: 5),
                  const Text(
                    '(ETB)',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF333333),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              const Divider(
                thickness: 1,
                height: 1,
                color: Color(0xFFF2F2F2),
              ),

              const SizedBox(height: 14),

              // 4. Transaction Details
              _buildDetailRow(
                'Transaction Number:',
                _transactionNumber,
              ),

              const SizedBox(height: 11),

              _buildDetailRow(
                'Transaction Time:',
                _transactionTime,
              ),

              const SizedBox(height: 11),

              _buildDetailRow(
                'Transaction Type:',
                'Transfer To Bank',
              ),

              const SizedBox(height: 11),

              _buildDetailRow(
                'Transaction To:',
                widget.accountName,
              ),

              const SizedBox(height: 11),

              _buildDetailRow(
                'Bank Account Number:',
                widget.accountNumber,
              ),

              const SizedBox(height: 11),

              _buildDetailRow(
                'Bank Name:',
                widget.bankName,
              ),

              const SizedBox(height: 11),

              _buildDetailRow(
                'Service Fee:',
                '-${widget.serviceFee.toStringAsFixed(2)} ETB',
              ),

              const SizedBox(height: 14),

              // 5. QR Code
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: () {},
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.qr_code_2,
                        color: primaryGreen,
                        size: 19,
                      ),
                      SizedBox(width: 5),
                      Text(
                        'QR Code',
                        style: TextStyle(
                          color: primaryGreen,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // 6. Fayda Banner
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  'images/fayda_banner.jpg',
                  width: double.infinity,
                  fit: BoxFit.fitWidth,
                ),
              ),

              const SizedBox(height: 9),

              // 7. Banner Dots
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 6.5,
                    height: 6.5,
                    decoration: const BoxDecoration(
                      color: primaryGreen,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    width: 6.5,
                    height: 6.5,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: primaryGreen,
                        width: 1,
                      ),
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),

              const Spacer(),

              // 8. Finished Button
              SizedBox(
                width: 195,
                height: 44,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).popUntil(
                      (route) => route.isFirst,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGreen,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Finished',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  // Smaller transaction detail fonts
  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: Color(0xFF8C8C8C),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: Color(0xFF1A1A1A),
            ),
          ),
        ),
      ],
    );
  }
}
