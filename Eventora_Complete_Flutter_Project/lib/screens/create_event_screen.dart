import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../constants/event_types.dart';
import '../providers/event_provider.dart';
import '../services/image_service.dart';
import '../utils/formatters.dart';
import '../utils/validators.dart';
import '../widgets/app_background.dart';
import '../widgets/app_text_field.dart';
import '../widgets/common_widgets.dart';
import '../widgets/gradient_button.dart';

/// Create Event screen. When [eventId] is given it edits that event instead.
class CreateEventScreen extends StatefulWidget {
  const CreateEventScreen({super.key, this.eventId});

  final String? eventId;

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _guests = TextEditingController();
  final _location = TextEditingController();
  final _budget = TextEditingController();
  final _dateText = TextEditingController();

  String _type = eventTypes.first.name;
  DateTime? _date;
  String? _imagePath;
  bool _busy = false;

  bool get _editing => widget.eventId != null;

  @override
  void initState() {
    super.initState();
    if (_editing) {
      final e = context.read<EventProvider>().byId(widget.eventId!);
      if (e != null) {
        _name.text = e.name;
        _guests.text = e.expectedGuests.toString();
        _location.text = e.location;
        _budget.text = e.totalBudget.round().toString();
        _type = e.type;
        _date = e.date;
        _dateText.text = Fmt.date(e.date);
        _imagePath = e.customImagePath;
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _guests.dispose();
    _location.dispose();
    _budget.dispose();
    _dateText.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 10),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.primary,
            onPrimary: Colors.white,
            surface: AppColors.card,
            onSurface: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        _date = picked;
        _dateText.text = Fmt.date(picked);
      });
    }
  }

  Future<void> _pickImage() async {
    final path = await ImageService.pickFromGallery();
    if (path != null && mounted) setState(() => _imagePath = path);
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    final provider = context.read<EventProvider>();
    final guests = int.parse(_guests.text.trim());
    final budget = double.parse(_budget.text.trim().replaceAll(',', ''));

    if (_editing) {
      await provider.updateEvent(
        widget.eventId!,
        name: _name.text,
        type: _type,
        date: _date,
        guests: guests,
        location: _location.text,
        budget: budget,
        imagePath: _imagePath,
        clearImage: _imagePath == null,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      showMessage(context, 'Event updated');
    } else {
      await provider.addEvent(
        name: _name.text,
        type: _type,
        date: _date!,
        guests: guests,
        location: _location.text,
        budget: budget,
        imagePath: _imagePath,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      showMessage(context, 'Event created');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              ScreenHeader(title: _editing ? 'Edit Event' : 'Create Event'),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        _ImagePickerBox(path: _imagePath, onTap: _pickImage, onClear: () => setState(() => _imagePath = null)),
                        const SizedBox(height: 18),
                        AppTextField(
                          controller: _name,
                          label: 'Event Name',
                          hint: "E.g. Sarah's Wedding",
                          icon: Icons.edit_rounded,
                          validator: (v) => Validators.required(v, 'Event name'),
                          textInputAction: TextInputAction.next,
                        ),
                        const SizedBox(height: 14),
                        _TypeDropdown(value: _type, onChanged: (v) => setState(() => _type = v)),
                        const SizedBox(height: 14),
                        AppTextField(
                          controller: _dateText,
                          label: 'Event Date',
                          hint: 'Select date',
                          icon: Icons.calendar_month_rounded,
                          readOnly: true,
                          onTap: _pickDate,
                          validator: (v) => (v == null || v.isEmpty) ? 'Please pick a date' : null,
                        ),
                        const SizedBox(height: 14),
                        AppTextField(
                          controller: _guests,
                          label: 'Number of Guests',
                          hint: 'e.g. 200',
                          icon: Icons.groups_rounded,
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          validator: (v) => Validators.positiveInt(v, 'Number of guests'),
                          textInputAction: TextInputAction.next,
                        ),
                        const SizedBox(height: 14),
                        AppTextField(
                          controller: _location,
                          label: 'Location',
                          hint: 'e.g. Royal Banquet Hall',
                          icon: Icons.location_on_rounded,
                          validator: (v) => Validators.required(v, 'Location'),
                          textInputAction: TextInputAction.next,
                        ),
                        const SizedBox(height: 14),
                        AppTextField(
                          controller: _budget,
                          label: 'Total Budget (Rs.)',
                          hint: 'e.g. 500000',
                          icon: Icons.account_balance_wallet_rounded,
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          validator: (v) => Validators.amount(v, 'Budget'),
                        ),
                        const SizedBox(height: 26),
                        GradientButton(
                          label: _editing ? 'Save Changes' : 'Create Event',
                          loading: _busy,
                          onPressed: _save,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImagePickerBox extends StatelessWidget {
  const _ImagePickerBox({required this.path, required this.onTap, required this.onClear});

  final String? path;
  final VoidCallback onTap;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final has = path != null && File(path!).existsSync();
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 130,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.cardLight.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.secondary.withValues(alpha: 0.6), width: 1.4),
        ),
        clipBehavior: Clip.antiAlias,
        child: has
            ? Stack(
                fit: StackFit.expand,
                children: [
                  Image.file(File(path!), fit: BoxFit.cover),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: CircleAvatar(
                      radius: 16,
                      backgroundColor: Colors.black54,
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        onPressed: onClear,
                        icon: const Icon(Icons.close_rounded, size: 18, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              )
            : const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.photo_camera_rounded, color: AppColors.secondary, size: 30),
                  SizedBox(height: 8),
                  Text('Add Event Image', style: TextStyle(fontWeight: FontWeight.w600)),
                  Text('(Optional)', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                ],
              ),
      ),
    );
  }
}

class _TypeDropdown extends StatelessWidget {
  const _TypeDropdown({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Event Type',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: value,
          dropdownColor: AppColors.cardLight,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textSecondary),
          style: const TextStyle(color: Colors.white, fontSize: 15),
          decoration: InputDecoration(
            prefixIcon: Icon(eventTypeInfo(value).icon, color: AppColors.secondary, size: 20),
            filled: true,
            fillColor: AppColors.cardLight.withValues(alpha: 0.75),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.secondary, width: 1.4),
            ),
          ),
          items: [
            for (final t in eventTypes)
              DropdownMenuItem(value: t.name, child: Text(t.name)),
          ],
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ],
    );
  }
}
