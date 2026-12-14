import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../models/debt.dart';
import '../controllers/debt_controller.dart';

class AddDebtSheet extends StatefulWidget {
  final DebtController debtController;
  const AddDebtSheet({super.key, required this.debtController});
  @override
  State<AddDebtSheet> createState() => _AddDebtSheetState();
}

class _AddDebtSheetState extends State<AddDebtSheet> {
  final _formKey = GlobalKey<FormState>(); //giúp gọi lệnh kiểm tra tất cả các ô nhập liệu mà ko cần kiểm tra từng ô
  DateTime _startDate = DateTime.now();
  double? _estimatedMonthly;
  DateTime _endDate = DateTime(2050);
  final List<String> _bankOptions = [
    'VPBank',
    'Home Credit',
    'Vietcombank',
    'FE Credit',
  ];
  String _selectedLender = 'VPBank';
  String _selectedDebtType = 'CREDIT_CARD';
  final _totalAmountCtrl = TextEditingController(text: '100000000');
  final _remainingAmountCtrl = TextEditingController(text: '75000000');
  final _monthlyPaymentCtrl = TextEditingController(text: '-');
  final _interestRateCtrl = TextEditingController(text: '12.5');

  bool get _hasValidDateRange =>
      DateUtils.dateOnly(_endDate).isAfter(DateUtils.dateOnly(_startDate));
  @override
  void dispose() {
    _totalAmountCtrl.dispose();
    _remainingAmountCtrl.dispose();
    _monthlyPaymentCtrl.dispose();
    _interestRateCtrl.dispose();
    super.dispose();
  }

  String formatVnd(double amount) {
    return amount.round().toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
  }

  int _countInstallments() {
    final start = DateUtils.dateOnly(_startDate);
    final end = DateUtils.dateOnly(_endDate);
    if (!end.isAfter(start)) return 0;

    final dueDay = start.day;
    int year = start.year;
    int month =
        start.month + 2; // Khớp với backend hiện tại (getUTCMonth() + 2)
    int count = 0;

    while (true) {
      if (month > 12) {
        year += (month - 1) ~/ 12;
        month = (month - 1) % 12 + 1;
      }
      final lastDay = DateUtils.getDaysInMonth(year, month);
      final dueDate = DateTime(
        year,
        month,
        dueDay > lastDay ? lastDay : dueDay,
      );

      if (dueDate.isAfter(end)) break;
      count++;
      month++;
    }
    return count;
  }

  void _calculateMonthly() {
    final remaining = double.tryParse(_remainingAmountCtrl.text) ?? 0;
    final n = _countInstallments();
    if (remaining <= 0 || n <= 0) {
      setState(() {
        _estimatedMonthly = null;
        _monthlyPaymentCtrl.text = '—';
      });
      return;
    }

    final remainingMinor = (remaining * 100).round();
    final baseMinor = remainingMinor ~/ n;
    final rounded = baseMinor / 100.0;

    setState(() {
      _estimatedMonthly = rounded;
      _monthlyPaymentCtrl.text = formatVnd(rounded);
    });
  }

  @override
  void initState() {
    super.initState();
    _remainingAmountCtrl.addListener(_calculateMonthly);
    _calculateMonthly();
  }

