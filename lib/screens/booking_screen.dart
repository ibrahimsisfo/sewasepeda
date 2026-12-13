import 'package:material_ui/material_ui.dart';

import '../data/app_data.dart';
import '../data/bike_data.dart';
import '../models/bike.dart';
import '../models/booking.dart';
import '../services/booking_service.dart';
import '../services/formatters.dart';
import '../services/validators.dart';
import '../state/app_state_scope.dart';
import '../theme/app_theme.dart';
import 'payment_screen.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key, required this.bike});

  final Bike bike;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  bool _initialized = false;
  bool _attempted = false;

  late Bike _selectedBike;
  late DateTime _start;
  late DateTime _end;
  RentalUnit _unit = RentalUnit.hourly;
  String _pickupLocation = rentalLocations.first;
  String _returnLocation = rentalLocations.first;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    final state = AppStateScope.of(context);
    _nameController.text = state.user.name;
    _phoneController.text = state.user.phone;
    _addressController.text = state.user.address;
    _selectedBike = widget.bike;
    _start = BookingService.defaultStart();
    _end = BookingService.defaultEnd(_start);
    _initialized = true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  int get _duration => BookingService.calculateDuration(_start, _end, _unit);

  int get _basePrice =>
      BookingService.calculateBasePrice(_selectedBike, _duration, _unit);

  String? get _scheduleError {
    if (!_end.isAfter(_start)) {
      return 'Waktu pengembalian harus setelah waktu mulai.';
    }
    if (_duration <= 0) {
      return 'Durasi penyewaan minimal 1 ${_unit.unitLabel}.';
    }
    return null;
  }

  void _setStart(DateTime value) {
    setState(() {
      _start = value;
      if (!_end.isAfter(_start)) {
        _end = _start.add(const Duration(hours: 3));
      }
    });
  }

  void _setEnd(DateTime value) {
    setState(() {
      if (value.isAfter(_start)) {
        _end = value;
      } else {
        _end = _start.add(const Duration(hours: 3));
      }
    });
  }

  Future<void> _pickStartDate() async {
    final now = DateTime.now();
    final firstDate = DateTime(now.year, now.month, now.day);
    final initial = _start.isBefore(firstDate) ? firstDate : _start;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate,
      lastDate: DateTime(now.year + 1, now.month, now.day),
      helpText: 'Pilih tanggal mulai',
    );
    if (picked == null || !mounted) return;
    _setStart(
      DateTime(
        picked.year,
        picked.month,
        picked.day,
        _start.hour,
        _start.minute,
      ),
    );
  }

  Future<void> _pickStartTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_start),
      helpText: 'Pilih jam mulai',
    );
    if (picked == null || !mounted) return;
    _setStart(
      DateTime(
        _start.year,
        _start.month,
        _start.day,
        picked.hour,
        picked.minute,
      ),
    );
  }

  Future<void> _pickEndDate() async {
    final now = DateTime.now();
    final firstDate = DateTime(_start.year, _start.month, _start.day);
    final initial = _end.isBefore(firstDate) ? firstDate : _end;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate,
      lastDate: DateTime(now.year + 1, now.month, now.day + 7),
      helpText: 'Pilih tanggal pengembalian',
    );
    if (picked == null || !mounted) return;
    _setEnd(
      DateTime(picked.year, picked.month, picked.day, _end.hour, _end.minute),
    );
  }

  Future<void> _pickEndTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_end),
      helpText: 'Pilih jam pengembalian',
    );
    if (picked == null || !mounted) return;
    _setEnd(
      DateTime(_end.year, _end.month, _end.day, picked.hour, picked.minute),
    );
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    setState(() => _attempted = true);
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid || _scheduleError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Periksa kembali data penyewaan kamu.')),
      );
      return;
    }
    final draft = BookingDraft(
      bike: _selectedBike,
      renterName: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      address: _addressController.text.trim(),
      start: _start,
      end: _end,
      unit: _unit,
      duration: _duration,
      basePrice: _basePrice,
      pickupLocation: _pickupLocation,
      returnLocation: _returnLocation,
      adminFee: 2500,
      insuranceFee: 0,
      paymentMethod: PaymentMethod.eWallet,
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => PaymentScreen(draft: draft)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Formulir Penyewaan'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _StepIndicator(current: 1),
                  const SizedBox(height: 16),
                  _FormSection(
                    icon: Icons.person_rounded,
                    title: 'Data Penyewa',
                    children: [
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Nama penyewa',
                          hintText: 'Masukkan nama lengkap',
                          prefixIcon: Icon(Icons.badge_rounded),
                        ),
                        validator: Validators.name,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Nomor telepon',
                          hintText: '08xxxxxxxxxx',
                          prefixIcon: Icon(Icons.phone_rounded),
                        ),
                        validator: Validators.phone,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _addressController,
                        maxLines: 2,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          labelText: 'Alamat penyewa',
                          hintText: 'Alamat lengkap domisili',
                          prefixIcon: Icon(Icons.home_rounded),
                          alignLabelWithHint: true,
                        ),
                        validator: Validators.address,
                      ),
                    ],
                  ),
                  _FormSection(
                    icon: Icons.pedal_bike_rounded,
                    title: 'Pilihan Sepeda',
                    children: [
                      DropdownButtonFormField<Bike>(
                        initialValue: _selectedBike,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Sepeda',
                          prefixIcon: Icon(Icons.directions_bike_rounded),
                        ),
                        items: bikeCatalog.map((bike) {
                          return DropdownMenuItem<Bike>(
                            value: bike,
                            child: Text(
                              '${bike.name} • ${formatRupiah(bike.pricePerHour)}/jam',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13),
                            ),
                          );
                        }).toList(),
                        onChanged: (bike) {
                          if (bike == null) return;
                          setState(() => _selectedBike = bike);
                        },
                      ),
                    ],
                  ),
                  _FormSection(
                    icon: Icons.event_rounded,
                    title: 'Jadwal Penyewaan',
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _ScheduleCard(
                              title: 'Mulai',
                              date: _start,
                              onDateTap: _pickStartDate,
                              onTimeTap: _pickStartTime,
                              accent: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _ScheduleCard(
                              title: 'Pengembalian',
                              date: _end,
                              onDateTap: _pickEndDate,
                              onTimeTap: _pickEndTime,
                              accent: AppColors.primaryDark,
                            ),
                          ),
                        ],
                      ),
                      if (_attempted && _scheduleError != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _scheduleError!,
                          style: const TextStyle(
                            color: AppColors.danger,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            size: 14,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              'Durasi dihitung otomatis: ${durationText(_duration, _unit)}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Satuan durasi',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      SegmentedButton<RentalUnit>(
                        segments: const [
                          ButtonSegment<RentalUnit>(
                            value: RentalUnit.hourly,
                            label: Text('Per Jam'),
                            icon: Icon(Icons.schedule_rounded, size: 16),
                          ),
                          ButtonSegment<RentalUnit>(
                            value: RentalUnit.daily,
                            label: Text('Per Hari'),
                            icon: Icon(Icons.today_rounded, size: 16),
                          ),
                        ],
                        selected: {_unit},
                        showSelectedIcon: false,
                        onSelectionChanged: (selection) {
                          setState(() => _unit = selection.first);
                        },
                      ),
                    ],
                  ),
                  _FormSection(
                    icon: Icons.place_rounded,
                    title: 'Lokasi',
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue: _pickupLocation,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Lokasi pengambilan',
                          prefixIcon: Icon(Icons.storefront_rounded),
                        ),
                        items: rentalLocations
                            .map(
                              (location) => DropdownMenuItem<String>(
                                value: location,
                                child: Text(
                                  location,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() => _pickupLocation = value);
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _returnLocation,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Lokasi pengembalian',
                          prefixIcon: Icon(Icons.assignment_return_rounded),
                        ),
                        items: rentalLocations
                            .map(
                              (location) => DropdownMenuItem<String>(
                                value: location,
                                child: Text(
                                  location,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() => _returnLocation = value);
                        },
                      ),
                    ],
                  ),
                  _CostSummary(
                    durationLabel: durationText(_duration, _unit),
                    rateLabel:
                        '${formatRupiah(_unit == RentalUnit.hourly ? _selectedBike.pricePerHour : _selectedBike.pricePerDay)} / ${_unit.unitLabel}',
                    subtotal: _basePrice,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: const Border(top: BorderSide(color: AppColors.border)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 18,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
            child: Row(
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Subtotal sewa',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      formatRupiah(_basePrice),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _submit,
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Lanjut ke Pembayaran'),
                        SizedBox(width: 5),
                        Icon(Icons.arrow_forward_rounded, size: 18),
                      ],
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

class _FormSection extends StatelessWidget {
  const _FormSection({
    required this.icon,
    required this.title,
    required this.children,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, size: 17, color: AppColors.primaryDark),
              ),
              const SizedBox(width: 9),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}

class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard({
    required this.title,
    required this.date,
    required this.onDateTap,
    required this.onTimeTap,
    required this.accent,
  });

  final String title;
  final DateTime date;
  final VoidCallback onDateTap;
  final VoidCallback onTimeTap;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: accent,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 6),
          InkWell(
            onTap: onDateTap,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_today_rounded,
                    size: 14,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      formatDateShort(date),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.expand_more_rounded,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 8),
          InkWell(
            onTap: onTimeTap,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  const Icon(
                    Icons.access_time_rounded,
                    size: 14,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      formatTime(date),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.expand_more_rounded,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CostSummary extends StatelessWidget {
  const _CostSummary({
    required this.durationLabel,
    required this.rateLabel,
    required this.subtotal,
  });

  final String durationLabel;
  final String rateLabel;
  final int subtotal;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryDeep, AppColors.primaryDark],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.receipt_long_rounded, size: 18, color: Colors.white),
              SizedBox(width: 7),
              Text(
                'Ringkasan Biaya',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _SummaryRow(label: 'Durasi sewa', value: durationLabel),
          const SizedBox(height: 8),
          _SummaryRow(label: 'Tarif', value: rateLabel),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(color: Colors.white24, height: 1),
          ),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Subtotal sewa',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ),
              Text(
                formatRupiah(subtotal),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Biaya layanan dan asuransi opsional dihitung di halaman pembayaran.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 10,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.current});

  final int current;

  @override
  Widget build(BuildContext context) {
    const steps = ['Formulir', 'Pembayaran', 'Selesai'];
    return Row(
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: i < current
                            ? AppColors.primary
                            : (i == current
                                  ? AppColors.primary
                                  : AppColors.surfaceAlt),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: i < current
                          ? const Icon(
                              Icons.check_rounded,
                              size: 15,
                              color: Colors.white,
                            )
                          : Text(
                              '${i + 1}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: i == current
                                    ? Colors.white
                                    : AppColors.textSecondary,
                              ),
                            ),
                    ),
                    Expanded(
                      child: Container(
                        height: 2,
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        color: i < current
                            ? AppColors.primary
                            : AppColors.border,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Align(
                  alignment: i == 0
                      ? Alignment.centerLeft
                      : (i == steps.length - 1
                            ? Alignment.centerRight
                            : Alignment.center),
                  child: Text(
                    steps[i],
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: i == current
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: i == current
                          ? AppColors.primaryDark
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
