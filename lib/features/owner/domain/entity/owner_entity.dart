class OwnerEntity {
  final int id;
  final String name;
  final String? phoneNumber;
  final String? email;
  final String createdAt;
  final String updatedAt;

  OwnerEntity({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.email,
    required this.createdAt,
    required this.updatedAt,
  });
}
