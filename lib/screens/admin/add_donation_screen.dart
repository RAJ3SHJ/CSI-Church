import '../../widgets/purple_page.dart';
import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme/app_theme.dart';
import '../../services/firebase_service.dart';
import '../../services/card_service.dart';
import '../../widgets/family_cards_section.dart';

class AddDonationScreen extends StatefulWidget {
  const AddDonationScreen({super.key});
  @override
  State<AddDonationScreen> createState() => _AddDonationScreenState();
}

class _AddDonationScreenState extends State<AddDonationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _memberSearchController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  String _selectedCategory = 'Tithe';
  String _selectedPaymentMode = 'Cash';
  DateTime _selectedDate = DateTime.now();
  bool _isSubmitting = false;
  bool _isSubmitted = false;
  bool _memberFound = false;
  bool _isSearching = false;
  String _foundMemberName = '';
  String _foundMemberId = '';
  String _foundMemberPhone = '';
  List<String> _categories = ['Tithe', 'Offering', 'Building Fund', 'Special Fund', 'Charity', 'Missions'];
  final List<String> _paymentModes = ['Cash', 'UPI', 'Cheque', 'Bank Transfer'];

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  void _loadCategories() async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection('categories')
          .orderBy('name')
          .get();
      if (snap.docs.isNotEmpty && mounted) {
        setState(() {
          _categories = snap.docs
              .map((d) => d.data()['name'] as String? ?? '')
              .where((n) => n.isNotEmpty)
              .toList();
          if (!_categories.contains(_selectedCategory)) {
            _selectedCategory = _categories.first;
          }
        });
      }
    } catch (e) {
      // Keep default categories
    }
  }

  @override
  void dispose() {
    _memberSearchController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _searchMember(String query) async {
    if (query.trim().isEmpty) return;
    setState(() { _isSearching = true; _memberFound = false; });

    try {
      final q = query.trim().toLowerCase();
      final digits = q.replaceAll(RegExp(r'[^0-9]'), '');
      final snap = await FirebaseFirestore.instance.collection('members').get();
      final matches = snap.docs.where((d) {
        final m = d.data();
        final name = (m['name'] ?? '').toString().toLowerCase();
        final phone = (m['phone'] ?? '').toString().replaceAll(RegExp(r'[^0-9]'), '');
        return name.contains(q) || (digits.length >= 3 && phone.contains(digits));
      }).toList();

      Map<String, dynamic>? chosen;
      if (matches.length == 1) {
        chosen = matches.first.data();
      } else if (matches.length > 1 && mounted) {
        chosen = await showDialog<Map<String, dynamic>>(
          context: context,
          builder: (c) => SimpleDialog(
            title: const Text('Select member',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.navy)),
            children: [
              for (final d in matches)
                SimpleDialogOption(
                  onPressed: () => Navigator.pop(c, d.data()),
                  child: Text('${d.data()['name'] ?? ''}  ·  ${d.data()['phone'] ?? ''}',
                      style: const TextStyle(fontSize: 15)),
                ),
            ],
          ),
        );
      }

      if (chosen != null) {
        final data = chosen;
        setState(() {
          _memberFound = true;
          _foundMemberName = data['name'] ?? '';
          _foundMemberPhone = (data['phone'] ?? '').toString();
          _foundMemberId = data['memberId'] ?? '';
        });
      } else if (matches.isEmpty) {
        setState(() { _memberFound = false; _foundMemberName = ''; });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Member not found. Search by name or phone number.'),
              backgroundColor: AppTheme.error),
        );
      }
    } catch (e) {
      setState(() { _memberFound = false; });
    } finally {
      setState(() => _isSearching = false);
    }
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_memberFound) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please search and select a valid member first.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      await FirebaseService.addDonation(
        memberId: _foundMemberId,
        memberName: _foundMemberName,
        amount: double.parse(_amountController.text.trim()),
        category: _selectedCategory,
        mode: _selectedPaymentMode,
        notes: _notesController.text.trim(),
      );
      if (mounted) {
        setState(() { _isSubmitting = false; _isSubmitted = true; });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}'),
              backgroundColor: AppTheme.error),
        );
      }
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2019),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: AppTheme.navy),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  String _formatDate(DateTime date) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return BackdropScaffold(
      backgroundColor: AppTheme.background,
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(child: _isSubmitted ? _buildSuccess() : _buildForm()),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      color: AppTheme.navy,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 10,
        bottom: 16, left: 16, right: 16,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.white, size: 20),
            padding: EdgeInsets.zero,
          ),
          const SizedBox(width: 8),
          const Text('Add Monthly Subscription',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.white)),
        ],
      ),
    );
  }

  Widget _buildForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Member Search
            Container(
              decoration: BoxDecoration(
                color: AppTheme.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.border),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Member',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.navy)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _memberSearchController,
                          textCapitalization: TextCapitalization.words,
                          onFieldSubmitted: (v) => _isSearching ? null : _searchMember(v),
                          decoration: const InputDecoration(
                            hintText: 'Member name or phone number',
                            prefixIcon: Icon(Icons.person_search_outlined, color: AppTheme.navy, size: 20),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _isSearching ? null : () =>
                            _searchMember(_memberSearchController.text),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(70, 50),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: _isSearching
                            ? const SizedBox(height: 18, width: 18,
                                child: CircularProgressIndicator(color: AppTheme.white, strokeWidth: 2))
                            : const Text('Find'),
                      ),
                    ],
                  ),
                  if (_memberFound) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.successLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_outline, color: AppTheme.success, size: 18),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_foundMemberName,
                                  style: const TextStyle(fontSize: 14,
                                      fontWeight: FontWeight.w600, color: AppTheme.success)),
                              Text(_foundMemberPhone,
                                  style: const TextStyle(fontSize: 12, color: AppTheme.success)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Amount & Date
            Container(
              decoration: BoxDecoration(
                color: AppTheme.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.border),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Amount (₹)',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.navy)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppTheme.navy),
                    decoration: const InputDecoration(
                      hintText: '0',
                      prefixText: '₹ ',
                      prefixStyle: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppTheme.navy),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Amount is required';
                      if (double.tryParse(v) == null || double.parse(v) <= 0) return 'Enter a valid amount';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text('Date',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.navy)),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: _selectDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: AppTheme.background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today_outlined, color: AppTheme.navy, size: 18),
                          const SizedBox(width: 10),
                          Text(_formatDate(_selectedDate),
                              style: const TextStyle(fontSize: 15, color: AppTheme.textPrimary)),
                          const Spacer(),
                          const Icon(Icons.chevron_right_rounded, color: AppTheme.textSecondary, size: 20),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Category
            Container(
              decoration: BoxDecoration(
                color: AppTheme.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.border),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Category',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.navy)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _categories.map((cat) {
                      final isSelected = _selectedCategory == cat;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedCategory = cat),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected ? AppTheme.navy : AppTheme.navyLight,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(cat,
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500,
                                  color: isSelected ? AppTheme.white : AppTheme.navy)),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Payment Mode
            Container(
              decoration: BoxDecoration(
                color: AppTheme.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.border),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Payment Mode',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.navy)),
                  const SizedBox(height: 10),
                  Row(
                    children: _paymentModes.map((mode) {
                      final isSelected = _selectedPaymentMode == mode;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedPaymentMode = mode),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.only(right: 6),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: isSelected ? AppTheme.navy : AppTheme.navyLight,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(mode, textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500,
                                    color: isSelected ? AppTheme.white : AppTheme.navy)),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Monthly Collection Card (optional)
            Container(
              decoration: BoxDecoration(
                color: AppTheme.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.border),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Monthly Subscription Cards',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.navy)),
                  const SizedBox(height: 4),
                  const Text('Every family member under this login with a card. Upload or update a card, or tap View to see it. Cards stay here every time this member is opened.',
                      style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                  const SizedBox(height: 10),
                  if (!_memberFound)
                    const Text('Search and select a member first to see their cards.',
                        style: TextStyle(fontSize: 13, color: AppTheme.textSecondary))
                  else
                    FamilyCardsSection(
                      key: ValueKey(_foundMemberId),
                      memberId: _foundMemberId,
                      memberName: _foundMemberName,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Notes
            Container(
              decoration: BoxDecoration(
                color: AppTheme.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.border),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Notes (Optional)',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.navy)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _notesController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Any additional notes...',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isSubmitting ? null : _submit,
              child: _isSubmitting
                  ? const SizedBox(height: 22, width: 22,
                      child: CircularProgressIndicator(color: AppTheme.white, strokeWidth: 2.5))
                  : const Text('Record Donation'),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccess() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 90, height: 90,
              decoration: const BoxDecoration(color: AppTheme.successLight, shape: BoxShape.circle),
              child: const Icon(Icons.check_rounded, size: 48, color: AppTheme.success),
            ),
            const SizedBox(height: 24),
            const Text('Donation Recorded!',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppTheme.navy)),
            const SizedBox(height: 12),
            Text('₹${_amountController.text} recorded for $_foundMemberName',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, color: AppTheme.textSecondary, height: 1.5)),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Back'),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => setState(() {
                _isSubmitted = false;
                _memberFound = false;
                _memberSearchController.clear();
                _amountController.clear();
                _notesController.clear();
              }),
              child: const Text('Add Another Donation',
                  style: TextStyle(color: AppTheme.navy)),
            ),
          ],
        ),
      ),
    );
  }
}

