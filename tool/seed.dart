// Seeds the Supabase project with SAMPLE data and demo logins.
//
//   dart run tool/seed.dart
//
// Idempotent: removes previous demo data (everything on the @vegham.test domain)
// and recreates it. Uses the service-role key from tool/.env, which bypasses RLS.
// That key stays on the developer machine and is never shipped in the apps.
// ignore_for_file: avoid_print

import 'package:supabase/supabase.dart';

import 'src/demo_accounts.dart';
import 'src/tool_env.dart';

Future<void> main() async {
  final env = loadToolEnv();
  final client = SupabaseClient(
    requireKey(env, 'SUPABASE_URL'),
    requireKey(env, 'SUPABASE_SERVICE_ROLE_KEY'),
    authOptions: const AuthClientOptions(autoRefreshToken: false),
  );

  print('› Removing previous demo data…');
  await _resetDemoData(client);

  print('› Creating demo accounts…');
  final ids = <String, String>{};
  for (final account in DemoAccounts.all) {
    final res = await client.auth.admin.createUser(
      AdminUserAttributes(
        email: account.email,
        password: account.password,
        emailConfirm: true,
      ),
    );
    ids[account.email] = res.user!.id;
  }
  // Role is server-assigned as shop_owner by handle_new_user(); promote the admin.
  await client.from('profiles').update({'role': 'admin'}).eq('id', ids[DemoAccounts.admin.email]!);

  print('› Creating shops…');
  final shopIds = <String, String>{};
  for (final shop in _shops(ids)) {
    final row = await client.from('shops').insert(shop).select('id').single();
    shopIds[shop['shop_name']! as String] = row['id'] as String;
  }

  print('› Creating products…');
  final products = _products(shopIds);
  await client.from('products').insert(products);

  print(
    '✓ Seeded ${shopIds.length} shops, ${products.length} products, '
    '${DemoAccounts.all.length} accounts.',
  );
  await client.dispose();
}

Future<void> _resetDemoData(SupabaseClient client) async {
  // Shops (and their products via ON DELETE CASCADE) use demo-domain emails.
  await client.from('shops').delete().like('email', '%@${DemoAccounts.domain}');
  var page = 1;
  while (true) {
    final users = await client.auth.admin.listUsers(page: page, perPage: 200);
    if (users.isEmpty) break;
    for (final user in users) {
      if ((user.email ?? '').endsWith('@${DemoAccounts.domain}')) {
        await client.auth.admin.deleteUser(user.id);
      }
    }
    if (users.length < 200) break;
    page++;
  }
}

List<Map<String, Object?>> _shops(Map<String, String> ids) {
  Map<String, Object?> shop({
    required String shopName,
    required String ownerName,
    required String mobile,
    required String email,
    required String category,
    required String address,
    required int zone,
    required double lat,
    required double lng,
    required String status,
    String? ownerId,
    bool isActive = false,
    String? rejectionReason,
  }) => {
    'owner_id': ownerId,
    'shop_name': shopName,
    'owner_name': ownerName,
    'mobile': mobile,
    'email': email,
    'category': category,
    'address': address,
    'zone': zone,
    'latitude': lat,
    'longitude': lng,
    'status': status,
    'is_active': isActive,
    'rejection_reason': rejectionReason,
  };

  const d = DemoAccounts.domain;
  return [
    // Shops registered by demo owner accounts (one per workflow state)
    shop(
      ownerId: ids[DemoAccounts.activeOwner.email],
      shopName: 'FreshMart Supermarket',
      ownerName: 'Arun Kumar',
      mobile: '+919847012345',
      email: DemoAccounts.activeOwner.email,
      category: 'grocery',
      address: 'MG Road, near Metro Pillar 512, Ernakulam, Kochi 682016',
      zone: 1,
      lat: 9.9816,
      lng: 76.2808,
      status: 'approved',
      isActive: true,
    ),
    shop(
      ownerId: ids[DemoAccounts.pendingOwner.email],
      shopName: 'Green Leaf Organics',
      ownerName: 'Meera Nair',
      mobile: '+919746023456',
      email: DemoAccounts.pendingOwner.email,
      category: 'fruits_vegetables',
      address: 'Panampilly Nagar Main Avenue, Kochi 682036',
      zone: 2,
      lat: 9.9580,
      lng: 76.2950,
      status: 'pending',
    ),
    shop(
      ownerId: ids[DemoAccounts.rejectedOwner.email],
      shopName: 'Sea Catch Fish Market',
      ownerName: 'Faisal Rahman',
      mobile: '+918089034567',
      email: DemoAccounts.rejectedOwner.email,
      category: 'meat_fish',
      address: 'Fort Kochi Beach Road, near Chinese Fishing Nets, Kochi 682001',
      zone: 3,
      lat: 9.9658,
      lng: 76.2421,
      status: 'rejected',
      rejectionReason: 'Trade licence photo is unclear. Please contact support with a valid licence.',
    ),
    shop(
      ownerId: ids[DemoAccounts.inactiveOwner.email],
      shopName: 'Daily Bake House',
      ownerName: 'Thomas Joseph',
      mobile: '+919562045678',
      email: DemoAccounts.inactiveOwner.email,
      category: 'bakery',
      address: 'Kaloor Junction, opposite Stadium Gate 2, Kochi 682017',
      zone: 4,
      lat: 9.9971,
      lng: 76.2990,
      status: 'approved',
    ),
    // Shops onboarded directly by an admin (no owner login)
    shop(
      shopName: 'Milky Way Dairy',
      ownerName: 'Lakshmi Menon',
      mobile: '+919895056789',
      email: 'milkyway@$d',
      category: 'dairy',
      address: 'Edappally Toll, Lulu Mall Road, Kochi 682024',
      zone: 5,
      lat: 10.0261,
      lng: 76.3079,
      status: 'approved',
      isActive: true,
    ),
    shop(
      shopName: 'Spice Route Kitchen',
      ownerName: 'Rahul Varghese',
      mobile: '+917012067890',
      email: 'spiceroute@$d',
      category: 'restaurant',
      address: 'Kakkanad, Infopark Phase 1 Road, Kochi 682042',
      zone: 6,
      lat: 10.0159,
      lng: 76.3419,
      status: 'approved',
      isActive: true,
    ),
    shop(
      shopName: 'CarePlus Pharmacy',
      ownerName: 'Dr. Anjali Das',
      mobile: '+919447078901',
      email: 'careplus@$d',
      category: 'pharmacy',
      address: 'Vyttila Hub, NH 66 Service Road, Kochi 682019',
      zone: 2,
      lat: 9.9673,
      lng: 76.3209,
      status: 'approved',
      isActive: true,
    ),
    shop(
      shopName: 'Kerala General Stores',
      ownerName: 'Suresh Babu',
      mobile: '+919633089012',
      email: 'keralastores@$d',
      category: 'general_store',
      address: 'Thrippunithura Statue Junction, Kochi 682301',
      zone: 3,
      lat: 9.9439,
      lng: 76.3480,
      status: 'pending',
    ),
    shop(
      shopName: 'Malabar Meat Centre',
      ownerName: 'Shameer K',
      mobile: '+918547090123',
      email: 'malabarmeat@$d',
      category: 'meat_fish',
      address: 'Aluva Market Road, near Private Bus Stand, Aluva 683101',
      zone: 5,
      lat: 10.1076,
      lng: 76.3516,
      status: 'pending',
    ),
    shop(
      shopName: 'City Fruits Corner',
      ownerName: 'Joseph Mathew',
      mobile: '+919961001234',
      email: 'cityfruits@$d',
      category: 'fruits_vegetables',
      address: 'Palarivattom Bypass Junction, Kochi 682025',
      zone: 1,
      lat: 10.0049,
      lng: 76.3060,
      status: 'rejected',
      rejectionReason: 'Shop address could not be verified by the field team.',
    ),
  ];
}

