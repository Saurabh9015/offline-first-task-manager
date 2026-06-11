import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/task.dart';
import '../cubit/task_cubit.dart';

// ─── Design Tokens ─────────────────────────────────────────────────────────────
class _C {
  // Scaffold & Surfaces
  static const scaffoldBg = Color(0xFFF0F2F8);
  static const white      = Color(0xFFFFFFFF);
  static const fieldBg    = Color(0xFFF7F8FB);

  // Brand gradient — deep blue to violet (Stripe / Razorpay DNA)
  static const gradStart  = Color(0xFF2563EB); // blue-600
  static const gradEnd    = Color(0xFF7C3AED); // violet-600
  static const primary    = Color(0xFF2563EB);
  static const primaryBg  = Color(0xFFEFF6FF); // blue-50

  // Text
  static const ink        = Color(0xFF0F172A); // slate-900
  static const inkMid     = Color(0xFF475569); // slate-600
  static const inkLight   = Color(0xFF94A3B8); // slate-400

  // Borders
  static const stroke     = Color(0xFFE2E8F0); // slate-200
  static const strokeFocus= Color(0xFF2563EB);

  // Priority semantic
  static const low        = Color(0xFF0D9488); // teal-600
  static const lowBg      = Color(0xFFCCFBF1); // teal-100
  static const mid        = Color(0xFFD97706); // amber-600
  static const midBg      = Color(0xFFFEF3C7); // amber-100
  static const high       = Color(0xFFDC2626); // red-600
  static const highBg     = Color(0xFFFEE2E2); // red-100

  // Shadow
  static const shadow1    = Color(0x14000000); // 8%
  static const shadow2    = Color(0x08000000); // 3%
}

// ─── Text Styles ────────────────────────────────────────────────────────────────
class _S {
  static const h1 = TextStyle(
    fontSize: 24, fontWeight: FontWeight.w800,
    color: Colors.white, letterSpacing: -0.5, height: 1.2,
  );
  static const h1Sub = TextStyle(
    fontSize: 13, fontWeight: FontWeight.w400,
    color: Color(0xB3FFFFFF), letterSpacing: 0.1,
  );
  static const cardLabel = TextStyle(
    fontSize: 10, fontWeight: FontWeight.w700,
    color: _C.inkLight, letterSpacing: 1.5,
  );
  static const fieldLabel = TextStyle(
    fontSize: 13, fontWeight: FontWeight.w600,
    color: _C.ink, letterSpacing: -0.1,
  );
  static const fieldInput = TextStyle(
    fontSize: 15, fontWeight: FontWeight.w400,
    color: _C.ink, height: 1.5,
  );
  static const hint = TextStyle(
    fontSize: 14, fontWeight: FontWeight.w400,
    color: _C.inkLight,
  );
  static const cta = TextStyle(
    fontSize: 16, fontWeight: FontWeight.w700,
    color: Colors.white, letterSpacing: 0.3,
  );
}
// ────────────────────────────────────────────────────────────────────────────────

class AddEditTaskPage extends StatefulWidget {
  final Task? task;
  const AddEditTaskPage({super.key, this.task});

  @override
  State<AddEditTaskPage> createState() => _AddEditTaskPageState();
}

