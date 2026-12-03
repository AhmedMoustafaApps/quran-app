const _digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

String toArabicDigits(int value) =>
    value.toString().split('').map((c) => _digits[int.parse(c)]).join();
