/// Acil çağrı numarası (Türkiye, tek numara).
const emergencyNumber = '112';

/// Telefonun arama ekranını numara yazılı açar; aramayı kullanıcı başlatır.
/// `CALL_PHONE` izni bilerek kullanılmaz (atdd/M7.5).
final emergencyCallUri = Uri(scheme: 'tel', path: emergencyNumber);
