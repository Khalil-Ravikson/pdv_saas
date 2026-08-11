/// Sessão autenticada mínima exposta pelo domínio de `auth`. Não carrega
/// papel/organização — isso pertence à feature `organization` (Fase 3).
final class AppSession {
  const AppSession({required this.userId, required this.email});

  final String userId;
  final String? email;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSession && other.userId == userId && other.email == email);

  @override
  int get hashCode => Object.hash(userId, email);
}
