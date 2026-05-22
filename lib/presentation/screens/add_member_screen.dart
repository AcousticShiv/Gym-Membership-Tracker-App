import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../domain/entities/member.dart';
import '../providers/member_provider.dart';
import '../providers/trial_provider.dart';

class AddMemberScreen extends StatefulWidget {
  final String? memberId;

  const AddMemberScreen({super.key, this.memberId});

  @override
  State<AddMemberScreen> createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends State<AddMemberScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _notesController = TextEditingController();
  final _customDaysController = TextEditingController();

  DateTime _joinDate = DateTime.now();
  String _selectedPlan = 'Monthly';
  bool _isOnTrial = false;
  DateTime? _trialEndDate;
  bool _isLoading = false;

  bool get isEditing => widget.memberId != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadMemberData();
      });
    }
  }

  void _loadMemberData() {
    final provider = context.read<MemberProvider>();
    final member = provider.getMemberById(widget.memberId!);
    if (member != null) {
      setState(() {
        _nameController.text = member.name;
        _phoneController.text = member.phone;
        _notesController.text = member.notes ?? '';
        _joinDate = member.joinDate;
        _selectedPlan = member.membershipPlan;
        _isOnTrial = member.isOnTrial;
        _trialEndDate = member.trialEndDate;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    _customDaysController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isJoinDate) async {
    final initialDate =
        isJoinDate ? _joinDate : (_trialEndDate ?? DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (isJoinDate) {
          _joinDate = picked;
        } else {
          _trialEndDate = picked;
        }
      });
    }
  }

  Future<void> _saveMember() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final provider = context.read<MemberProvider>();
      final trial = context.read<TrialProvider>();

      if (!isEditing && !trial.canAddMember(provider.totalMembers)) {
        await _showTrialLimitDialog();
        return;
      }

      if (trial.isExpired) {
        await _showTrialExpiredDialog();
        return;
      }

      setState(() => _isLoading = true);
      int? customDays;

      if (_selectedPlan == 'Custom' && _customDaysController.text.isNotEmpty) {
        customDays = int.tryParse(_customDaysController.text);
      }

      if (isEditing) {
        final existingMember = provider.getMemberById(widget.memberId!);
        if (existingMember != null) {
          DateTime? expiryDate;
          if (!_isOnTrial) {
            final days =
                customDays ?? AppConstants.planDurations[_selectedPlan] ?? 30;
            expiryDate = _joinDate.add(Duration(days: days));
          }

          final updatedMember = existingMember.copyWith(
            name: _nameController.text.trim(),
            phone: _phoneController.text.trim(),
            joinDate: _joinDate,
            membershipPlan: _isOnTrial ? 'Trial' : _selectedPlan,
            isOnTrial: _isOnTrial,
            trialEndDate: _isOnTrial ? _trialEndDate : null,
            expiryDate: expiryDate,
            notes: _notesController.text.trim().isEmpty
                ? null
                : _notesController.text.trim(),
          );
          await provider.updateMember(updatedMember);
        }
      } else {
        await provider.addMember(
          name: _nameController.text.trim(),
          phone: _phoneController.text.trim(),
          joinDate: _joinDate,
          membershipPlan: _selectedPlan,
          isOnTrial: _isOnTrial,
          trialEndDate: _trialEndDate,
          customDays: customDays,
          notes: _notesController.text.trim().isEmpty
              ? null
              : _notesController.text.trim(),
        );
      }

      if (mounted) {
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _showTrialLimitDialog() async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Trial Member Limit Reached'),
        content: const Text(
          'This trial version supports up to 20 members. '
          'Please contact Shiv to activate the full version.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _showTrialExpiredDialog() async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Trial Expired'),
        content: const Text(
          'Your 40-day trial has ended. '
          'Please contact Shiv to activate the full version.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Member' : 'Add Member')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Name
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                prefixIcon: Icon(Icons.person),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Phone
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                prefixIcon: Icon(Icons.phone),
              ),
              keyboardType: TextInputType.phone,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter phone number';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Join Date
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today),
              title: const Text('Join Date'),
              subtitle: Text(DateFormat('dd MMM yyyy').format(_joinDate)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _selectDate(context, true),
            ),
            const Divider(),

            // On Trial Switch
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('On Trial'),
              subtitle: const Text('Mark as trial member'),
              value: _isOnTrial,
              onChanged: (value) {
                setState(() {
                  _isOnTrial = value;
                  if (value && _trialEndDate == null) {
                    _trialEndDate = DateTime.now().add(const Duration(days: 7));
                  }
                });
              },
            ),

            if (_isOnTrial) ...[
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.event),
                title: const Text('Trial End Date'),
                subtitle: Text(
                  _trialEndDate != null
                      ? DateFormat('dd MMM yyyy').format(_trialEndDate!)
                      : 'Not set',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _selectDate(context, false),
              ),
            ] else ...[
              const SizedBox(height: 16),
              // Membership Plan
              DropdownButtonFormField<String>(
                value: _selectedPlan,
                decoration: const InputDecoration(
                  labelText: 'Membership Plan',
                  prefixIcon: Icon(Icons.card_membership),
                ),
                items: AppConstants.membershipPlans.map((plan) {
                  return DropdownMenuItem(value: plan, child: Text(plan));
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedPlan = value ?? 'Monthly';
                  });
                },
              ),

              if (_selectedPlan == 'Custom') ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: _customDaysController,
                  decoration: const InputDecoration(
                    labelText: 'Custom Days',
                    prefixIcon: Icon(Icons.numbers),
                    hintText: 'Enter number of days',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (_selectedPlan == 'Custom' &&
                        (value == null || value.isEmpty)) {
                      return 'Please enter custom days';
                    }
                    return null;
                  },
                ),
              ],
            ],

            const SizedBox(height: 16),

            // Notes
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes (Optional)',
                prefixIcon: Icon(Icons.note),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 32),

            // Save Button
            FilledButton(
              onPressed: _isLoading ? null : _saveMember,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(isEditing ? 'Update Member' : 'Add Member'),
            ),
          ],
        ),
      ),
    );
  }
}
