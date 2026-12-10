import 'package:flutter/material.dart';

import '../controllers/asset_controller.dart';
import '../models/asset_model.dart';
import 'asset_form_view.dart';

/// Màn hình chính Quản lý tài sản cá nhân.
class AssetsView extends StatefulWidget {
  final String? token;
  final AssetController? controller;

  const AssetsView({super.key, this.token, this.controller});

  @override
  State<AssetsView> createState() => _AssetsViewState();
}

class _AssetsViewState extends State<AssetsView> {
  late final AssetController _controller;
  bool _ownsController = false;

  @override
  void initState() {
    super.initState();
    if (widget.controller != null) {
      _controller = widget.controller!;
    } else {
      _controller = AssetController(token: widget.token);
      _ownsController = true;
    }

    _controller.fetchAssets();
  }

  @override
  void dispose() {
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

  Future<void> _openForm([AssetModel? asset]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AssetFormView(
          controller: _controller,
          assetToEdit: asset,
        ),
      ),
    );
  }

  Future<void> _confirmDelete(AssetModel asset) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa tài sản'),
        content: Text('Bạn có chắc muốn xóa tài sản "${asset.name}"?'),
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
      final ok = await _controller.deleteAsset(asset.id);
      if (!mounted) return;
      _showSnackBar(
        ok
            ? (_controller.successMessage ?? 'Đã xóa tài sản thành công')
            : (_controller.errorMessage ?? 'Xóa tài sản thất bại!!'),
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

  IconData _getIconForType(String type) {
    switch (type) {
      case 'REAL_ESTATE':
        return Icons.home_work;
      case 'VEHICLE':
        return Icons.directions_car;
      case 'GOLD':
        return Icons.diamond;
      case 'STOCK':
        return Icons.trending_up;
      case 'CASH':
        return Icons.payments;
      default:
        return Icons.inventory_2;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý tài sản'),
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
        label: const Text('Thêm tài sản'),
      ),
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          if (_controller.isLoading && _controller.assets.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              // Tổng giá trị tài sản
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tổng giá trị tài sản',
                      style: TextStyle(fontSize: 14, color: Colors.black54),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatVnd(_controller.totalValue),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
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
                  ],
                ),
              ),

              // Danh sách tài sản
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _controller.fetchAssets,
                  child: _controller.assets.isEmpty
                      ? ListView(
                          children: [
                            const SizedBox(height: 100),
                            Center(
                              child: Text(
                                _controller.errorMessage ??
                                    'Chưa có tài sản nào',
                              ),
                            ),
                          ],
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          itemCount: _controller.assets.length,
                          itemBuilder: (context, index) {
                            final asset = _controller.assets[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              child: ListTile(
                                leading: Icon(
                                  _getIconForType(asset.assetType),
                                  color: Colors.green,
                                ),
                                title: Text(
                                  asset.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(
                                  '${asset.assetTypeLabel}\n'
                                  'Giá trị: ${_formatVnd(asset.currentValue)}',
                                ),
                                isThreeLine: true,
                                trailing: PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      _openForm(asset);
                                    } else if (value == 'delete') {
                                      _confirmDelete(asset);
                                    }
                                  },
                                  itemBuilder: (_) => const [
                                    PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Sửa'),
                                    ),
                                    PopupMenuItem(
                                      value: 'delete',
                                      child: Text(
                                        'Xóa',
                                        style: TextStyle(color: Colors.red),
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