class _AddEditTaskPageState extends State<AddEditTaskPage>
    with SingleTickerProviderStateMixin {

  final _formKey  = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;

  DateTime?     _dueDate;
  TaskPriority? _priority;
  bool          _priorityError = false;

  late final AnimationController _animCtrl;
  late final Animation<double>   _slideAnim;
  late final Animation<double>   _fadeAnim;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.task?.title ?? '');
    _descCtrl  = TextEditingController(text: widget.task?.description ?? '');
    _dueDate   = widget.task?.dueDate;
    _priority  = widget.task?.priority;

    _animCtrl  = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 500))..forward();
    _slideAnim = Tween<double>(begin: 32, end: 0).animate(
        CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic));
    _fadeAnim  = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  // ── Actions ──────────────────────────────────────────────────────────────────

  Future<void> _pickDate() async {
    final result = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      initialDate: _dueDate ?? DateTime.now(),
      builder: (ctx, child) => Theme(
        data: ThemeData.light().copyWith(
          colorScheme: const ColorScheme.light(
            primary: _C.primary,
            onPrimary: Colors.white,
            surface: _C.white,
            onSurface: _C.ink,
          ),
        ),
        child: child!,
      ),
    );
    if (result != null) setState(() => _dueDate = result);
  }

  void _submit() {
    final formOk = _formKey.currentState!.validate();
    if (_priority == null) setState(() => _priorityError = true);
    if (!formOk || _priority == null) return;

    final task = Task(
      id:          widget.task?.id ?? const Uuid().v4(),
      title:       _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      dueDate:     _dueDate,
      priority:    _priority!,
      isCompleted: widget.task?.isCompleted ?? false,
    );
    widget.task == null
        ? context.read<TaskCubit>().addTask(task)
        : context.read<TaskCubit>().updateTask(task);
    Navigator.pop(context);
  }

  // ── Build ─────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.task != null;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: _C.scaffoldBg,
        body: AnimatedBuilder(
          animation: _animCtrl,
          builder: (_, child) => Opacity(
            opacity: _fadeAnim.value,
            child: Transform.translate(
              offset: Offset(0, _slideAnim.value),
              child: child,
            ),
          ),
          child: Column(children: [
            _buildHeader(isEdit),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
                  children: [
                    _buildCard(
                      label: 'TASK INFO',
                      icon: Icons.edit_document,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Label('Title *'),
                          const SizedBox(height: 8),
                          _buildTitleField(),
                          const SizedBox(height: 20),
                          _Label('Description'),
                          const SizedBox(height: 8),
                          _buildDescField(),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildCard(
                      label: 'SCHEDULE',
                      icon: Icons.calendar_month_rounded,
                      child: _buildDateTile(),
                    ),
                    const SizedBox(height: 12),
                    _buildCard(
                      label: 'PRIORITY',
                      icon: Icons.flag_rounded,
                      child: _PriorityPicker(
                        selected: _priority,
                        hasError: _priorityError,
                        onChanged: (p) => setState(() {
                          _priority = p;
                          _priorityError = false;
                        }),
                      ),
                    ),
                    const SizedBox(height: 28),
                    _buildSubmitButton(isEdit),
                  ],
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────────────────────

  Widget _buildHeader(bool isEdit) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [_C.gradStart, _C.gradEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Row(
            children: [
              // Back button
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: Colors.white.withOpacity(0.25), width: 1),
                  ),
                  child: const Icon(Icons.arrow_back_ios_new_rounded,
                      size: 16, color: Colors.white),
                ),
              ),
              const SizedBox(width: 16),
              // Title block
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEdit ? 'Edit Task' : 'Create New Task',
                      style: _S.h1,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      isEdit
                          ? 'Update the task details below'
                          : 'Fill in the details to add a task',
                      style: _S.h1Sub,
                    ),
                  ],
                ),
              ),
              // Mode badge
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: Colors.white.withOpacity(0.3), width: 1),
                ),
                child: Text(
                  isEdit ? '✏️  Edit' : '＋  New',
                  style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Card Shell ────────────────────────────────────────────────────────────────

  Widget _buildCard({
    required String label,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _C.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _C.stroke),
        boxShadow: const [
          BoxShadow(color: _C.shadow1, blurRadius: 16, offset: Offset(0, 4)),
          BoxShadow(color: _C.shadow2, blurRadius: 4,  offset: Offset(0, 1)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card header strip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: _C.fieldBg,
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(18)),
              border: Border(bottom: BorderSide(color: _C.stroke)),
            ),
            child: Row(children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [_C.gradStart, _C.gradEnd],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 13, color: Colors.white),
              ),
              const SizedBox(width: 10),
              Text(label, style: _S.cardLabel),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ],
      ),
    );
  }

  // ── Fields ────────────────────────────────────────────────────────────────────

  Widget _buildTitleField() {
    return TextFormField(
      controller: _titleCtrl,
      style: _S.fieldInput,
      textCapitalization: TextCapitalization.sentences,
      decoration: _fieldDeco(
        hint: 'e.g. Review Q3 financial report',
        icon: Icons.short_text_rounded,
      ),
      validator: (v) =>
      (v == null || v.trim().isEmpty) ? 'Title is required' : null,
    );
  }

  Widget _buildDescField() {
    return TextFormField(
      controller: _descCtrl,
      style: _S.fieldInput,
      maxLines: 4,
      minLines: 3,
      textCapitalization: TextCapitalization.sentences,
      decoration: _fieldDeco(
        hint: 'Add context, notes or acceptance criteria…',
        icon: Icons.notes_rounded,
        multiline: true,
      ),
    );
  }

  Widget _buildDateTile() {
    final has = _dueDate != null;
    return GestureDetector(
      onTap: _pickDate,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: has ? _C.primaryBg : _C.fieldBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: has ? _C.primary.withOpacity(0.4) : _C.stroke,
            width: has ? 1.5 : 1,
          ),
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: has
                    ? [_C.gradStart, _C.gradEnd]
                    : [_C.stroke, _C.stroke],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.calendar_month_rounded,
                size: 16,
                color: has ? Colors.white : _C.inkLight),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  has ? 'Due Date' : 'No due date set',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: has ? _C.primary : _C.inkLight,
                    letterSpacing: 0.3,
                  ),
                ),
                if (has) ...[
                  const SizedBox(height: 2),
                  Text(
                    _fmtDate(_dueDate!),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: _C.primary,
                      letterSpacing: -0.2,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (has)
            GestureDetector(
              onTap: () => setState(() => _dueDate = null),
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: _C.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close_rounded,
                    size: 13, color: _C.primary),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: _C.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text('Pick',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _C.primary,
                  )),
            ),
        ]),
      ),
    );
  }

  // ── CTA ───────────────────────────────────────────────────────────────────────

  Widget _buildSubmitButton(bool isEdit) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_C.gradStart, _C.gradEnd],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _C.primary.withOpacity(0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _submit,
          borderRadius: BorderRadius.circular(16),
          splashColor: Colors.white.withOpacity(0.15),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isEdit
                      ? Icons.check_circle_outline_rounded
                      : Icons.add_task_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Text(
                  isEdit ? 'Save Changes' : 'Create Task',
                  style: _S.cta,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────────

  InputDecoration _fieldDeco({
    required String hint,
    required IconData icon,
    bool multiline = false,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: _S.hint,
      filled: true,
      fillColor: _C.fieldBg,
      prefixIcon: Padding(
        padding: multiline
            ? const EdgeInsets.only(bottom: 50)
            : EdgeInsets.zero,
        child: Icon(icon, size: 18, color: _C.inkLight),
      ),
      contentPadding:
      const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _C.stroke),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _C.stroke),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _C.strokeFocus, width: 1.8),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _C.high),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _C.high, width: 1.8),
      ),
      errorStyle: const TextStyle(fontSize: 12, color: _C.high),
    );
  }

  String _fmtDate(DateTime d) {
    const months = ['Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'];
    const weekdays = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
    return '${weekdays[d.weekday - 1]}, ${months[d.month - 1]} ${d.day}, ${d.year}';
  }
}