List<Map<String, Object?>> _products(Map<String, String> shopIds) {
  Map<String, Object?> p(
    String shop,
    String name,
    String category,
    double price,
    String unit,
    double qty, {
    double? offer,
    bool available = true,
    String? description,
  }) => {
    'shop_id': shopIds[shop],
    'name': name,
    'category': category,
    'selling_price': price,
    'offer_price': offer,
    'unit': unit,
    'quantity': qty,
    'is_available': available,
    'description': description,
  };

  const fresh = 'FreshMart Supermarket';
  const dairy = 'Milky Way Dairy';
  const spice = 'Spice Route Kitchen';
  const care = 'CarePlus Pharmacy';
  return [
    p(
      fresh,
      'Matta Rice (Kerala Red)',
      'staples',
      68,
      'kg',
      120,
      offer: 62,
      description: 'Traditional Palakkadan matta rice, parboiled.',
    ),
    p(fresh, 'Fresh Tomatoes', 'vegetables', 40, 'kg', 35, offer: 34),
    p(
      fresh,
      'Nendran Banana',
      'fruits',
      70,
      'kg',
      25,
      description: 'Ripe Nendran, ideal for pazham pori.',
    ),
    p(
      fresh,
      'Coconut Oil (Cold Pressed)',
      'staples',
      260,
      'litre',
      40,
      offer: 239,
    ),
    p(fresh, 'Toor Dal', 'staples', 145, 'kg', 60),
    p(fresh, 'Farm Eggs', 'dairy_eggs', 84, 'dozen', 30, offer: 78),
    p(
      fresh,
      'Shallots (Small Onion)',
      'vegetables',
      90,
      'kg',
      0,
      available: false,
      description: 'Out of stock until the next harvest delivery.',
    ),
    p(fresh, 'Green Chillies', 'vegetables', 80, 'kg', 8),
    p(
      fresh,
      'Cardamom (Elaichi)',
      'staples',
      3.5,
      'gram',
      750,
      description: 'Idukki green cardamom, priced per gram.',
    ),
    p(fresh, 'Tender Coconut', 'fruits', 45, 'piece', 50),
    p(fresh, 'Banana Chips', 'snacks', 120, 'packet', 45, offer: 99),
    p(fresh, 'Filter Coffee Powder', 'beverages', 210, 'packet', 22),
    p(fresh, 'Dishwash Liquid 500 ml', 'household', 99, 'piece', 18, offer: 89),
    p(fresh, 'Herbal Soap', 'personal_care', 45, 'piece', 70),
    p(fresh, 'Whole Wheat Atta', 'staples', 58, 'kg', 0, available: false),
    p(
      dairy,
      'Toned Milk',
      'dairy_eggs',
      54,
      'litre',
      200,
      description: 'Delivered fresh every morning.',
    ),
    p(dairy, 'Fresh Curd', 'dairy_eggs', 35, 'packet', 80),
    p(dairy, 'Paneer', 'dairy_eggs', 420, 'kg', 15, offer: 399),
    p(spice, 'Kerala Chicken Biryani', 'other', 220, 'piece', 40, offer: 199),
    p(spice, 'Appam with Stew', 'other', 140, 'piece', 30),
    p(spice, 'Fresh Lime Soda', 'beverages', 50, 'piece', 100),
    p(care, 'Paracetamol 500 mg', 'medicines', 30, 'packet', 150),
    p(
      care,
      'Hand Sanitizer 200 ml',
      'personal_care',
      120,
      'piece',
      60,
      offer: 99,
    ),
  ];
}
