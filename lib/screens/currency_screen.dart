import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../services/currency_service.dart';

class CurrencyScreen extends StatefulWidget {
  const CurrencyScreen({super.key});

  @override
  State<CurrencyScreen> createState() => _CurrencyScreenState();
}

class _CurrencyScreenState extends State<CurrencyScreen> {
  final _amountController = TextEditingController();
  final _currencyService = CurrencyService();

  final List<Map<String, String>> _currencies = [
    {'code': 'USD', 'name': 'Dollar Amerika', 'flag': '🇺🇸'},
    {'code': 'EUR', 'name': 'Euro', 'flag': '🇪🇺'},
    {'code': 'JPY', 'name': 'Yen Jepang', 'flag': '🇯🇵'},
    {'code': 'MYR', 'name': 'Ringgit Malaysia', 'flag': '🇲🇾'},
  ];

  String _selectedCurrencyCode = 'USD';
  double? _convertedResult;
  double? _currentRate;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _convert() async {
    final text = _amountController.text.trim();
    if (text.isEmpty) {
      setState(() => _errorMessage = 'Masukkan jumlah rupiah terlebih dahulu');
      return;
    }

    final amount = double.tryParse(text);
    if (amount == null || amount <= 0) {
      setState(() => _errorMessage = 'Jumlah harus lebih dari 0');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _convertedResult = null;
    });

    try {
      final rates = await _currencyService.fetchRates();

      if (!rates.containsKey(_selectedCurrencyCode)) {
        throw Exception('Kurs tidak tersedia');
      }

      final double rate = (rates[_selectedCurrencyCode] as num).toDouble();
      final double result = amount * rate;

      setState(() {
        _convertedResult = result;
        _currentRate = rate;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage =
            'Gagal mengambil data kurs.\nPastikan koneksi internet tersambung.';
        _isLoading = false;
      });
    }
  }

  String _formatResult(double value, String currencyCode) {
    final int decimals = (currencyCode == 'JPY') ? 0 : 4;
    final formatted = NumberFormat('#,##0.${'0' * decimals}').format(value);
    return '$formatted $currencyCode';
  }

  @override
  Widget build(BuildContext context) {
    final selectedCurrency =
        _currencies.firstWhere((c) => c['code'] == _selectedCurrencyCode);

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      appBar: AppBar(
        title: const Text(
          'Konversi Mata Uang',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF1A6B5A),
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1A6B5A), Color(0xFF2E9E7E)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1A6B5A).withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  )
                ],
              ),
              child: Row(
                children: [
                  const Text('🇮🇩', style: TextStyle(fontSize: 32)),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Rupiah Indonesia',
                          style:
                              TextStyle(color: Colors.white70, fontSize: 12)),
                      Text('IDR',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const Spacer(),
                  const Icon(Icons.arrow_forward, color: Colors.white70),
                  const Spacer(),
                  Text(selectedCurrency['flag']!,
                      style: const TextStyle(fontSize: 32)),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(selectedCurrency['name']!,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 12)),
                      Text(selectedCurrency['code']!,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 6,
                  )
                ],
              ),
              child: TextField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Jumlah Rupiah (IDR)',
                  prefixIcon:
                      Icon(Icons.attach_money, color: Color(0xFF1A6B5A)),
                  border: InputBorder.none,
                  hintText: 'Contoh: 1000000',
                ),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 6,
                  )
                ],
              ),
              child: DropdownButtonFormField<String>(
                value: _selectedCurrencyCode,
                decoration: const InputDecoration(
                  labelText: 'Mata Uang Tujuan',
                  prefixIcon:
                      Icon(Icons.currency_exchange, color: Color(0xFF1A6B5A)),
                  border: InputBorder.none,
                ),
                items: _currencies
                    .map((c) => DropdownMenuItem(
                          value: c['code'],
                          child:
                              Text('${c['flag']} ${c['code']} — ${c['name']}'),
                        ))
                    .toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _selectedCurrencyCode = val;
                      _convertedResult = null;
                      _currentRate = null;
                    });
                  }
                },
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _convert,
              icon: _isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.currency_exchange, color: Colors.white),
              label: Text(
                _isLoading ? 'Mengambil Data...' : 'Konversi Sekarang',
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1A6B5A),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                elevation: 4,
              ),
            ),
            const SizedBox(height: 20),
            if (_errorMessage != null)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ),
            if (_convertedResult != null) ...[
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    )
                  ],
                ),
                child: Column(
                  children: [
                    const Text(
                      'Hasil Konversi',
                      style: TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _formatResult(_convertedResult!, _selectedCurrencyCode),
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A6B5A),
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (_currentRate != null)
                      Text(
                        '1 IDR = ${_currentRate!.toStringAsFixed(6)} $_selectedCurrencyCode',
                        style:
                            const TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    const SizedBox(height: 4),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
