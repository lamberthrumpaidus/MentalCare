import 'dart:convert';
import 'package:http/http.dart' as http;

class EmailValidation {
  static const adminEmail = 'admin@mentalcare.id';
  static const _blockedDomains = {
    'example.com', 'example.net', 'example.org', 'localhost',
    'mailinator.com', 'yopmail.com', 'guerrillamail.com', '10minutemail.com',
    'tempmail.com', 'gmial.com', 'gmai.com', 'gmal.com', 'hotnail.com',
  };

  static String normalize(String value) => value.trim().toLowerCase();
  static bool reserved(String value) {
    final email = normalize(value);
    return email == adminEmail || email == 'admin@mentalcare.co.id';
  }

  static bool validSyntax(String value) {
    final email = normalize(value);
    if (email.length > 254 || email.split('@').length != 2) return false;
    final parts = email.split('@');
    final local = parts.first, domain = parts.last;
    if (local.isEmpty || local.length > 64 || local.startsWith('.') ||
        local.endsWith('.') || local.contains('..')) return false;
    if (!RegExp(r"^[a-z0-9.!#$%&'*+/=?^_\x60{|}~-]+$").hasMatch(local)) return false;
    final labels = domain.split('.');
    if (labels.length < 2 || !RegExp(r'^[a-z]{2,63}$').hasMatch(labels.last)) return false;
    return labels.every((label) =>
      label.length <= 63 && RegExp(r'^[a-z0-9](?:[a-z0-9-]*[a-z0-9])?$').hasMatch(label));
  }

  static bool allowedRegistration(String value) {
    if (!validSyntax(value) || reserved(value)) return false;
    final domain = normalize(value).split('@').last;
    return !_blockedDomains.any((d) => domain == d || domain.endsWith('.$d')) &&
      !['.test','.invalid','.localhost','.example'].any((suffix) => domain.endsWith(suffix));
  }

  // Only the domain is sent to the DNS resolver, never the local part or password.
  // A valid MX indicates a mail-enabled domain, not ownership of an individual mailbox.
  static Future<bool> hasMailDomain(String value, {http.Client? client}) async {
    if (!allowedRegistration(value)) return false;
    final domain = normalize(value).split('@').last;
    final own = client == null;
    final c = client ?? http.Client();
    try {
      final uri = Uri.https('dns.google', '/resolve', {
        'name': domain, 'type': 'MX', 'edns_client_subnet': '0.0.0.0/0',
      });
      final response = await c.get(uri).timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) throw StateError('DNS unavailable');
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final status = body['Status'];
      if (status == 3) return false;
      if (status != 0) throw StateError('DNS unavailable');
      final answers = (body['Answer'] as List? ?? []).whereType<Map>();
      return answers.any((record) => record['type'] == 15 &&
        RegExp(r'^\d+\s+[^.\s][^\s]*\.?$').hasMatch(record['data'].toString()));
    } finally {
      if (own) c.close();
    }
  }
}
