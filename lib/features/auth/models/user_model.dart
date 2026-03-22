class UserModel {
  String name;
  String email;

  UserModel({required this.name, required this.email});

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(name: map['name'], email: map['email']);
  }
}

//
// class UserModel {
//   final String uid;
//   final String? email;
//   final String? name; // ✅ استخدم name مو fullName
//   final String? photoURL;
//   final String role;
//   final dynamic createdAt; // Timestamp أو String
//
//   UserModel({
//     required this.uid,
//     this.email,
//     this.name,
//     this.photoURL,
//     required this.role,
//     this.createdAt,
//   });
//
//   // من Firebase User إلى UserModel
//   factory UserModel.fromFirebase(User user, {String role = 'customer'}) {
//     return UserModel(
//       uid: user.uid,
//       email: user.email,
//       name: user.displayName ?? '',
//       photoURL: user.photoURL,
//       role: role,
//     );
//   }
//
//   // من JSON (Firestore) إلى UserModel
//   factory UserModel.fromJson(Map<String, dynamic> json) {
//     return UserModel(
//       uid: json['uid'] ?? '',
//       email: json['email'],
//       name: json['name'] ?? json['fullName'] ?? '',
//       // ✅ يقبل الاثنين
//       photoURL: json['photoURL'],
//       role: json['role'] ?? 'customer',
//       createdAt: json['createdAt'], // يحافظ على النوع الأصلي
//     );
//   }
//
//   // من UserModel إلى JSON (لحفظ في Firestore)
//   Map<String, dynamic> toJson() {
//     return {
//       'uid': uid,
//       'email': email,
//       'name': name, // ✅ دائماً name
//       'photoURL': photoURL,
//       'role': role,
//       'createdAt': createdAt ?? FieldValue.serverTimestamp(), // ✅ Timestamp
//     };
//   }
// }
