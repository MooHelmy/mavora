/// The signed-in user. Replace [demoProfile] with the data you get from your
/// login / sign-up API.
class UserProfile {
  const UserProfile({
    required this.name,
    required this.email,
    this.isPremium = false,
  });

  final String name;
  final String email;
  final bool isPremium;

  /// "مستخدم مجاني" / "مستخدم مميز"
  String get planLabel => isPremium ? 'مستخدم مميز' : 'مستخدم مجاني';
}

const demoProfile = UserProfile(name: 'أحمد محمد', email: 'ahmed@example.com', isPremium: true);
