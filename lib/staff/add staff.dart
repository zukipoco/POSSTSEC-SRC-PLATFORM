import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AddStaff extends StatefulWidget {
  const AddStaff({super.key});

  @override
  State<AddStaff> createState() => _AddStaffState();
}

class _AddStaffState extends State<AddStaff> {

  // ── Controllers ──────────────────────────────────────────────
  final TextEditingController name       = TextEditingController();
  final TextEditingController department = TextEditingController();
  final TextEditingController gmail      = TextEditingController();
  final TextEditingController phone      = TextEditingController();

  // ── Form key for validation ───────────────────────────────────
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // ── State ─────────────────────────────────────────────────────
  String  status  = "Active";
  String  role    = "Staff";
  bool    loading = false;

  // ── Firestore ─────────────────────────────────────────────────
  final CollectionReference staff =
  FirebaseFirestore.instance.collection("staff");

  // ── Dept suggestions ─────────────────────────────────────────
  final List<String> _departments = [
    "Computer Science", "Fashion and Textiles", "Cosmetology",
    "Catering", "Engineering", "Beauty Therapy",
  ];

  final List<String> _roles = [
    "Staff", "Manager", "Senior Manager", "Director",
  ];

  // ─────────────────────────────────────────────────────────────
  @override
  void dispose() {
    name.dispose();
    department.dispose();
    gmail.dispose();
    phone.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────────────────────────
  // Validate email
  // ─────────────────────────────────────────────────────────────
  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return "Email is required";
    final regex = RegExp(r'^[\w-.]+@([\w-]+\.)+[\w]{2,}$');
    if (!regex.hasMatch(value.trim())) return "Enter a valid email address";
    return null;
  }

