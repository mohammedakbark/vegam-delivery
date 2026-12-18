// Proves the database enforces the permission matrix (docs/04-security.md).
//
//   dart run tool/security_check.dart
//
// Signs in as the seeded demo users with the PUBLIC anon key only (exactly what
// the apps ship with) and attempts every forbidden action directly against the
// API, bypassing the UI. Each attempt must be denied by RLS, triggers, storage
// policies or the RPC guard. Positive controls prove the checks aren't passing
// because of a broken query. Exits with code 1 if anything is not as expected.
//
// Run after `dart run tool/seed.dart`. Leaves the data unchanged.
// ignore_for_file: avoid_print

import 'dart:io';
import 'dart:typed_data';

import 'package:supabase/supabase.dart';

import 'src/demo_accounts.dart';
import 'src/tool_env.dart';

late final String _url;
late final String _anonKey;
final _results = <_Result>[];

Future<void> main() async {
  final env = loadToolEnv();
  _url = requireKey(env, 'SUPABASE_URL');
  _anonKey = requireKey(env, 'SUPABASE_ANON_KEY');

  final anon = _client();
  final admin = await _signIn(DemoAccounts.admin);
  final active = await _signIn(DemoAccounts.activeOwner);
  final pending = await _signIn(DemoAccounts.pendingOwner);
  final inactive = await _signIn(DemoAccounts.inactiveOwner);

  // Fixtures, looked up as admin (admins may read everything).
  final pendingUid = pending.auth.currentUser!.id;
  final activeUid = active.auth.currentUser!.id;
  final pendingShop = await admin.from('shops').select('id').eq('owner_id', pendingUid).single();
  final activeShop = await admin.from('shops').select('id').eq('owner_id', activeUid).single();
  final inactiveShop = await admin.from('shops').select('id').eq('owner_id', inactive.auth.currentUser!.id).single();
  final foreignProduct = await admin
      .from('products')
      .select('id, name')
      .neq('shop_id', activeShop['id'] as String)
      .limit(1)
      .single();

  print('\nVegham Delivery · database security check\n');

  // ---------- Positive controls (must be ALLOWED) ----------
  await _allowed('Owner can read their own shop', () async {
    final rows = await active.from('shops').select('id');
    return rows.length == 1;
  });
  await _allowed('Admin can read all shops', () async {
    final rows = await admin.from('shops').select('id');
    return rows.length > 1;
  });
  await _allowed('Admin can call admin_dashboard_stats()', () async {
    final stats = await admin.rpc<Map<String, dynamic>>('admin_dashboard_stats');
    return stats.containsKey('total_shops');
  });
  await _allowed('Owner of an active shop can add (and delete) a product', () async {
    final row = await active.from('products').insert(_product(activeShop['id'] as String)).select('id').single();
    await active.from('products').delete().eq('id', row['id'] as String);
    return true;
  });

  // ---------- Anonymous (no login) ----------
  await _denied('Anonymous user cannot read shops', () async {
    final rows = await anon.from('shops').select('id');
    return rows.isNotEmpty;
  });
  await _denied('Anonymous user cannot read products', () async {
    final rows = await anon.from('products').select('id');
    return rows.isNotEmpty;
  });
  await _denied('Anonymous user cannot call admin_dashboard_stats()', () async {
    await anon.rpc<dynamic>('admin_dashboard_stats');
    return true;
  });

  // ---------- Shop owner: isolation ----------
  await _denied("Owner cannot read another owner's shop", () async {
    final rows = await active.from('shops').select('id').eq('id', pendingShop['id'] as String);
    return rows.isNotEmpty;
  });
  await _denied("Owner cannot read another shop's products", () async {
    final rows = await active.from('products').select('id').eq('id', foreignProduct['id'] as String);
    return rows.isNotEmpty;
  });
  await _denied("Owner cannot update another shop's product", () async {
    final rows = await active
        .from('products')
        .update({'name': 'hacked'})
        .eq('id', foreignProduct['id'] as String)
        .select('id');
    return rows.isNotEmpty;
  });
  await _denied('Owner cannot read other users\u2019 profiles', () async {
    final rows = await active.from('profiles').select('id');
    return rows.length > 1;
  });

  // ---------- Shop owner: privilege escalation ----------
  await _denied('Owner cannot approve their own shop', () async {
    final rows = await pending
        .from('shops')
        .update({'status': 'approved', 'is_active': true})
        .eq('id', pendingShop['id'] as String)
        .select('id');
    final now = await admin.from('shops').select('status').eq('id', pendingShop['id'] as String).single();
    return rows.isNotEmpty || now['status'] != 'pending';
  });
  await _denied('Owner cannot re-activate a deactivated shop', () async {
    final rows = await inactive
        .from('shops')
        .update({'is_active': true})
        .eq('id', inactiveShop['id'] as String)
        .select('id');
    return rows.isNotEmpty;
  });
  await _denied('Owner cannot change their role to admin', () async {
    await active.from('profiles').update({'role': 'admin'}).eq('id', activeUid);
    final me = await admin.from('profiles').select('role').eq('id', activeUid).single();
    return me['role'] != 'shop_owner';
  });
  await _denied('Owner cannot delete their shop', () async {
    await active.from('shops').delete().eq('id', activeShop['id'] as String);
    final still = await admin.from('shops').select('id').eq('id', activeShop['id'] as String);
    return still.isEmpty;
  });
  await _denied('Owner cannot call admin_dashboard_stats()', () async {
    await active.rpc<dynamic>('admin_dashboard_stats');
    return true;
  });

  // ---------- Shop owner: workflow rules ----------
  await _denied('Owner cannot add products while the shop is pending', () async {
    await pending.from('products').insert(_product(pendingShop['id'] as String));
    return true;
  });
  await _denied('Owner cannot add products while the shop is deactivated', () async {
    await inactive.from('products').insert(_product(inactiveShop['id'] as String));
    return true;
  });
  await _denied('Owner cannot add products to another shop', () async {
    await active.from('products').insert(_product(pendingShop['id'] as String));
    return true;
  });

  // ---------- Storage ----------
  await _denied("Owner cannot upload into another user's storage folder", () async {
    final path = '$pendingUid/security-check.png';
    await active.storage
        .from('shop-photos')
        .uploadBinary(path, _png, fileOptions: const FileOptions(contentType: 'image/png', upsert: true));
    await admin.storage.from('shop-photos').remove([path]); // clean up if it ever succeeds
    return true;
  });

  // ---------- Database constraints (defence in depth) ----------
  await _denied('Database rejects an offer price above the selling price', () async {
    await active.from('products').insert({
      ..._product(activeShop['id'] as String),
      'selling_price': 50,
      'offer_price': 60,
    });
    return true;
  });

  _report();
  for (final c in [admin, active, pending, inactive, anon]) {
    await c.dispose();
  }
  exit(_results.every((r) => r.ok) ? 0 : 1);
}

