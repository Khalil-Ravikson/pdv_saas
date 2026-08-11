import 'dart:math';

/// Gerador de UUID v4 client-side, sem dependência externa (nenhuma feature
/// anterior precisou de idempotência gerada no client; `sales` é a primeira
/// a usar `client_operation_id` — CLAUDE.md seção 9/16). Se uma segunda
/// feature precisar do mesmo, mover para um pacote (`uuid`) passa a valer a
/// pena; por ora, um gerador mínimo evita adicionar dependência para um
/// único uso.
// TODO(ambiguity): o CLAUDE.md recomenda UUIDs gerados no client para
// idempotência, mas não define o mecanismo. Optou-se por um gerador local
// (RFC 4122 v4, `Random.secure()`) em vez de adicionar o pacote `uuid`,
// já que nenhuma outra feature do repositório introduziu essa dependência
// ainda.
String generateUuidV4() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;

  String hex(int start, int end) => bytes
      .sublist(start, end)
      .map((b) => b.toRadixString(16).padLeft(2, '0'))
      .join();

  return '${hex(0, 4)}-${hex(4, 6)}-${hex(6, 8)}-${hex(8, 10)}-${hex(10, 16)}';
}
