class AttendanceItem {
  final int? id;
  final String username;
  final String name;
  final String date;
  final String checkInTime;
  final String checkInLocation;
  final String checkOutTime;
  final String checkOutLocation;

  AttendanceItem({
    this.id,
    required this.username,
    required this.name,
    required this.date,
    required this.checkInTime,
    required this.checkInLocation,
    required this.checkOutTime,
    required this.checkOutLocation,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'name': name,
      'date': date,
      'check_in_time': checkInTime,
      'check_in_location': checkInLocation,
      'check_out_time': checkOutTime,
      'check_out_location': checkOutLocation,
    };
  }

  factory AttendanceItem.fromMap(Map<String, dynamic> map) {
    return AttendanceItem(
      id: map['id'],
      username: map['username'] ?? '',
      name: map['name'] ?? '',
      date: map['date'] ?? '',
      checkInTime: map['check_in_time'] ?? '',
      checkInLocation: map['check_in_location'] ?? '',
      checkOutTime: map['check_out_time'] ?? '',
      checkOutLocation: map['check_out_location'] ?? '',
    );
  }
}
