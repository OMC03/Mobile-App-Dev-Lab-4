import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MortgageScreen(),
    ),
  );
}

// ─── Model ────────────────────────────────────────────────────────────────────
class Mortgage {
  double amount;
  int years;
  double rate;

  Mortgage({
    this.amount = 100000.0,
    this.years = 30,
    this.rate = 0.035,
  });

  double monthlyPayment() {
    final mRate = rate / 12;
    if (mRate == 0) return amount / (years * 12);
    final temp = pow(1 / (1 + mRate), years * 12);
    return amount * mRate / (1 - temp);
  }

  double totalPayment() => monthlyPayment() * years * 12;

  String get formattedAmount =>
      '\$${amount.toStringAsFixed(2).replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+\.)'), (m) => '${m[1]},')}';

  String get formattedMonthly =>
      '\$${monthlyPayment().toStringAsFixed(2).replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+\.)'), (m) => '${m[1]},')}';

  String get formattedTotal =>
      '\$${totalPayment().toStringAsFixed(2).replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+\.)'), (m) => '${m[1]},')}';
}

// ─── Screen 1: Results Screen (left screen) ──────────────────────────────────
class MortgageScreen extends StatefulWidget {
  const MortgageScreen({super.key});

  @override
  State<MortgageScreen> createState() => _MortgageScreenState();
}

class _MortgageScreenState extends State<MortgageScreen> {
  Mortgage mortgage = Mortgage();
  bool _termsAccepted = false;

  // Navigate to input screen and wait for updated Mortgage data back
  void _goToInputScreen() async {
    final result = await Navigator.push<Mortgage>(
      context,
      MaterialPageRoute(
        builder: (context) => InputScreen(mortgage: mortgage),
      ),
    );
    // If user pressed Done and returned data, update our state
    if (result != null) {
      setState(() {
        mortgage = result;
        _termsAccepted = false; // reset checkbox on new data
      });
    }
  }

  void _showTermsDialog(bool? checked) {
    if (checked == true) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Terms and Conditions'),
          content: const Text(
            'By accepting, you confirm that you understand and agree to '
            'the mortgage terms, including the interest rate, loan amount, '
            'and total repayment amount shown. This is for informational '
            'purposes only.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                // Declined — uncheck the box
                setState(() => _termsAccepted = false);
                Navigator.pop(ctx);
              },
              child: const Text('Decline'),
            ),
            ElevatedButton(
              onPressed: () {
                // Accepted — keep box checked
                setState(() => _termsAccepted = true);
                Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.black87,
                  foregroundColor: Colors.white),
              child: const Text('Accept'),
            ),
          ],
        ),
      );
    } else {
      setState(() => _termsAccepted = false);
    }
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 160,
            child: Text(label,
                style: const TextStyle(fontSize: 16, color: Colors.grey)),
          ),
          Text(value,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mortgage Calculator'),
        backgroundColor: const Color(0xFF3D5A9E),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            _infoRow('Amount', mortgage.formattedAmount),
            const Divider(),
            _infoRow('Years', '${mortgage.years}'),
            const Divider(),
            _infoRow('Interest Rate', '${(mortgage.rate * 100).toStringAsFixed(2)}%'),
            const Divider(),
            _infoRow('Monthly Payment', mortgage.formattedMonthly),
            const Divider(),
            _infoRow('Total Payment', mortgage.formattedTotal),
            const Divider(),

            // Terms and Conditions checkbox
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Terms and Conditions'),
              value: _termsAccepted,
              onChanged: _showTermsDialog,
              controlAffinity: ListTileControlAffinity.leading,
            ),

            const Spacer(),

            // Modify Data button
            Center(
              child: OutlinedButton(
                onPressed: _goToInputScreen,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 32, vertical: 12),
                ),
                child: const Text('MODIFY DATA'),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// ─── Screen 2: Input Screen (right screen) ───────────────────────────────────
// ─── Screen 2: Input Screen ───────────────────────────────────────────────────
class InputScreen extends StatefulWidget {
  final Mortgage mortgage;

  const InputScreen({super.key, required this.mortgage});

  @override
  State<InputScreen> createState() => _InputScreenState();
}

class _InputScreenState extends State<InputScreen> {
  late TextEditingController _amountController;
  late TextEditingController _rateController;
  late int _selectedYears;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
        text: widget.mortgage.amount.toStringAsFixed(2));
    _rateController = TextEditingController(
        text: widget.mortgage.rate.toStringAsFixed(3));
    _selectedYears = widget.mortgage.years;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  void _onDone() {
    final amount =
        double.tryParse(_amountController.text) ?? widget.mortgage.amount;
    final rate =
        double.tryParse(_rateController.text) ?? widget.mortgage.rate;
    Navigator.pop(
      context,
      Mortgage(amount: amount, years: _selectedYears, rate: rate),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mortgage Calculator'),
        backgroundColor: const Color(0xFF3D5A9E),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Years — Radio Buttons
            const Text('Years',
                style: TextStyle(fontSize: 16, color: Colors.grey)),
            Row(
              children: [10, 15, 30].map((y) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Radio<int>(
                      value: y,
                      groupValue: _selectedYears,
                      onChanged: (val) =>
                          setState(() => _selectedYears = val!),
                    ),
                    Text('$y'),
                    const SizedBox(width: 8),
                  ],
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Amount — TextField
            const Text('Amount',
                style: TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 4),
            TextField(
              controller: _amountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(isDense: true),
            ),
            const SizedBox(height: 20),

            // Interest Rate — TextField
            const Text('Interest Rate',
                style: TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 4),
            TextField(
              controller: _rateController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                hintText: '.035',
                isDense: true,
              ),
            ),
            const SizedBox(height: 32),

            // Done button
            Center(
              child: OutlinedButton(
                onPressed: _onDone,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 40, vertical: 12),
                ),
                child: const Text('DONE'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}