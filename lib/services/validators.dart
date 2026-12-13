class Validators {
  Validators._();

  static String? requiredField(String? value, {String label = 'Data'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi';
    }
    return null;
  }

  static String? name(String? value) {
    final required = requiredField(value, label: 'Nama');
    if (required != null) return required;
    if (value!.trim().length < 3) {
      return 'Nama minimal 3 karakter';
    }
    return null;
  }

  static String? phone(String? value) {
    final required = requiredField(value, label: 'Nomor telepon');
    if (required != null) return required;
    final trimmed = value!.trim();
    if (!RegExp(r'^[0-9+\-\s]+$').hasMatch(trimmed)) {
      return 'Nomor telepon hanya boleh berisi angka';
    }
    final digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length < 9 || digits.length > 15) {
      return 'Nomor telepon harus 9-15 digit';
    }
    return null;
  }

  static String? email(String? value) {
    final required = requiredField(value, label: 'Email');
    if (required != null) return required;
    if (!RegExp(r'^[\w\.\-+]+@[\w\-]+\.[\w\.\-]+$').hasMatch(value!.trim())) {
      return 'Format email tidak valid';
    }
    return null;
  }

  static String? address(String? value) {
    final required = requiredField(value, label: 'Alamat');
    if (required != null) return required;
    if (value!.trim().length < 10) {
      return 'Alamat minimal 10 karakter';
    }
    return null;
  }

  static String? password(String? value) {
    final required = requiredField(value, label: 'Password');
    if (required != null) return required;
    if (value!.length < 6) {
      return 'Password minimal 6 karakter';
    }
    return null;
  }
}
