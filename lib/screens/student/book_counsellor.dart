import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../models/appointment_model.dart';
import '../../services/services.dart';
import '../../utils/theme.dart';
import '../../utils/security.dart';
import '../../utils/app_alerts.dart';

class BookCounsellor extends StatefulWidget {
  final bool isAnonymous;
  final String? anonymousAlertReason;
  final String? preselectedCounsellorId;

  const BookCounsellor({
    super.key,
    this.isAnonymous = false,
    this.anonymousAlertReason,
    this.preselectedCounsellorId,
  });

  @override
  State<BookCounsellor> createState() => _BookCounsellorState();
}

class _BookCounsellorState extends State<BookCounsellor> {
  final _formKey = GlobalKey<FormState>();
  
  List<AppUser> _counsellors = [];
  AppUser? _selectedCounsellor;
  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadCounsellors();
  }

  Future<void> _loadCounsellors() async {
    try {
      final list = await Services.db.getCounsellors();
      setState(() {
        _counsellors = list;
        if (list.isNotEmpty) {
          if (widget.preselectedCounsellorId != null) {
            _selectedCounsellor = list.firstWhere(
              (c) => c.uid == widget.preselectedCounsellorId,
              orElse: () => list[0],
            );
          } else {
            _selectedCounsellor = list[0];
          }
        }
        _isLoading = false;
      });
    } catch (_) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _submitRequest() async {
    if (_selectedCounsellor == null) return;
    
    setState(() => _isSubmitting = true);
    
    try {
      final student = await Services.auth.getCurrentUser();
      if (student == null) throw Exception('User not logged in');

      final pseudonym = SecurityUtils.generatePseudonym(student.uid);
      final studentDisplayName = (student.name.trim().isNotEmpty)
          ? student.name.trim()
          : (student.username.contains('@')
              ? student.username.split('@')[0]
              : student.username);

      final newAppt = Appointment(
        id: 'apt-${DateTime.now().millisecondsSinceEpoch}',
        studentId: student.uid,
        studentPseudonym: widget.isAnonymous ? pseudonym : studentDisplayName,
        counsellorId: _selectedCounsellor!.uid,
        counsellorName: _selectedCounsellor!.name,
        status: 'pending',
        bookingDate: DateTime.now(),
        isAnonymous: widget.isAnonymous,
        anonymousAlertReason: widget.anonymousAlertReason,
      );

      await Services.db.bookAppointment(newAppt);

      if (!mounted) return;
      
      AppAlerts.success(
        context,
        widget.isAnonymous 
            ? 'Confidential anonymous booking request submitted successfully.' 
            : 'Appointment request submitted. Wait for counsellor confirmation.',
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      AppAlerts.error(context, 'Failed to submit: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book a Counsellor'),
      ),
      body: Container(
        height: double.infinity,
        decoration: AppTheme.backgroundGradientOf(context),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: AppTheme.tealPrimary))
            : SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.isAnonymous) ...[
                      // Warning badge indicating this is an anonymous clinical referral
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.mintAccent.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.mintAccent.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.security_rounded, color: AppTheme.mintAccent),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Confidential Booking Active: Your real name and profile details will be masked from the counsellor. Your session will appear as a clinical alert: "${widget.anonymousAlertReason}".',
                                style: const TextStyle(color: AppTheme.mintAccent, fontSize: 13, fontWeight: FontWeight.w600),
                              ),
                            )
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    Text(
                      'Request an Offline Session',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Please choose an available counsellor from our clinical support team. Once submitted, the counsellor will review your request, approve it, and set the meeting date and time.',
                      style: TextStyle(color: AppTheme.textSecondary(context)),
                    ),
                    const SizedBox(height: 32),

                    if (_counsellors.isEmpty) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: AppTheme.glassCardDecorationOf(context),
                        child: Text(
                          'No counsellors are registered in the portal at the moment. Please check back later.',
                          style: TextStyle(color: AppTheme.textMuted(context)),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ] else ...[
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: AppTheme.glassCardDecorationOf(context),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: AppTheme.tealBlue.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(Icons.psychology_rounded, color: AppTheme.tealBlue, size: 20),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Select a Wellness Counsellor',
                                          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16),
                                        ),
                                        Text(
                                          '${_counsellors.length} specialist${_counsellors.length == 1 ? '' : 's'} available',
                                          style: TextStyle(fontSize: 12, color: AppTheme.textMuted(context)),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              DropdownButtonFormField<AppUser>(
                                initialValue: _selectedCounsellor,
                                isExpanded: true,
                                borderRadius: BorderRadius.circular(16),
                                dropdownColor: AppTheme.cardBg(context),
                                icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppTheme.tealBlue, size: 24),
                                style: TextStyle(
                                  color: AppTheme.textPrimary(context),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: AppTheme.cardBgAlt(context),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: BorderSide(color: AppTheme.borderColor(context)),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: BorderSide(color: AppTheme.borderColor(context)),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: const BorderSide(color: AppTheme.tealBlue, width: 1.8),
                                  ),
                                ),
                                selectedItemBuilder: (ctx) {
                                  return _counsellors.map((c) {
                                    final initial = c.name.trim().isNotEmpty ? c.name.trim()[0].toUpperCase() : 'C';
                                    return Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 14,
                                          backgroundColor: AppTheme.tealBlue.withValues(alpha: 0.18),
                                          child: Text(
                                            initial,
                                            style: const TextStyle(
                                              color: AppTheme.tealBlue,
                                              fontWeight: FontWeight.w800,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            c.name,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: AppTheme.textPrimary(ctx),
                                              fontWeight: FontWeight.w700,
                                              fontSize: 15,
                                            ),
                                          ),
                                        ),
                                      ],
                                    );
                                  }).toList();
                                },
                                items: _counsellors.map((c) {
                                  final initial = c.name.trim().isNotEmpty ? c.name.trim()[0].toUpperCase() : 'C';
                                  final isSelected = _selectedCounsellor?.uid == c.uid;
                                  return DropdownMenuItem<AppUser>(
                                    value: c,
                                    child: Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 16,
                                          backgroundColor: isSelected
                                              ? AppTheme.tealBlue
                                              : AppTheme.tealBlue.withValues(alpha: 0.15),
                                          child: Text(
                                            initial,
                                            style: TextStyle(
                                              color: isSelected ? Colors.white : AppTheme.tealBlue,
                                              fontWeight: FontWeight.w800,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                c.name,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  color: AppTheme.textPrimary(context),
                                                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                                  fontSize: 14,
                                                ),
                                              ),
                                              Text(
                                                'Campus Wellness Counsellor',
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  color: AppTheme.textMuted(context),
                                                  fontSize: 11,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (isSelected)
                                          const Icon(Icons.check_circle_rounded, color: AppTheme.mintAccent, size: 18),
                                      ],
                                    ),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  setState(() {
                                    _selectedCounsellor = val;
                                  });
                                },
                              ),
                              const SizedBox(height: 32),

                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: _isSubmitting ? null : _submitRequest,
                                  child: _isSubmitting
                                      ? const SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor: AlwaysStoppedAnimation(Colors.white),
                                          ),
                                        )
                                      : Text(widget.isAnonymous ? 'Confirm Anonymous Booking' : 'Submit Booking Request'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
      ),
    );
  }
}