  // ─────────────────────────────────────────────────────────────
  // Validate phone
  // ─────────────────────────────────────────────────────────────
  String? _validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final regex = RegExp(r'^\+?[0-9]{7,15}$');
    if (!regex.hasMatch(value.trim())) return "Enter a valid phone number";
    return null;
  }

  // ─────────────────────────────────────────────────────────────
  // Add staff
  // ─────────────────────────────────────────────────────────────
  Future<void> addStaff() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      setState(() { loading = true; });

      await staff.add({
        "name":       name.text.trim(),
        "department": department.text.trim(),
        "gmail":      gmail.text.trim(),
        "phone":      phone.text.trim(),
        "role":       role,
        "status":     status,
        "createdAt":  FieldValue.serverTimestamp(),
      });

      _resetForm();
      _showSnack("Staff added successfully ✓", isError: false);

    } catch (e) {
      _showSnack(e.toString(), isError: true);
    } finally {
      setState(() { loading = false; });
    }
  }

  // ─────────────────────────────────────────────────────────────
  // Helpers
  // ─────────────────────────────────────────────────────────────
  void _resetForm() {
    name.clear();
    department.clear();
    gmail.clear();
    phone.clear();
    setState(() {
      status = "Active";
      role   = "Staff";
    });
    _formKey.currentState?.reset();
  }

  void _showSnack(String msg, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(msg)),
          ],
        ),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────
  // Build
  // ─────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF0F3FB),
      appBar: _buildAppBar(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionLabel("Personal Info"),
              const SizedBox(height: 12),
              _buildInputCard([
                _buildFormField(
                  controller: name,
                  label: "Full Name",
                  icon: Icons.person_outline_rounded,
                  validator: (v) =>
                  (v == null || v.trim().isEmpty) ? "Name is required" : null,
                  textCapitalization: TextCapitalization.words,
                ),
                _divider(),
                _buildFormField(
                  controller: phone,
                  label: "Phone Number",
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: _validatePhone,
                  hint: "Optional",
                ),
              ]),
              const SizedBox(height: 16),
              _sectionLabel("Work Info"),
              const SizedBox(height: 12),
              _buildInputCard([
                _buildFormField(
                  controller: gmail,
                  label: "Email Address",
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: _validateEmail,
                ),
                _divider(),
                _buildAutoCompleteField(),
                _divider(),
                _buildDropdownRow(
                  label: "Role",
                  icon: Icons.badge_outlined,
                  value: role,
                  items: _roles,
                  onChanged: (v) => setState(() => role = v!),
                ),
              ]),
              const SizedBox(height: 16),
              _sectionLabel("Status"),
              const SizedBox(height: 12),
              _buildStatusToggle(),
              const SizedBox(height: 32),
              _buildSubmitButton(),
              const SizedBox(height: 12),
              _buildResetButton(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────
  // App bar
  // ─────────────────────────────────────────────────────────────
  AppBar _buildAppBar() => AppBar(
    backgroundColor: Colors.indigo,
    centerTitle: true,
    elevation: 0,
    leading: IconButton(
      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
      onPressed: () => Navigator.pop(context),
    ),
    title: const Text(
      "Add Staff Member",
      style: TextStyle(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
      ),
    ),
    actions: [
      TextButton(
        onPressed: _resetForm,
        child: const Text(
          "Reset",
          style: TextStyle(color: Colors.white70, fontSize: 14),
        ),
      ),
    ],
  );

  // ─────────────────────────────────────────────────────────────
  // Card wrapper
  // ─────────────────────────────────────────────────────────────
  Widget _buildInputCard(List<Widget> children) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 10,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Column(children: children),
  );

  Widget _divider() => Divider(
    height: 1,
    thickness: 0.5,
    indent: 56,
    color: Colors.grey.shade100,
  );

  // ─────────────────────────────────────────────────────────────
  // Form field
  // ─────────────────────────────────────────────────────────────
  Widget _buildFormField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hint,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        textCapitalization: textCapitalization,
        validator: validator,
        style: const TextStyle(fontSize: 15, color: Color(0xff1E1E2E)),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.indigo.shade300, size: 22),
          labelText: label,
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
          labelStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 0, vertical: 16),
          errorStyle: TextStyle(color: Colors.red.shade400, fontSize: 11),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────
  // Department autocomplete
  // ─────────────────────────────────────────────────────────────
  Widget _buildAutoCompleteField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Autocomplete<String>(
        optionsBuilder: (TextEditingValue tv) {
          if (tv.text.isEmpty) return _departments;
          return _departments.where(
                (d) => d.toLowerCase().contains(tv.text.toLowerCase()),
          );
        },
        onSelected: (String s) => department.text = s,
        fieldViewBuilder: (ctx, ctrl, focusNode, onSubmitted) {
          ctrl.text = department.text;
          ctrl.addListener(() => department.text = ctrl.text);
          return TextFormField(
            controller: ctrl,
            focusNode: focusNode,
            validator: (v) => (v == null || v.trim().isEmpty)
                ? "Department is required"
                : null,
            style: const TextStyle(fontSize: 15, color: Color(0xff1E1E2E)),
            decoration: InputDecoration(
              prefixIcon: Icon(Icons.business_outlined,
                  color: Colors.indigo.shade300, size: 22),
              labelText: "Department",
              labelStyle:
              TextStyle(color: Colors.grey.shade500, fontSize: 14),
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              contentPadding:
              const EdgeInsets.symmetric(horizontal: 0, vertical: 16),
              errorStyle:
              TextStyle(color: Colors.red.shade400, fontSize: 11),
            ),
          );
        },
        optionsViewBuilder: (ctx, onSelected, options) {
          return Align(
            alignment: Alignment.topLeft,
            child: Material(
              elevation: 6,
              borderRadius: BorderRadius.circular(12),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 200),
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  itemCount: options.length,
                  itemBuilder: (_, i) {
                    final opt = options.elementAt(i);
                    return ListTile(
                      dense: true,
                      title: Text(opt, style: const TextStyle(fontSize: 14)),
                      onTap: () => onSelected(opt),
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────
  // Dropdown row
  // ─────────────────────────────────────────────────────────────
  Widget _buildDropdownRow({
    required String label,
    required IconData icon,
    required String value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: DropdownButtonFormField<String>(
        value: value,
        icon: Icon(Icons.keyboard_arrow_down_rounded,
            color: Colors.indigo.shade300),
        style: const TextStyle(fontSize: 15, color: Color(0xff1E1E2E)),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.indigo.shade300, size: 22),
          labelText: label,
          labelStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 0, vertical: 16),
        ),
        items: items
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────
  // Status toggle
  // ─────────────────────────────────────────────────────────────
  Widget _buildStatusToggle() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(Icons.toggle_on_outlined,
              color: Colors.indigo.shade300, size: 22),
          const SizedBox(width: 12),
          Text(
            "Employment Status",
            style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
          ),
          const Spacer(),
          _statusPill("Active",   Colors.green),
          const SizedBox(width: 8),
          _statusPill("Inactive", Colors.red),
        ],
      ),
    );
  }

  Widget _statusPill(String label, MaterialColor color) {
    final bool selected = status == label;
    return GestureDetector(
      onTap: () => setState(() => status = label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? color.shade100 : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? color.shade400 : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? color.shade700 : Colors.grey.shade500,
            fontSize: 13,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────
  // Submit button
  // ─────────────────────────────────────────────────────────────
  Widget _buildSubmitButton() => SizedBox(
    width: double.infinity,
    height: 56,
    child: ElevatedButton(
      onPressed: loading ? null : addStaff,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.indigo,
        disabledBackgroundColor: Colors.indigo.shade200,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        elevation: 0,
      ),
      child: loading
          ? const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(
          color: Colors.white,
          strokeWidth: 2.5,
        ),
      )
          : const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_add_alt_1_rounded,
              color: Colors.white, size: 20),
          SizedBox(width: 8),
          Text(
            "Add Staff Member",
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    ),
  );

  // ─────────────────────────────────────────────────────────────
  // Reset button
  // ─────────────────────────────────────────────────────────────
  Widget _buildResetButton() => SizedBox(
    width: double.infinity,
    height: 48,
    child: OutlinedButton(
      onPressed: loading ? null : _resetForm,
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: Colors.grey.shade300),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
      ),
      child: Text(
        "Clear Form",
        style: TextStyle(color: Colors.grey.shade600, fontSize: 15),
      ),
    ),
  );

  // ─────────────────────────────────────────────────────────────
  // Section label
  // ─────────────────────────────────────────────────────────────
  Widget _sectionLabel(String text) => Text(
    text,
    style: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: Colors.grey.shade500,
      letterSpacing: 0.8,
    ),
  );
}