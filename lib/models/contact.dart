class Contact {
  const Contact({
    required this.id,
    required this.name,
    required this.type,
  });

  final int id;
  final String name;
  final String type;

  factory Contact.fromMap(Map<String, Object?> map) => Contact(
        id: int.tryParse(map['id']?.toString() ?? '') ?? 0,
        name: map['nombre']?.toString() ?? '',
        type: map['tipo']?.toString() ?? 'CLIENTE',
      );
}
