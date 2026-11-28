import 'package:flutter/material.dart';

import '../controllers/asset_controller.dart';
import '../models/asset_model.dart';

/// Màn hình Thêm mới hoặc Sửa thông tin Tài sản.
class AssetFormView extends StatefulWidget {
  final AssetController controller;
  final AssetModel? assetToEdit;

  const AssetFormView({
    super.key,
    required this.controller,
    this.assetToEdit,
  });

  @override
  State<AssetFormView> createState() => _AssetFormViewState();
}

class _AssetFormViewState extends State<AssetFormView> {
  late String _assetType;
  late final TextEditingController _nameController;
  late final TextEditingController _valueController;

  bool get _isEditing => widget.assetToEdit != null;

  @override
  void initState() {
    super.initState();
    final asset = widget.assetToEdit;
    _assetType = asset?.assetType ?? 'OTHER';
    _nameController = TextEditingController(text: asset?.name ?? '');
    _valueController = TextEditingController(
      text: asset != null ? asset.currentValue.toString() : '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _valueController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    bool ok;
    if (_isEditing) {
      ok = await widget.controller.updateAsset(
        assetId: widget.assetToEdit!.id,
        assetType: _assetType,
        name: _nameController.text,
        currentValueText: _valueController.text,
      );
    } else {
      ok = await widget.controller.addAsset(
        assetType: _assetType,
        name: _nameController.text,
        currentValueText: _valueController.text,
      );
    }

    if (!mounted) return;

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.controller.successMessage ?? 'Lưu thành công',
          ),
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
        title: Text(_isEditing ? 'Sửa tài sản' : 'Thêm tài sản'),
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
                DropdownButtonFormField<String>(
                  initialValue: _assetType,
                  decoration: const InputDecoration(
                    labelText: 'Loại tài sản',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'REAL_ESTATE',
                      child: Text('Bất động sản (REAL_ESTATE)'),
                    ),
                    DropdownMenuItem(
                      value: 'VEHICLE',
                      child: Text('Xe cộ (VEHICLE)'),
                    ),
                    DropdownMenuItem(
                      value: 'GOLD',
                      child: Text('Vàng (GOLD)'),
                    ),
                    DropdownMenuItem(
                      value: 'STOCK',
                      child: Text('Chứng khoán (STOCK)'),
                    ),
                    DropdownMenuItem(
                      value: 'CASH',
                      child: Text('Tiền mặt (CASH)'),
                    ),
                    DropdownMenuItem(
                      value: 'OTHER',
                      child: Text('Khác (OTHER)'),
                    ),
                  ],
                  onChanged: isLoading
                      ? null
                      : (val) {
                          if (val != null) {
                            setState(() => _assetType = val);
                          }
                        },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _nameController,
                  enabled: !isLoading,
                  decoration: const InputDecoration(
                    labelText: 'Tên tài sản',
                    hintText: 'Ví dụ: Lamborghini',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _valueController,
                  enabled: !isLoading,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Giá trị hiện tại',
                    hintText: 'Ví dụ: 100000000',
                    border: OutlineInputBorder(),
                  ),
                ),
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
                      : Text(_isEditing ? 'Cập nhật' : 'Thêm tài sản'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