SupabaseClient _client() =>
    SupabaseClient(_url, _anonKey, authOptions: const AuthClientOptions(autoRefreshToken: false));

Future<SupabaseClient> _signIn(DemoAccount account) async {
  final client = _client();
  await client.auth.signInWithPassword(email: account.email, password: account.password);
  return client;
}

Map<String, dynamic> _product(String shopId) => {
  'shop_id': shopId,
  'name': 'Security check item',
  'category': 'other',
  'selling_price': 10,
  'unit': 'piece',
  'quantity': 1,
};

/// 1x1 transparent PNG.
final _png = Uint8List.fromList(const [
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52, //
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, 0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
  0x89, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
  0x42, 0x60, 0x82,
]);

/// [attempt] returns true if the forbidden action took effect. An exception
/// from the API (RLS / trigger / policy / CHECK) counts as denied.
Future<void> _denied(String name, Future<bool> Function() attempt) async {
  try {
    final succeeded = await attempt();
    _results.add(_Result(name, ok: !succeeded, detail: succeeded ? 'ACTION WAS ALLOWED' : 'no rows affected'));
  } on PostgrestException catch (e) {
    _results.add(_Result(name, ok: true, detail: 'rejected (${e.code ?? 'error'})'));
  } on StorageException catch (e) {
    _results.add(_Result(name, ok: true, detail: 'rejected (storage ${e.statusCode ?? 'error'})'));
  } on AuthException catch (e) {
    _results.add(_Result(name, ok: true, detail: 'rejected (auth ${e.statusCode ?? 'error'})'));
  }
}

Future<void> _allowed(String name, Future<bool> Function() attempt) async {
  try {
    final ok = await attempt();
    _results.add(_Result(name, ok: ok, detail: ok ? 'allowed' : 'unexpected result', control: true));
  } on Exception catch (e) {
    _results.add(_Result(name, ok: false, detail: 'FAILED: $e', control: true));
  }
}

void _report() {
  for (final r in _results) {
    final mark = r.ok ? 'PASS' : 'FAIL';
    final kind = r.control ? 'control' : 'denied ';
    print('  [$mark] $kind  ${r.name}  ·  ${r.detail}');
  }
  final failed = _results.where((r) => !r.ok).length;
  print('\n${_results.length - failed}/${_results.length} checks passed.');
}

class _Result {
  _Result(this.name, {required this.ok, required this.detail, this.control = false});
  final String name;
  final bool ok;
  final String detail;
  final bool control;
}