// ─── Shared Widgets ─────────────────────────────────────────────────────────────

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);
  @override
  Widget build(BuildContext context) =>
      Text(text, style: _S.fieldLabel);
}

// ─── Priority Picker ────────────────────────────────────────────────────────────

class _PriorityPicker extends StatelessWidget {
  final TaskPriority? selected;
  final bool hasError;
  final ValueChanged<TaskPriority> onChanged;

  const _PriorityPicker({
    required this.selected,
    required this.hasError,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: TaskPriority.values.map((p) {
            final active = selected == p;
            final clr  = _clr(p);
            final bg   = _bg(p);
            final last = p == TaskPriority.values.last;

            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: last ? 0 : 10),
                child: GestureDetector(
                  onTap: () => onChanged(p),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: active ? bg : _C.fieldBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: active ? clr : _C.stroke,
                        width: active ? 1.8 : 1,
                      ),
                      boxShadow: active
                          ? [
                        BoxShadow(
                          color: clr.withOpacity(0.20),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        )
                      ]
                          : [],
                    ),
                    child: Column(children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: active
                              ? clr.withOpacity(0.15)
                              : _C.stroke.withOpacity(0.6),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(_ico(p),
                            size: 16,
                            color: active ? clr : _C.inkLight),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        _lbl(p),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: active
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: active ? clr : _C.inkMid,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ]),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(top: 8, left: 2),
            child: Row(children: [
              const Icon(Icons.error_outline_rounded,
                  size: 13, color: _C.high),
              const SizedBox(width: 4),
              Text('Select a priority level',
                  style: const TextStyle(
                      fontSize: 12, color: _C.high,
                      fontWeight: FontWeight.w500)),
            ]),
          ),
      ],
    );
  }

  Color _clr(TaskPriority p) {
    switch (p) {
      case TaskPriority.low:    return _C.low;
      case TaskPriority.medium: return _C.mid;
      case TaskPriority.high:   return _C.high;
    }
  }

  Color _bg(TaskPriority p) {
    switch (p) {
      case TaskPriority.low:    return _C.lowBg;
      case TaskPriority.medium: return _C.midBg;
      case TaskPriority.high:   return _C.highBg;
    }
  }

  IconData _ico(TaskPriority p) {
    switch (p) {
      case TaskPriority.low:    return Icons.keyboard_arrow_down_rounded;
      case TaskPriority.medium: return Icons.drag_handle_rounded;
      case TaskPriority.high:   return Icons.keyboard_arrow_up_rounded;
    }
  }

  String _lbl(TaskPriority p) {
    switch (p) {
      case TaskPriority.low:    return 'Low';
      case TaskPriority.medium: return 'Medium';
      case TaskPriority.high:   return 'High';
    }
  }
}

