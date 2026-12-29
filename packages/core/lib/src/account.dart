/// The signed-in person.
class Account {
  const Account({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.locale,
    required this.qrToken,
  });
  factory Account.fromJson(Map<String, dynamic> json) => Account(
    id: json['id'] as String,
    fullName: json['fullName'] as String,
    phone: json['phone'] as String,
    locale: json['locale'] as String,
    qrToken: json['qrToken'] as String,
  );
  final String id, fullName, phone, qrToken;

  /// The language the station writes to this person in.
  final String locale;

  /// +9647701234567 as people write it here: 07701234567.
  String get localPhone => phone.replaceFirst('+964', '0');

  Map<String, String> toJson() => {
    'id': id,
    'fullName': fullName,
    'phone': phone,
    'locale': locale,
    'qrToken': qrToken,
  };
}

class Session {
  const Session({required this.token, required this.account});
  factory Session.fromJson(Map<String, dynamic> json) => Session(
    token: json['token'] as String,
    account: Account.fromJson(json['user'] as Map<String, dynamic>),
  );
  final String token;
  final Account account;

  Map<String, Object> toJson() => {'token': token, 'user': account.toJson()};
}
