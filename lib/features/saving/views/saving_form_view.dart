import 'package:flutter/material.dart';

import '../controllers/saving_controller.dart';
import '../models/saving_goal_model.dart';

/// Màn hình Thêm mới hoặc Sửa Mục tiêu tiết kiệm.
class SavingFormView extends StatefulWidget {
  final SavingController controller;
  final SavingGoalModel? goalToEdit;

  const SavingFormView({
    super.key,
    required this.controller,
    this.goalToEdit,
  });

  @override
  State<SavingFormView> createState() => _SavingFormViewState();
}

class _SavingFormViewState extends State<SavingFormView> {
  late final TextEditingController _nameController;
  late final TextEditingController _targetAmountController;
  late final TextEditingController _monthlyController;
  late final TextEditingController _targetDateController;
  late String _status;

  bool get _isEditing => widget.goalToEdit != null;

  @override
  void initState() {
    super.initState();
    final g = widget.goalToEdit;
    _nameController = TextEditingController(text: g?.name ?? '');
    _targetAmountController = TextEditingController(
      text: g != null ? g.targetAmount.toString() : '',
    );
    _monthlyController = TextEditingController(
      text: g != null ? g.monthlyContribution.toString() : '',
    );
    _targetDateController = TextEditingController(
      text: g?.shortTargetDate ?? '',
    );
    _status = g?.status ?? 'ACTIVE';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetAmountController.dispose();
    _monthlyController.dispose();
    _targetDateController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final initial = DateTime.tryParse(_targetDateController.text) ?? tomorrow;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(now) ? initial : tomorrow,
      firstDate: tomorrow,
      lastDate: DateTime(now.year + 30),
    );

    if (picked != null) {
      final y = picked.year.toString().padLeft(4, '0');
      final m = picked.month.toString().padLeft(2, '0');
      final d = picked.day.toString().padLeft(2, '0');
      setState(() {
        _targetDateController.text = '$y-$m-$d';
      });
    }
  }

  Future<void> _handleSave() async {
    bool ok;
    if (_isEditing) {
      ok = await widget.controller.updateSaving(
        savingId: widget.goalToEdit!.id,
        name: _nameController.text,
        targetAmountText: _targetAmountController.text,
        monthlyContributionText: _monthlyController.text,
        targetDateText: _targetDateController.text,
        status: _status,
        currentAmount: widget.goalToEdit!.currentAmount,
      );
    } else {
      ok = await widget.controller.addSaving(
        name: _nameController.text,
        targetAmountText: _targetAmountController.text,
        monthlyContributionText: _monthlyController.text,
        targetDateText: _targetDateController.text,
      );
    }

    if (!mounted) return;

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.controller.successMessage ?? 'Lưu thành công'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.controller.errorMessage ?? 'Có lỗi xảy ra'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Sửa mục tiêu tiết kiệm' : 'Thêm mục tiêu tiết kiệm',
        ),
      ),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final isLoading = widget.controller.isLoading;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _nameController,
                  enabled: !isLoading,
                  decoration: const InputDecoration(
                    labelText: 'Tên mục tiêu',
                    hintText: 'Ví dụ: Mua laptop mới',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _targetAmountController,
                  enabled: !isLoading,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Số tiền mục tiêu',
                    hintText: 'Ví dụ: 10000000',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _monthlyController,
                  enabled: !isLoading,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Đóng góp hàng tháng',
                    hintText: 'Ví dụ: 1000000',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _targetDateController,
                  readOnly: true,
                  enabled: !isLoading,
                  onTap: _pickDate,
                  decoration: InputDecoration(
                    labelText: 'Ngày hoàn thành (YYYY-MM-DD)',
                    hintText: 'Chọn ngày (không bắt buộc)',
                    helperText: 'Để trống nếu là mục tiêu khẩn cấp',
                    border: const OutlineInputBorder(),
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_targetDateController.text.isNotEmpty)
                          IconButton(
                            icon: const Icon(Icons.clear),
                            tooltip: 'Xóa ngày hoàn thành',
                            onPressed: isLoading
                                ? null
                                : () => setState(
                                    () => _targetDateController.clear(),
                                  ),
                          ),
                        const Padding(
                          padding: EdgeInsets.only(right: 12),
                          child: Icon(Icons.calendar_today),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_isEditing) ...[
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _status,
                    decoration: const InputDecoration(
                      labelText: 'Trạng thái',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'ACTIVE',
                        child: Text('Đang thực hiện (ACTIVE)'),
                      ),
                      DropdownMenuItem(
                        value: 'COMPLETED',
                        child: Text('Hoàn thành (COMPLETED)'),
                      ),
                      DropdownMenuItem(
                        value: 'CANCELLED',
                        child: Text('Đã hủy (CANCELLED)'),
                      ),
                    ],
                    onChanged: isLoading
                        ? null
                        : (val) {
                            if (val != null) setState(() => _status = val);
                          },
                  ),
                ],
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: isLoading ? null : _handleSave,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(_isEditing ? 'Cập nhật' : 'Thêm mục tiêu'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