/*import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/task.dart';
import '../cubit/task_cubit.dart';

// ─── Design Tokens ─────────────────────────────────────────────────────────────
// Light theme palette — inspired by Linear, Notion, Razorpay
class _C {
  // Backgrounds
  static const scaffoldBg  = Color(0xFFF5F6FA); // cool off-white — never stark white
  static const cardBg      = Color(0xFFFFFFFF); // pure white cards
  static const fieldBg     = Color(0xFFF8F9FC); // subtle field fill

  // Primary — Indigo (professional, trustworthy, used by Linear/Notion)
  static const primary     = Color(0xFF4F46E5); // indigo-600
  static const primarySoft = Color(0xFFEEEDFD); // indigo tint for badges/chips

  // Text
  static const textPrimary   = Color(0xFF111827); // near-black
  static const textSecondary = Color(0xFF6B7280); // gray-500
  static const textHint      = Color(0xFFADB5BD); // gray-400

  // Borders & Dividers
  static const border  = Color(0xFFE5E7EB); // gray-200
  static const divider = Color(0xFFF3F4F6); // gray-100

  // Status / Priority
  static const priorityLow    = Color(0xFF059669); // emerald-600
  static const priorityMedium = Color(0xFFD97706); // amber-600
  static const priorityHigh   = Color(0xFFDC2626); // red-600

  static const priorityLowBg    = Color(0xFFD1FAE5);
  static const priorityMediumBg = Color(0xFFFEF3C7);
  static const priorityHighBg   = Color(0xFFFEE2E2);

  // Shadow
  static const shadow = Color(0x0D000000); // 5% black
}

class _T {
  static const pageTitle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: _C.textPrimary,
    letterSpacing: -0.3,
  );
  static const sectionLabel = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: _C.textSecondary,
    letterSpacing: 1.2,
  );
  static const fieldLabel = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: _C.textSecondary,
  );
  static const fieldText = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: _C.textPrimary,
  );
  static const hintText = TextStyle(
    fontSize: 14,
    color: _C.textHint,
  );
  static const ctaLabel = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
    color: Colors.white,
  );
}
// ───────────────────────────────────────────────────────────────────────────────

class AddEditTaskPage extends StatefulWidget {
  final Task? task;
  const AddEditTaskPage({super.key, this.task});

  @override
  State<AddEditTaskPage> createState() => _AddEditTaskPageState();
}

class _AddEditTaskPageState extends State<AddEditTaskPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  DateTime? _selectedDate;
  TaskPriority? _selectedPriority;
  bool _priorityError = false;

  late final AnimationController _fadeCtrl;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _titleController =
        TextEditingController(text: widget.task?.title ?? '');
    _descriptionController =
        TextEditingController(text: widget.task?.description ?? '');
    _selectedDate     = widget.task?.dueDate;
    _selectedPriority = widget.task?.priority;

    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    )..forward();
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  // ── Actions ───────────────────────────────────────────────────────────────

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      initialDate: _selectedDate ?? DateTime.now(),
      builder: (ctx, child) => Theme(
        data: ThemeData.light().copyWith(
          colorScheme: const ColorScheme.light(
            primary: _C.primary,
            onPrimary: Colors.white,
            surface: Colors.white,
            onSurface: _C.textPrimary,
          ),
          dialogBackgroundColor: Colors.white,
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  void _saveTask() {
    final formValid = _formKey.currentState!.validate();
    if (_selectedPriority == null) {
      setState(() => _priorityError = true);
    }
    if (!formValid || _selectedPriority == null) return;

    final task = Task(
      id:          widget.task?.id ?? const Uuid().v4(),
      title:       _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      dueDate:     _selectedDate,
      priority:    _selectedPriority!,
      isCompleted: widget.task?.isCompleted ?? false,
    );

    if (widget.task == null) {
      context.read<TaskCubit>().addTask(task);
    } else {
      context.read<TaskCubit>().updateTask(task);
    }
    Navigator.pop(context);
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.task != null;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Theme(
        data: _lightTheme(),
        child: Scaffold(
          backgroundColor: _C.scaffoldBg,
          appBar: _buildAppBar(isEdit),
          body: FadeTransition(
            opacity: _fadeAnim,
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                children: [
                  _HeaderRow(isEdit: isEdit),
                  const SizedBox(height: 20),

                  // ── Card 1: Task Details ──────────────────────────────
                  _SectionCard(
                    label: 'TASK DETAILS',
                    icon: Icons.task_alt_rounded,
                    children: [
                      _FieldLabel('Title'),
                      const SizedBox(height: 6),
                      _buildTitleField(),
                      const SizedBox(height: 18),
                      _FieldLabel('Description'),
                      const SizedBox(height: 6),
                      _buildDescriptionField(),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // ── Card 2: Schedule ─────────────────────────────────
                  _SectionCard(
                    label: 'DUE DATE',
                    icon: Icons.schedule_rounded,
                    children: [
                      _buildDateSelector(),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // ── Card 3: Priority ─────────────────────────────────
                  _SectionCard(
                    label: 'PRIORITY',
                    icon: Icons.flag_rounded,
                    children: [
                      _PrioritySelector(
                        selected: _selectedPriority,
                        hasError: _priorityError,
                        onChanged: (p) => setState(() {
                          _selectedPriority = p;
                          _priorityError = false;
                        }),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),
                  _buildCTA(isEdit),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── AppBar ────────────────────────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar(bool isEdit) {
    return AppBar(
      backgroundColor: _C.scaffoldBg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      leading: Padding(
        padding: const EdgeInsets.only(left: 12),
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _C.cardBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _C.border),
              boxShadow: const [
                BoxShadow(color: _C.shadow, blurRadius: 4, offset: Offset(0, 1)),
              ],
            ),
            child: const Icon(Icons.arrow_back_ios_new_rounded,
                size: 15, color: _C.textPrimary),
          ),
        ),
      ),
      title: Text(
        isEdit ? 'Edit Task' : 'New Task',
        style: _T.pageTitle,
      ),
      centerTitle: true,
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              foregroundColor: _C.textSecondary,
              padding: EdgeInsets.zero,
            ),
            child: const Text('Cancel',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          ),
        ),
      ],
    );
  }

  // ── Form Fields ───────────────────────────────────────────────────────────

  Widget _buildTitleField() {
    return TextFormField(
      controller: _titleController,
      style: _T.fieldText,
      textCapitalization: TextCapitalization.sentences,
      decoration: _inputDeco(
        hint: 'e.g. Review Q3 financial report',
        prefixIcon: Icons.edit_rounded,
      ),
      validator: (v) =>
      (v == null || v.trim().isEmpty) ? 'Title cannot be empty' : null,
    );
  }

  Widget _buildDescriptionField() {
    return TextFormField(
      controller: _descriptionController,
      style: _T.fieldText,
      maxLines: 4,
      minLines: 3,
      textCapitalization: TextCapitalization.sentences,
      decoration: _inputDeco(
        hint: 'Add context, notes or acceptance criteria…',
        prefixIcon: Icons.notes_rounded,
        alignLabelWithHint: true,
      ),
    );
  }

  Widget _buildDateSelector() {
    final hasDate = _selectedDate != null;
    return GestureDetector(
      onTap: _pickDate,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: hasDate ? _C.primarySoft : _C.fieldBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasDate ? _C.primary.withOpacity(0.3) : _C.border,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: hasDate ? _C.primary.withOpacity(0.1) : _C.border,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.calendar_month_rounded,
                size: 17,
                color: hasDate ? _C.primary : _C.textSecondary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (hasDate)
                    Text('Due date',
                        style: _T.fieldLabel.copyWith(
                            color: _C.primary.withOpacity(0.7), fontSize: 11)),
                  Text(
                    hasDate ? _formatDate(_selectedDate!) : 'Select a due date',
                    style: hasDate
                        ? _T.fieldText.copyWith(
                        color: _C.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 14)
                        : _T.hintText,
                  ),
                ],
              ),
            ),
            if (hasDate)
              GestureDetector(
                onTap: () => setState(() => _selectedDate = null),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: _C.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close_rounded,
                      size: 13, color: _C.primary),
                ),
              )
            else
              const Icon(Icons.chevron_right_rounded,
                  size: 18, color: _C.textHint),
          ],
        ),
      ),
    );
  }

  // ── CTA ───────────────────────────────────────────────────────────────────

  Widget _buildCTA(bool isEdit) {
    return SizedBox(
      height: 52,
      child: ElevatedButton(
        onPressed: _saveTask,
        style: ElevatedButton.styleFrom(
          backgroundColor: _C.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isEdit ? Icons.check_circle_outline_rounded : Icons.add_task_rounded,
              size: 19,
            ),
            const SizedBox(width: 8),
            Text(
              isEdit ? 'Save Changes' : 'Create Task',
              style: _T.ctaLabel,
            ),
          ],
        ),
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  InputDecoration _inputDeco({
    required String hint,
    required IconData prefixIcon,
    bool alignLabelWithHint = false,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: _T.hintText,
      alignLabelWithHint: alignLabelWithHint,
      prefixIcon: Padding(
        padding: alignLabelWithHint
            ? const EdgeInsets.only(bottom: 52)
            : EdgeInsets.zero,
        child: Icon(prefixIcon, size: 18, color: _C.textSecondary),
      ),
      filled: true,
      fillColor: _C.fieldBg,
      contentPadding:
      const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _C.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _C.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _C.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _C.priorityHigh),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _C.priorityHigh, width: 1.5),
      ),
      errorStyle: const TextStyle(fontSize: 12, color: _C.priorityHigh),
    );
  }

  String _formatDate(DateTime d) {
    const m = [
      'Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    const days = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
    return '${days[d.weekday - 1]}, ${m[d.month - 1]} ${d.day}, ${d.year}';
  }

  ThemeData _lightTheme() {
    return ThemeData.light().copyWith(
      colorScheme: const ColorScheme.light(
        primary: _C.primary,
        surface: _C.cardBg,
        onSurface: _C.textPrimary,
      ),
    );
  }
}

// ─── Sub-Widgets ───────────────────────────────────────────────────────────────

/// Page header: greeting line + contextual subtitle
class _HeaderRow extends StatelessWidget {
  final bool isEdit;
  const _HeaderRow({required this.isEdit});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: _C.primarySoft,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 5, height: 5,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: _C.primary,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                isEdit ? 'Editing task' : 'New task',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: _C.primary,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Reusable card wrapper with icon + section label header
class _SectionCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final List<Widget> children;

  const _SectionCard({
    required this.label,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _C.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _C.border),
        boxShadow: const [
          BoxShadow(
            color: _C.shadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: _C.primarySoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 14, color: _C.primary),
              ),
              const SizedBox(width: 8),
              Text(label, style: _T.sectionLabel),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: _C.divider, height: 1),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: _T.fieldLabel.copyWith(
            color: _C.textPrimary, fontWeight: FontWeight.w500));
  }
}

/// Color-coded animated priority selector
class _PrioritySelector extends StatelessWidget {
  final TaskPriority? selected;
  final bool hasError;
  final ValueChanged<TaskPriority> onChanged;

  const _PrioritySelector({
    required this.selected,
    required this.hasError,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: TaskPriority.values.map((p) {
            final isSelected = selected == p;
            final color  = _color(p);
            final bgTint = _bgTint(p);

            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                    right: p != TaskPriority.values.last ? 8 : 0),
                child: GestureDetector(
                  onTap: () => onChanged(p),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    decoration: BoxDecoration(
                      color: isSelected ? bgTint : _C.fieldBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? color : _C.border,
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? color.withOpacity(0.15)
                                : _C.border.withOpacity(0.5),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _icon(p),
                            size: 15,
                            color: isSelected ? color : _C.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _label(p),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected ? color : _C.textSecondary,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(top: 8, left: 2),
            child: Text(
              'Please select a priority level',
              style: TextStyle(
                fontSize: 12,
                color: _C.priorityHigh.withOpacity(0.9),
              ),
            ),
          ),
      ],
    );
  }

  Color _color(TaskPriority p) {
    switch (p) {
      case TaskPriority.low:    return _C.priorityLow;
      case TaskPriority.medium: return _C.priorityMedium;
      case TaskPriority.high:   return _C.priorityHigh;
    }
  }

  Color _bgTint(TaskPriority p) {
    switch (p) {
      case TaskPriority.low:    return _C.priorityLowBg;
      case TaskPriority.medium: return _C.priorityMediumBg;
      case TaskPriority.high:   return _C.priorityHighBg;
    }
  }

  IconData _icon(TaskPriority p) {
    switch (p) {
      case TaskPriority.low:    return Icons.south_rounded;
      case TaskPriority.medium: return Icons.drag_handle_rounded;
      case TaskPriority.high:   return Icons.north_rounded;
    }
  }

  String _label(TaskPriority p) {
    switch (p) {
      case TaskPriority.low:    return 'Low';
      case TaskPriority.medium: return 'Medium';
      case TaskPriority.high:   return 'High';
    }
  }
}*/

