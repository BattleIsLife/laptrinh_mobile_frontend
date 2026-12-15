import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../controllers/profile_controller.dart';

import '../../models/profile.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/views/forgot_pass_view.dart';

class ProfileInfoCard extends StatefulWidget {
  final Profile profile;
  final ProfileController profileController;
  const ProfileInfoCard({
    super.key,
    required this.profile,
    required this.profileController,
  });
  @override
  State<ProfileInfoCard> createState() => _ProfileInfoCardState();
}

class _ProfileInfoCardState extends State<ProfileInfoCard> {
  bool _isEditing = false;

  late TextEditingController _phoneController;
  late TextEditingController _fullNameController;
  late TextEditingController _occupationController;
  late TextEditingController _dependentsController;
  late TextEditingController _incomeController;
  DateTime? _selectedBirthDate;
  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController(text: widget.profile.phone);
    _fullNameController = TextEditingController(text: widget.profile.fullName);
    _occupationController = TextEditingController(
      text: widget.profile.occupation,
    );
    _dependentsController = TextEditingController(
      text: widget.profile.numberofdependents.toString(),
    );
    _incomeController = TextEditingController(
      text: widget.profile.monthlyincome.toString(), //widget là đối tượng widget hiện tại mà State đang quản lý. Nếu ProfileInfoCard khai báo thuộc tính profile, thì trong lớp State bạn truy cập nó bằng widget.profile
    );
    _selectedBirthDate = widget.profile.date_of_birth;
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _fullNameController.dispose();
    _occupationController.dispose();
    _dependentsController.dispose();
    _incomeController.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedBirthDate ?? DateTime(2000, 1, 1),
      firstDate: DateTime(1920),
      lastDate: now,
      helpText: 'CHỌN NGÀY SINH',
      cancelText: 'HỦY',
      confirmText: 'CHỌN',
    );
    if (picked != null) {
      setState(() => _selectedBirthDate = picked);
      widget.profileController.clearFieldError('date_of_birth');
    }
  }

  Future<void> _save() async {
    Profile updatedProfile = Profile(
      id: widget.profile.id,
      fullName: _fullNameController.text,
      email: widget.profile.email,
      phone: widget.profile.phone,
      occupation: _occupationController.text,
      numberofdependents: int.tryParse(_dependentsController.text) ?? 0,
      monthlyincome: double.tryParse(_incomeController.text) ?? 0.0,
      date_of_birth: _selectedBirthDate,
    );
    final bool success = await widget.profileController.updateprofile(
      updatedProfile,
    );
    if (!mounted) return;
    if (success) {
      setState(() {
        _isEditing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hồ sơ đã được cập nhật thành công!')),
      );
      // Handle success case
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildAccountSection(),
        const SizedBox(height: 12),
        _buildPersonalSection(),
        const SizedBox(height: 12),
        _buildActionButtons(),
        const SizedBox(height: 12),
        _buildSystemData(),
      ],
    );
  }

  Widget _buildActionButtons() {
    if (!_isEditing) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () {
            setState(() {
              _isEditing = true;
            });
          },
          icon: const Icon(Icons.edit),
          label: const Text('Cập nhật thông tin cá nhân'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      );
    }
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: widget.profileController.isSaving ? null : () => _save(),
            icon: widget.profileController.isSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save),
            label: Text(
              widget.profileController.isSaving ? 'Đang lưu...' : 'Lưu',
            ),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => setState(() {
              _isEditing = false;
              _selectedBirthDate = widget.profile.date_of_birth;
            }),
            icon: const Icon(
              Icons.cancel,
              color: Color.fromARGB(255, 222, 109, 101),
            ),
            label: const Text('huỷ'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAccountSection() {
    return _buildCard(
      icon: Icons.lock_outline,
      title: 'THÔNG TIN TÀI KHOẢN & BẢO MẬT',
      children: [
        _buildRowWithAction(
          label: 'Mã người dùng',
          value: (widget.profile.id).toString(),
          action: TextButton.icon(
            onPressed: () {
              Clipboard.setData(
                ClipboardData(text: widget.profile.id.toString()),
              );
            },
            label: const Text('Sao chép', style: TextStyle(fontSize: 12)),
            icon: const Icon(Icons.copy, size: 12),
          ),
        ),
        _buildDivider(),
        _buildRow(label: 'Số điện thoại', value: widget.profile.phone),
        _buildDivider(),
        _buildRow(label: 'Email', value: widget.profile.email),
        _buildDivider(),
        _buildRowWithAction(
          label: 'Mật khẩu',
          value: '••••••••',
          action: TextButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ForgotPasswordView()),
              );
            },
            icon: const Icon(Icons.lock_reset, size: 14),
            label: const Text('Đổi mật khẩu', style: TextStyle(fontSize: 12)),
          ),
        ),
      ],
    );
  }

  Widget _buildPersonalSection() {
    final errors = widget.profileController.fieldErrors;
    return _buildCard(
      icon: Icons.person_outline,
      title: 'THÔNG TIN NHÂN KHẨU & NGHỀ NGHIỆP',
      children: [
        _isEditing
            ? _buildEditRow(
                label: 'Họ và tên',
                controller: _fullNameController,
                errorText: errors['full_name'],
                onChanged: (_) =>
                    widget.profileController.clearFieldError('full_name'),
              )
            : _buildRow(label: 'Họ và tên', value: widget.profile.fullName),
        _buildDivider(),
        _isEditing
            ? _buildDateEditRow(
                label: 'Ngày sinh',
                selectedDate: _selectedBirthDate,
                onTap: _pickBirthDate,
                errorText: errors['date_of_birth'],
              )
            : _buildRow(
                label: 'Ngày sinh',
                value: widget.profile.date_of_birth != null
                    ? '${widget.profile.date_of_birth!.day.toString().padLeft(2, '0')}/'
                          '${widget.profile.date_of_birth!.month.toString().padLeft(2, '0')}/'
                          '${widget.profile.date_of_birth!.year}'
                    : 'Chưa cập nhật',
              ),
        _buildDivider(),
        _isEditing
            ? _buildEditRow(
                label: 'Nghề nghiệp',
                controller: _occupationController,
                errorText: errors['occupation'],
                onChanged: (_) =>
                    widget.profileController.clearFieldError('occupation'),
              )
            : _buildRow(
                label: 'Nghề nghiệp',
                value: widget.profile.occupation ?? 'Chưa cập nhật',
              ),
        _buildDivider(),
        _isEditing
            ? _buildEditRow(
                label: 'Số người phụ thuộc',
                controller: _dependentsController,
                keyboardType: TextInputType.number,
                errorText: errors['number_of_dependents'],
                onChanged: (_) => widget.profileController.clearFieldError(
                  'number_of_dependents',
                ),
              )
            : _buildRow(
                label: 'Số người phụ thuộc',
                value: '${widget.profile.numberofdependents} người',
              ),
        _buildDivider(),
        _isEditing
            ? _buildEditRow(
                label: 'Thu nhập hàng tháng',
                controller: _incomeController,
                keyboardType: TextInputType.number,
                errorText: errors['monthly_income'],
                onChanged: (_) =>
                    widget.profileController.clearFieldError('monthly_income'),
              )
            : _buildRow(
                label: 'Thu nhập hàng tháng',
                value: '${_formatMoney(widget.profile.monthlyincome)} đ',
                valueColor: Colors.blue,
              ),
      ],
    );
  }

  Widget _buildCard({
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Icon(icon, size: 16, color: Colors.blue),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    softWrap: true,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildRow({
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            softWrap: true,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: valueColor ?? Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDateEditRow({
    required String label,
    required DateTime? selectedDate,
    required VoidCallback onTap,
    String? errorText,
  }) {
    final hasError = errorText != null;
    final dateText = selectedDate != null
        ? '${selectedDate.day.toString().padLeft(2, '0')}/'
              '${selectedDate.month.toString().padLeft(2, '0')}/'
              '${selectedDate.year}'
        : 'Chọn ngày sinh';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
            decoration: BoxDecoration(
              color: hasError
                  ? Colors.red.withValues(alpha: 0.05)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              border: hasError
                  ? Border.all(color: Colors.red, width: 1.5)
                  : null,
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 120,
                  child: Text(
                    label,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      dateText,
                      style: TextStyle(
                        fontSize: 13,
                        color: selectedDate != null
                            ? Colors.black87
                            : Colors.grey,
                      ),
                    ),
                  ),
                ),
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 16,
                  color: Colors.blue,
                ),
              ],
            ),
          ),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 4),
            child: Text(
              errorText,
              style: const TextStyle(fontSize: 10, color: Colors.red),
            ),
          ),
      ],
    );
  }

  Widget _buildRowWithAction({
    required String label,
    required String value,
    required Widget action,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
            Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        action,
      ],
    );
  }

  Widget _buildEditRow({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    String? errorText,
    ValueChanged<String>? onChanged,
  }) {
    final hasError = errorText != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
          decoration: BoxDecoration(
            color: hasError
                ? Colors.red.withValues(alpha: 0.05)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: hasError ? Border.all(color: Colors.red, width: 1.5) : null,
          ),

          child: Row(
            children: [
              SizedBox(
                width: 120,
                child: Text(
                  label,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                ),
              ),
              Expanded(
                child: TextFormField(
                  controller: controller,
                  keyboardType: keyboardType,
                  style: const TextStyle(fontSize: 13),
                  onChanged: onChanged,
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 6,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedErrorBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    suffixIcon: hasError
                        ? const Icon(Icons.error, color: Colors.red, size: 18)
                        : null,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 4),
            child: Row(
              children: [
                const Icon(Icons.error, color: Colors.red, size: 10),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    errorText,
                    style: const TextStyle(fontSize: 10, color: Colors.red),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildSystemData() {
    String formatDate(DateTime? date) {
      if (date == null) return '--';
      final day = date.day.toString().padLeft(2, '0');
      final month = date.month.toString().padLeft(2, '0');
      return '$day/$month/${date.year}';
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tiêu đề
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: const [
                Icon(Icons.info_outline, size: 14, color: Colors.blue),
                SizedBox(width: 6),
                Text(
                  'DỮ LIỆU HỆ THỐNG',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 2),

          // Rows
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              children: [
                _buildSystemRow(
                  'Ngày tạo tài khoản',
                  formatDate(widget.profile.createdAt),
                ),
                Divider(height: 1, color: Colors.grey.shade100),
                _buildSystemRow(
                  'Ngày cập nhật gần nhất',
                  formatDate(widget.profile.updatedAt),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildSystemRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() => Divider(height: 1, color: Colors.grey.shade100);
  String _formatMoney(double amount) {
    return amount
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]}.',
        );
  }
}
