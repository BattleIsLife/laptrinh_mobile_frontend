import 'package:flutter/material.dart';

import '../controllers/saving_controller.dart';
import '../models/saving_goal_model.dart';
import 'saving_form_view.dart';

/// Màn hình chính Quản lý Mục tiêu tiết kiệm.
class SavingsView extends StatefulWidget {
  final String? token;
  final SavingController? controller;

  const SavingsView({super.key, this.token, this.controller});

  @override
  State<SavingsView> createState() => _SavingsViewState();
}

class _SavingsViewState extends State<SavingsView> {
  late final SavingController _controller;
  final ScrollController _scrollController = ScrollController();
  bool _ownsController = false;

  @override
  void initState() {
    super.initState();
    if (widget.controller != null) {
      _controller = widget.controller!;
    } else {
      _controller = SavingController(token: widget.token);
      _ownsController = true;
    }

    _scrollController.addListener(_onScroll);
    _controller.fetchSavings();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 150) {
      _controller.loadMoreSavings();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  String _formatVnd(num amount) {
    final isNegative = amount < 0;
    final absRounded = amount.abs().toStringAsFixed(0);
    final formatted = absRounded.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
    final signed =
        isNegative && absRounded != '0' ? '-$formatted' : formatted;
    return '$signed đ';
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  Future<void> _openForm([SavingGoalModel? goal]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SavingFormView(
          controller: _controller,
          goalToEdit: goal,
        ),
      ),
    );
  }

