enum UserRole { customer, rider, owner, admin }

extension UserRoleX on UserRole {
  static UserRole fromString(String s) => switch (s.toLowerCase()) {
    'rider'  => UserRole.rider,
    'owner'  => UserRole.owner,
    'admin'  => UserRole.admin,
    _        => UserRole.customer,
  };

  String get home => switch (this) {
    UserRole.customer => '/home',
    UserRole.rider    => '/rider/order',
    UserRole.owner    => '/owner/orders',
    UserRole.admin    => '/admin/orders',
  };
}
