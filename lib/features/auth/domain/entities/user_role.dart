enum UserRole {
  customer,
  storeOwner,
  admin;

  static UserRole fromString(String value) => switch (value) {
        'admin' => UserRole.admin,
        'store_owner' => UserRole.storeOwner,
        _ => UserRole.customer,
      };
}