/*import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/task.dart';
import '../cubit/task_cubit.dart';

// ─── Design Tokens ────────────────────────────────────────────────────────────
class _AppColors {
  static const scaffoldBg   = Color(0xFF0A0F1E);
  static const cardSurface  = Color(0xFF141929);
  static const fieldSurface = Color(0xFF1C2340);
  static const primary      = Color(0xFF5C6BC0);
  static const primaryLight = Color(0xFF7986CB);
  static const textPrimary  = Color(0xFFE8EAF6);
  static const textSecondary= Color(0xFF9FA8DA);
  static const divider      = Color(0xFF242B4A);

  // Priority chip colors
  static const priorityLow    = Color(0xFF26A69A);
  static const priorityMedium = Color(0xFFFFA726);
  static const priorityHigh   = Color(0xFFEF5350);
}

class _AppTextStyles {
  static const pageTitle = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: _AppColors.textPrimary,
    letterSpacing: 0.2,
  );
  static const sectionLabel = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: _AppColors.textSecondary,
    letterSpacing: 1.4,
  );
  static const fieldText = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: _AppColors.textPrimary,
  );
  static const hintText = TextStyle(
    fontSize: 15,
    color: _AppColors.textSecondary,
  );
  static const ctaLabel = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.4,
    color: Colors.white,
  );
}
// ─────────────────────────────────────────────────────────────────────────────

class AddEditTaskPage extends StatefulWidget {
  final Task? task;

  const AddEditTaskPage({super.key, this.task});

  @override
  State<AddEditTaskPage> createState() => _AddEditTaskPageState();
}

class _AddEditTaskPageState extends State<AddEditTaskPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  DateTime? _selectedDate;
  TaskPriority? _selectedPriority;

  late final AnimationController _fadeCtrl;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _titleController =
        TextEditingController(text: widget.task?.title ?? '');
    _descriptionController =
        TextEditingController(text: widget.task?.description ?? '');
    _selectedDate     = widget.task?.dueDate;
    _selectedPriority = widget.task?.priority;

    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    )..forward();
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  // ── Actions ──────────────────────────────────────────────────────────────

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      initialDate: _selectedDate ?? DateTime.now(),
      builder: (context, child) => Theme(
        data: _datePickerTheme(context),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  void _saveTask() {
    if (!_formKey.currentState!.validate()) return;
    final task = Task(
      id:          widget.task?.id ?? const Uuid().v4(),
      title:       _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      dueDate:     _selectedDate,
      priority:    _selectedPriority!,
      isCompleted: widget.task?.isCompleted ?? false,
    );

    if (widget.task == null) {
      context.read<TaskCubit>().addTask(task);
    } else {
      context.read<TaskCubit>().updateTask(task);
    }
    Navigator.pop(context);
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.task != null;

    return Theme(
      data: _buildTheme(context),
      child: Scaffold(
        backgroundColor: _AppColors.scaffoldBg,
        appBar: _buildAppBar(isEdit),
        body: FadeTransition(
          opacity: _fadeAnim,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _TaskStatusBadge(isEdit: isEdit),
                        const SizedBox(height: 24),
                        _buildCard(children: [
                          _SectionLabel('TASK DETAILS'),
                          const SizedBox(height: 16),
                          _buildTitleField(),
                          const SizedBox(height: 16),
                          _buildDivider(),
                          const SizedBox(height: 16),
                          _buildDescriptionField(),
                        ]),
                        const SizedBox(height: 16),
                        _buildCard(children: [
                          _SectionLabel('SCHEDULE & PRIORITY'),
                          const SizedBox(height: 16),
                          _buildDateField(),
                          const SizedBox(height: 20),
                          _buildDivider(),
                          const SizedBox(height: 20),
                          _PrioritySelector(
                            selected: _selectedPriority,
                            onChanged: (p) =>
                                setState(() => _selectedPriority = p),
                          ),
                          if (_selectedPriority == null)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                'Select a priority to continue',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: _AppColors.priorityHigh
                                      .withOpacity(0.85),
                                ),
                              ),
                            ),
                        ]),
                        const SizedBox(height: 80), // clearance for sticky CTA
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: _buildCTA(isEdit),
      ),
    );
  }

  // ── AppBar ────────────────────────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar(bool isEdit) {
    return AppBar(
      backgroundColor: _AppColors.scaffoldBg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: _AppColors.fieldSurface,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.arrow_back_ios_new_rounded,
              size: 16, color: _AppColors.textPrimary),
        ),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(isEdit ? 'Edit Task' : 'New Task',
          style: _AppTextStyles.pageTitle),
      centerTitle: true,
    );
  }

  // ── Form Widgets ──────────────────────────────────────────────────────────

  Widget _buildCard({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _AppColors.cardSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _AppColors.divider, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }

  Widget _buildDivider() =>
      Divider(color: _AppColors.divider, height: 1, thickness: 1);

  Widget _buildTitleField() {
    return TextFormField(
      controller: _titleController,
      style: _AppTextStyles.fieldText,
      decoration: _fieldDecoration(
        label: 'Task Title',
        hint: 'e.g. Review Q3 financial report',
        icon: Icons.edit_note_rounded,
      ),
      validator: (v) =>
      (v == null || v.trim().isEmpty) ? 'Title is required' : null,
    );
  }

  Widget _buildDescriptionField() {
    return TextFormField(
      controller: _descriptionController,
      style: _AppTextStyles.fieldText,
      maxLines: 4,
      minLines: 3,
      decoration: _fieldDecoration(
        label: 'Description',
        hint: 'Add details, context, or notes…',
        icon: Icons.notes_rounded,
        alignLabelWithHint: true,
      ),
    );
  }

  Widget _buildDateField() {
    final hasDate = _selectedDate != null;
    final label = hasDate
        ? _formatDate(_selectedDate!)
        : 'Set Due Date';

    return GestureDetector(
      onTap: _pickDate,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: _AppColors.fieldSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _AppColors.divider),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: _AppColors.primary.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.calendar_month_rounded,
                  size: 18,
                  color: hasDate
                      ? _AppColors.primaryLight
                      : _AppColors.textSecondary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: hasDate
                    ? _AppTextStyles.fieldText.copyWith(
                  color: _AppColors.primaryLight,
                  fontWeight: FontWeight.w600,
                )
                    : _AppTextStyles.hintText,
              ),
            ),
            if (hasDate)
              GestureDetector(
                onTap: () => setState(() => _selectedDate = null),
                child: Icon(Icons.close_rounded,
                    size: 18, color: _AppColors.textSecondary),
              )
            else
              Icon(Icons.chevron_right_rounded,
                  size: 18, color: _AppColors.textSecondary),
          ],
        ),
      ),
    );
  }

  // ── CTA Button ────────────────────────────────────────────────────────────

  Widget _buildCTA(bool isEdit) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.of(context).padding.bottom + 16,
      ),
      decoration: BoxDecoration(
        color: _AppColors.scaffoldBg,
        border: Border(
          top: BorderSide(color: _AppColors.divider, width: 1),
        ),
      ),
      child: SizedBox(
        height: 56,
        child: ElevatedButton(
          onPressed: () {
            if (_selectedPriority == null) {
              setState(() {}); // trigger priority error display
              return;
            }
            _saveTask();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: _AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(isEdit ? Icons.check_circle_outline_rounded
                  : Icons.add_task_rounded,
                  size: 20),
              const SizedBox(width: 10),
              Text(
                isEdit ? 'Save Changes' : 'Create Task',
                style: _AppTextStyles.ctaLabel,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  InputDecoration _fieldDecoration({
    required String label,
    required String hint,
    required IconData icon,
    bool alignLabelWithHint = false,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      alignLabelWithHint: alignLabelWithHint,
      prefixIcon: Padding(
        padding: alignLabelWithHint
            ? const EdgeInsets.only(bottom: 52, right: 0)
            : EdgeInsets.zero,
        child: Icon(icon, size: 20),
      ),
      filled: true,
      fillColor: _AppColors.fieldSurface,
      labelStyle: const TextStyle(color: _AppColors.textSecondary, fontSize: 14),
      hintStyle: _AppTextStyles.hintText.copyWith(fontSize: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _AppColors.divider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _AppColors.divider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide:
        const BorderSide(color: _AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _AppColors.priorityHigh),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide:
        const BorderSide(color: _AppColors.priorityHigh, width: 1.5),
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  ThemeData _buildTheme(BuildContext context) {
    return Theme.of(context).copyWith(
      colorScheme: const ColorScheme.dark(
        primary: _AppColors.primary,
        surface: _AppColors.cardSurface,
        onSurface: _AppColors.textPrimary,
      ),
    );
  }

  ThemeData _datePickerTheme(BuildContext context) {
    return ThemeData.dark().copyWith(
      colorScheme: const ColorScheme.dark(
        primary: _AppColors.primary,
        onPrimary: Colors.white,
        surface: _AppColors.cardSurface,
        onSurface: _AppColors.textPrimary,
      ),
      dialogBackgroundColor: _AppColors.cardSurface,
    );
  }
}

// ─── Extracted Sub-Widgets ────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text, style: _AppTextStyles.sectionLabel);
  }
}

/// Status badge shown beneath the app bar
class _TaskStatusBadge extends StatelessWidget {
  final bool isEdit;
  const _TaskStatusBadge({required this.isEdit});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: _AppColors.primary.withOpacity(0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _AppColors.primary.withOpacity(0.3),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: _AppColors.primaryLight,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                isEdit ? 'Editing task' : 'New task',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _AppColors.primaryLight,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Color-coded priority chip selector — the signature FinTech element
class _PrioritySelector extends StatelessWidget {
  final TaskPriority? selected;
  final ValueChanged<TaskPriority> onChanged;

  const _PrioritySelector({
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionLabel('PRIORITY LEVEL'),
        const SizedBox(height: 12),
        Row(
          children: TaskPriority.values.map((priority) {
            final isSelected = selected == priority;
            final color = _priorityColor(priority);
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => onChanged(priority),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? color.withOpacity(0.18)
                          : _AppColors.fieldSurface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected ? color : _AppColors.divider,
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          _priorityIcon(priority),
                          size: 22,
                          color: isSelected
                              ? color
                              : _AppColors.textSecondary,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _priorityLabel(priority),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? color
                                : _AppColors.textSecondary,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Color _priorityColor(TaskPriority p) {
    switch (p) {
      case TaskPriority.low:    return _AppColors.priorityLow;
      case TaskPriority.medium: return _AppColors.priorityMedium;
      case TaskPriority.high:   return _AppColors.priorityHigh;
    }
  }

  IconData _priorityIcon(TaskPriority p) {
    switch (p) {
      case TaskPriority.low:    return Icons.arrow_downward_rounded;
      case TaskPriority.medium: return Icons.remove_rounded;
      case TaskPriority.high:   return Icons.arrow_upward_rounded;
    }
  }

  String _priorityLabel(TaskPriority p) {
    switch (p) {
      case TaskPriority.low:    return 'LOW';
      case TaskPriority.medium: return 'MEDIUM';
      case TaskPriority.high:   return 'HIGH';
    }
  }
}*/