  void _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_hasValidDateRange || _countInstallments() <= 0) return;

    final debt = Debt(
      id: '', // backend tự sinh
      userId: '', // lấy từ auth session
      lenderName: _selectedLender,
      debtType: _selectedDebtType,
      totalAmount: double.parse(_totalAmountCtrl.text),
      remainingAmount: double.parse(_remainingAmountCtrl.text),
      monthlyPayment: _estimatedMonthly ?? 0,
      interestRate: double.parse(_interestRateCtrl.text),
      startDate: _startDate,
      endDate: _endDate,
      dueDayOfMonth: _startDate.day, // mặc định lấy ngày bắt đầu
      status: 'active',
      createdAt: DateTime.now(), // client tạm, backend sẽ ghi đè
      updatedAt: DateTime.now(),
    );
    final bool success = await widget.debtController.adddebt(debt);
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Thêm khoản nợ thành công!')),
      );
      Navigator.of(context).pop(true);
    } else {
      if (widget.debtController.fieldErrors.isNotEmpty) {
        setState(() {});
      } else {
        final error =
            widget.debtController.errorMessage ?? 'Lỗi không xác định';
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error)));
      }
    }
  }

  Future<void> _pickDate({
    required DateTime initialDate,
    required ValueChanged<DateTime>
    onDateSelected, // Hàm callback trả về ngày người dùng vừa chọn})
  }) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate, // Ngày hiển thị mặc định khi mở lịch lên
      firstDate: DateTime(
        2015,
      ), // Ngày nhỏ nhất người dùng được phép chọn (ví dụ năm 2015)
      lastDate: DateTime(2050),
      helpText: 'CHỌN NGÀY',
      cancelText: 'HỦY',
      confirmText: 'CHỌN',
    );
    if (picked != null) {
      onDateSelected(picked); // Truyền ngày mới về để cập nhật State
    }
  }

  Widget _buildDateField({
    required String label,
    required DateTime selectedDate,
    required VoidCallback onTap,
  }) {
    // Format ngày tháng năm thành dạng dd/MM/yyyy
    final String formattedDate =
        '${selectedDate.day.toString().padLeft(2, '0')}/'
        '${selectedDate.month.toString().padLeft(2, '0')}/'
        '${selectedDate.year}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap, // Khi bấm vào ô này sẽ kích hoạt hàm mở lịch ở Bước 1
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  formattedDate,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 18,
                  color: Color(0xFF2563EB),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 60,
        backgroundColor: const Color(0xFFF7F8FC),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        actions: const [
          Icon(Icons.more_vert, color: Color(0xFF475569)),
          SizedBox(width: 12),
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: Color(0xFF1E40AF),
              child: Icon(Icons.person_outline, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: widget.debtController,
        builder: (context, _) => Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.post_add_rounded,
                        color: Color(0xFF1E40AF),
                        size: 32,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Thêm khoản nợ mới',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Nhập thông tin hợp đồng vay để hệ thống tự động phân tích tài chính.',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF475569),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Tổ chức cho vay / Ngân hàng *',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField(
                  value: _selectedLender,
                  items: _bankOptions.map((bank) {
                    return DropdownMenuItem(value: bank, child: Text(bank));
                  }).toList(),
                  onChanged: (val) => setState(() => _selectedLender = val!),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    ChoiceChip(
                      label: const Text('Vay tín chấp'),
                      selected: _selectedDebtType == 'CREDIT_CARD', //biến kiểu bool quyết định thẻ này được chọn ko
                      onSelected: (_) =>
                          setState(() => _selectedDebtType = 'CREDIT_CARD'),
                    ),
                    ChoiceChip(
                      label: const Text('Vay trả góp'),
                      selected: _selectedDebtType == 'INSTALLMENT',
                      onSelected: (_) =>
                          setState(() => _selectedDebtType = 'INSTALLMENT'),
                    ),
                    ChoiceChip(
                      label: const Text('Vay thế chấp'),
                      selected: _selectedDebtType == 'MORTGAGE',
                      onSelected: (_) =>
                          setState(() => _selectedDebtType = 'MORTGAGE'),
                    ),
                    ChoiceChip(
                      label: const Text('Vay cá nhân'),
                      selected: _selectedDebtType == 'PERSONAL',
                      onSelected: (_) =>
                          setState(() => _selectedDebtType = 'PERSONAL'),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text(
                  'Tổng số tiền vay ban đầu (Gốc) *',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _totalAmountCtrl, // dùng để lưu lại giá trị biến
                  autovalidateMode: AutovalidateMode
                      .onUserInteraction, //tự động kiểm tra lại và xoá chữ đỏ
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    suffixText: 'VND',
                    border: OutlineInputBorder(),
                    errorText:
                        widget.debtController.fieldErrors['total_amount'],
                  ),
                  onChanged: (_) {
                    widget.debtController.clearFieldError('total_amount');
                  },
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Vui lòng nhập số tiền vay';
                    }
                    final amount = double.tryParse(value.trim());
                    if (amount == null) {
                      return 'Vui lòng nhập đúng định dạng số';
                    }
                    if (amount <= 0) {
                      return 'Số tiền phải lớn hơn 0';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                const Text(
                  'Dư nợ còn lại *',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _remainingAmountCtrl,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    suffixText: 'đ',
                    border: const OutlineInputBorder(),
                    errorText:
                        widget.debtController.fieldErrors['remaining_amount'],
                  ),
                  onChanged: (_) {
                    widget.debtController.clearFieldError('remaining_amount');
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Vui lòng nhập dư nợ còn lại';
                    }
                    if (double.tryParse(value) == null) {
                      return 'Số tiền không hợp lệ';
                    }
                    final remaining = double.parse(value);
                    final total = double.tryParse(_totalAmountCtrl.text) ?? 0;
                    if (remaining <= 0) {
                      return 'Dư nợ phải lớn hơn 0';
                    }
                    if (remaining > total) {
                      return 'Dư nợ không được lớn hơn tổng tiền vay';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                const Text(
                  'Trả mỗi tháng *',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _monthlyPaymentCtrl,
                  readOnly: true,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    suffixText: 'đ/th',
                    border: OutlineInputBorder(),
                    filled: true, // ← thêm
                    fillColor: const Color(0xFFF1F5F9),
                    errorText:
                        widget.debtController.fieldErrors['monthly_payment'],
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Lãi suất năm (%/năm)',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _interestRateCtrl,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    suffixText: '%/năm',
                    border: OutlineInputBorder(),
                    errorText:
                        widget.debtController.fieldErrors['interest_rate'],
                  ),
                  onChanged: (_) {
                    widget.debtController.clearFieldError('interest_rate');
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Vui lòng nhập lãi suất';
                    }
                    if (double.tryParse(value) == null) {
                      return 'Lãi suất không hợp lệ';
                    }
                    final rate = double.parse(value);
                    if (rate < 0 || rate > 100) {
                      return 'Lãi suất phải từ 0 đến 100';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildDateField(
                        label: 'Ngày bắt đầu',
                        selectedDate: _startDate,
                        onTap: () {
                          _pickDate(
                            initialDate: _startDate,
                            onDateSelected: (newDate) {
                              setState(() {
                                _startDate = newDate; // Cập nhật lại ngày bắt đầu khi người dùng chọn xong
                              });
                              _calculateMonthly();
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildDateField(
                        label: 'Dự kiến kết thúc',
                        selectedDate: _endDate,
                        onTap: () {
                          _pickDate(
                            initialDate: _endDate,
                            onDateSelected: (newDate) {
                              setState(() {
                                _endDate = newDate;
                              });
                              _calculateMonthly();
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
                if (!_hasValidDateRange) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Ngày kết thúc phải sau ngày bắt đầu.',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                      fontSize: 12,
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Hủy'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 7,
                      child: ElevatedButton(
                        onPressed: _submitForm,
                        child: const Text(
                          'Lưu khoản nợ',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