  Future<void> _showDepositDialog(SavingGoalModel goal) async {
    final amountController = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Đóng tiền vào "${goal.name}"'),
        content: TextField(
          controller: amountController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Số tiền muốn nạp',
            hintText: 'Ví dụ: 500000',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () async {
              final success = await _controller.depositMoney(
                goal: goal,
                depositText: amountController.text,
              );
              if (ctx.mounted) {
                Navigator.pop(ctx, success);
              }
            },
            child: const Text('Xác nhận'),
          ),
        ],
      ),
    );

    amountController.dispose();

    if (ok != null && mounted) {
      _showSnackBar(
        ok
            ? (_controller.successMessage ?? 'Đã cập nhật số tiền tích lũy')
            : (_controller.errorMessage ?? 'Đóng tiền thất bại'),
        isError: !ok,
      );
    }
  }

  Future<void> _confirmDelete(SavingGoalModel goal) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa mục tiêu tiết kiệm'),
        content: Text('Bạn có chắc muốn xóa mục tiêu "${goal.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final ok = await _controller.deleteSaving(goal.id);
      if (!mounted) return;
      _showSnackBar(
        ok
            ? (_controller.successMessage ??
                'Đã xóa mục tiêu tiết kiệm thành công')
            : (_controller.errorMessage ?? 'Xóa mục tiêu tiết kiệm thất bại!!'),
        isError: !ok,
      );
    }
  }

  Future<void> _showFilterDialog() async {
    final now = DateTime.now();
    int selectedMonth = _controller.filterMonth ?? now.month;
    int selectedYear = _controller.filterYear ?? now.year;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Lọc theo tháng / năm'),
          content: Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<int>(
                  initialValue: selectedMonth,
                  decoration: const InputDecoration(
                    labelText: 'Tháng',
                    border: OutlineInputBorder(),
                  ),
                  items: List.generate(12, (i) => i + 1)
                      .map(
                        (m) => DropdownMenuItem(value: m, child: Text('$m')),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setDialogState(() => selectedMonth = val);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<int>(
                  initialValue: selectedYear,
                  decoration: const InputDecoration(
                    labelText: 'Năm',
                    border: OutlineInputBorder(),
                  ),
                  items: List.generate(6, (i) => now.year - 2 + i)
                      .map(
                        (y) => DropdownMenuItem(value: y, child: Text('$y')),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setDialogState(() => selectedYear = val);
                  },
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                _controller.clearDateFilter();
              },
              child: const Text('Bỏ lọc'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                _controller.setDateFilter(selectedMonth, selectedYear);
              },
              child: const Text('Áp dụng'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mục tiêu tiết kiệm'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_alt),
            tooltip: 'Lọc theo tháng/năm',
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Thêm mục tiêu'),
      ),
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          if (_controller.isLoading && _controller.savings.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              // Tổng quan tiết kiệm
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tổng tiền đã tiết kiệm / Mục tiêu',
                      style: TextStyle(fontSize: 14, color: Colors.black54),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_formatVnd(_controller.totalSaved)} / ${_formatVnd(_controller.totalTarget)}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    if (_controller.filterMonth != null &&
                        _controller.filterYear != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          'Đang lọc: Tháng ${_controller.filterMonth}/${_controller.filterYear}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.blue,
                          ),
                        ),
                      ),
                    if (_controller.savings.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          _controller.totalPages != null
                              ? 'Trang ${_controller.currentPage}/${_controller.totalPages} • Đang hiển thị ${_controller.savings.length} mục tiêu'
                              : 'Trang ${_controller.currentPage} • Đang hiển thị ${_controller.savings.length} mục tiêu',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // Danh sách mục tiêu tiết kiệm
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => _controller.fetchSavings(),
                  child: _controller.savings.isEmpty
                      ? ListView(
                          children: [
                            const SizedBox(height: 100),
                            Center(
                              child: Text(
                                _controller.errorMessage ??
                                    'Chưa có mục tiêu tiết kiệm nào',
                              ),
                            ),
                          ],
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.fromLTRB(12, 0, 12, 80),
                          itemCount: _controller.savings.length + 1,
                          itemBuilder: (context, index) {
                            if (index == _controller.savings.length) {
                              if (_controller.isLoadingMore) {
                                return const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 16),
                                  child: Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                );
                              }
                              if (_controller.hasMore) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  child: Center(
                                    child: OutlinedButton.icon(
                                      onPressed: _controller.loadMoreSavings,
                                      icon: const Icon(Icons.expand_more),
                                      label: const Text('Tải thêm mục tiêu'),
                                    ),
                                  ),
                                );
                              }
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                child: Center(
                                  child: Text(
                                    'Đã hiển thị tất cả ${_controller.savings.length} mục tiêu tiết kiệm',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ),
                              );
                            }

                            final goal = _controller.savings[index];
                            final percent = (goal.progress * 100).toInt();

                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Row(
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  goal.name,
                                                  style: const TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                              if (goal.isEmergency) ...[
                                                const SizedBox(width: 8),
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 2,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: Colors.orange.shade50,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      12,
                                                    ),
                                                    border: Border.all(
                                                      color:
                                                          Colors.orange.shade300,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    'Khẩn cấp',
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: Colors
                                                          .orange.shade800,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                        PopupMenuButton<String>(
                                          onSelected: (value) {
                                            if (value == 'deposit') {
                                              _showDepositDialog(goal);
                                            } else if (value == 'edit') {
                                              _openForm(goal);
                                            } else if (value == 'delete') {
                                              _confirmDelete(goal);
                                            }
                                          },
                                          itemBuilder: (_) => const [
                                            PopupMenuItem(
                                              value: 'deposit',
                                              child: Text('Đóng tiền'),
                                            ),
                                            PopupMenuItem(
                                              value: 'edit',
                                              child: Text('Sửa'),
                                            ),
                                            PopupMenuItem(
                                              value: 'delete',
                                              child: Text(
                                                'Xóa',
                                                style: TextStyle(
                                                  color: Colors.red,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    Text(
                                      goal.isEmergency
                                          ? 'Trạng thái: ${goal.statusLabel} • Mục tiêu khẩn cấp'
                                          : 'Trạng thái: ${goal.statusLabel} • Hạn: ${goal.shortTargetDate}',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: Colors.black54,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    LinearProgressIndicator(
                                      value: goal.progress,
                                      minHeight: 8,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          '${_formatVnd(goal.currentAmount)} / ${_formatVnd(goal.targetAmount)}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        Text(
                                          '$percent%',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.blue,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Đóng hàng tháng: ${_formatVnd(goal.monthlyContribution)}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