/*
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/task.dart';
import '../cubit/task_cubit.dart';

class AddEditTaskPage extends StatefulWidget {
  final Task? task;

  const AddEditTaskPage({
    super.key,
    this.task,
  });

  @override
  State<AddEditTaskPage> createState() => _AddEditTaskPageState();
}

class _AddEditTaskPageState extends State<AddEditTaskPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  DateTime? _selectedDate;
  TaskPriority? _selectedPriority;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task?.title ?? '');
    _descriptionController = TextEditingController(text: widget.task?.description ?? '');
    _selectedDate = widget.task?.dueDate;
    _selectedPriority = widget.task?.priority;
  }

  @override
  void dispose() {
    // Professional practice: always dispose controllers to avoid memory leaks
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      initialDate: _selectedDate ?? DateTime.now(),
    );

    if (date != null) {
      setState(() => _selectedDate = date);
    }
  }

  void _saveTask() {
    if (!_formKey.currentState!.validate()) return;

    final task = Task(
      id: widget.task?.id ?? const Uuid().v4(),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      dueDate: _selectedDate,
      priority: _selectedPriority!,
      isCompleted: widget.task?.isCompleted ?? false,
    );

    if (widget.task == null) {
      context.read<TaskCubit>().addTask(task);
    } else {
      context.read<TaskCubit>().updateTask(task);
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEdit = widget.task != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Task' : 'New Task'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    prefixIcon: Icon(Icons.title),
                  ),
                  validator: (value) =>
                  (value == null || value.trim().isEmpty) ? 'Title is required' : null,
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    alignLabelWithHint: true,
                    prefixIcon: Padding(
                      padding: EdgeInsets.only(bottom: 60),
                      child: Icon(Icons.description),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Better UI for Date Selection
                InkWell(
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(12),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Due Date',
                      prefixIcon: Icon(Icons.calendar_today),
                    ),
                    child: Text(
                      _selectedDate == null
                          ? 'Select Due Date'
                          : '${_selectedDate!.toLocal()}'.split(' ')[0],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                DropdownButtonFormField<TaskPriority>(
                  value: _selectedPriority,
                  decoration: const InputDecoration(
                    labelText: 'Priority',
                    prefixIcon: Icon(Icons.priority_high),
                  ),
                  items: TaskPriority.values.map((priority) {
                    return DropdownMenuItem(
                      value: priority,
                      child: Text(priority.name.toUpperCase()),
                    );
                  }).toList(),
                  validator: (value) => value == null ? 'Please select a priority' : null,
                  onChanged: (value) => setState(() => _selectedPriority = value),
                ),
                const SizedBox(height: 40),

                // Fixed Button Style
                SizedBox(
                  height: 54,
                  child: FilledButton.icon(
                    onPressed: _saveTask,
                    style: FilledButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: Icon(isEdit ? Icons.check : Icons.add),
                    label: Text(
                      isEdit ? 'Update Task' : 'Create Task',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
*/
