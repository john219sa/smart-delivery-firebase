import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';
import 'package:smart_delivery/core/theme/app_text.dart';
import 'package:smart_delivery/core/widgets/app_text_field.dart';
import 'package:smart_delivery/core/widgets/primary_button.dart';
import 'package:smart_delivery/features/customer/application/address_providers.dart';
import 'package:smart_delivery/features/customer/application/customer_providers.dart';
import 'package:smart_delivery/features/customer/data/customer_models.dart';
import 'package:smart_delivery/features/customer/data/location_service.dart';
import 'package:smart_delivery/features/customer/presentation/widgets/customer_widgets.dart';

/// Bottom sheet لإضافة عنوان جديد. بيرجّع AddressModel لما يتحفظ.
class AddAddressSheet extends ConsumerStatefulWidget {
  const AddAddressSheet({super.key});

  @override
  ConsumerState<AddAddressSheet> createState() => _AddAddressSheetState();
}

class _AddAddressSheetState extends ConsumerState<AddAddressSheet> {
  final _label = TextEditingController(text: 'البيت');
  final _street = TextEditingController();
  LatLng? _coords;
  bool _locating = false;
  bool _saving = false;

  @override
  void dispose() {
    _label.dispose();
    _street.dispose();
    super.dispose();
  }

  Future<void> _locate() async {
    setState(() => _locating = true);
    try {
      final pos = await ref.read(locationServiceProvider).current();
      if (mounted) setState(() => _coords = pos);
    } on LocationException catch (e) {
      if (mounted) showSnack(context, e.message);
    } catch (_) {
      if (mounted) showSnack(context, 'معرفناش نحدد موقعك، جرب تاني');
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _save() async {
    if (_label.text.trim().isEmpty || _street.text.trim().length < 3) {
      showSnack(context, 'اكتب اسم العنوان وتفاصيله');
      return;
    }
    final coords = _coords;
    if (coords == null) {
      showSnack(context, 'اضغط "استخدم موقعي الحالي" الأول');
      return;
    }
    setState(() => _saving = true);
    try {
      final created = await ref
          .read(customerRepositoryProvider)
          .addAddress(
            label: _label.text.trim(),
            street: _street.text.trim(),
            lat: coords.lat,
            lng: coords.lng,
            isDefault: (ref.read(addressesProvider).value ?? const []).isEmpty,
          );
      if (mounted) Navigator.of(context).pop<AddressModel>(created);
    } catch (_) {
      if (mounted)
        showSnack(context, 'حصلت مشكلة وإحنا بنحفظ العنوان، جرب تاني');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final located = _coords != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('عنوان جديد', style: AppText.title(21)),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          children: [
            for (final l in const ['البيت', 'الشغل', 'أخرى'])
              ChoiceChip(
                label: Text(l),
                selected: _label.text.trim() == l,
                onSelected: (_) => setState(() => _label.text = l),
              ),
          ],
        ),
        const SizedBox(height: 12),
        AppTextField(
          controller: _label,
          label: 'اسم العنوان',
          icon: Icons.label_outline_rounded,
        ),
        const SizedBox(height: 12),
        AppTextField(
          controller: _street,
          label: 'الشارع والمنطقة ورقم العمارة والدور',
          icon: Icons.location_on_outlined,
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: _locating ? null : _locate,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primaryDark,
            side: const BorderSide(color: AppColors.primary, width: 1.4),
            minimumSize: const Size.fromHeight(50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25),
            ),
          ),
          icon: _locating
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(
                  located
                      ? Icons.check_circle_rounded
                      : Icons.my_location_rounded,
                ),
          label: Text(
            _locating
                ? 'بنحدد موقعك...'
                : located
                ? 'اتحدد موقعك، اضغط لتحديثه'
                : 'استخدم موقعي الحالي',
          ),
        ),
        if (located)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              '${_coords!.lat.toStringAsFixed(5)} ، ${_coords!.lng.toStringAsFixed(5)}',
              textAlign: TextAlign.center,
              style: AppText.body(12, color: AppColors.textMuted),
            ),
          ),
        const SizedBox(height: 18),
        PrimaryButton(label: 'حفظ العنوان', onPressed: _save, loading: _saving),
      ],
    );
  }
}
