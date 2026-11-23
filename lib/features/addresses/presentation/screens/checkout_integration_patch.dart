// ─────────────────────────────────────────────────────────────────────────────
// PATCH — update checkout_screen.dart to use AddressPicker
// ─────────────────────────────────────────────────────────────────────────────
//
// 1. New import:
//    import 'package:zayyak/features/addresses/domain/entities/customer_address.dart';
//    import 'package:zayyak/features/addresses/presentation/widgets/address_picker.dart';
//
// 2. Add state field:
//    CustomerAddress? _selectedAddress;
//
// 3. Replace the manual address fields section in the form with:
//    AddressPicker(
//      selectedId: _selectedAddress?.id,
//      onSelected: (addr) => setState(() => _selectedAddress = addr),
//    ),
//
// 4. In _submit(), use _selectedAddress?.id as p_address_id:
//    'p_address_id':     _selectedAddress?.id,
//    'p_lat':            _selectedAddress?.lat,
//    'p_lng':            _selectedAddress?.lng,
//    // If no saved address selected, fall back to manual fields:
//    'p_name':           _selectedAddress?.fullName ?? _name.text.trim(),
//    'p_phone':          _selectedAddress?.phone ?? _phone.text.trim(),
//    'p_address':        _selectedAddress?.street ?? _address.text.trim(),
//    'p_city':           _selectedAddress?.city ?? _city.text.trim(),
//
// ─────────────────────────────────────────────────────────────────────────────
