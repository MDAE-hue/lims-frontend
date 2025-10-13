import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// -------------------- Models --------------------
class User {
  int id;
  String name;
  List<String>? roles;
  String? email;
  int? departmentId;
  String? departmentName;
  List<int>? _roleIds; // simpan ID role jika tersedia dari API

  User({
    required this.id,
    required this.name,
    this.roles,
    this.email,
    this.departmentId,
    this.departmentName,
    List<int>? roleIds,
  }) : _roleIds = roleIds;

  factory User.fromJson(Map<String, dynamic> json) {
    List<String>? parsedRoles;
    List<int>? parsedRoleIds;

    if (json['roles'] != null) {
      parsedRoles = (json['roles'] as List)
          .map((r) => r is String ? r : (r['name']?.toString() ?? ''))
          .toList();

      parsedRoleIds = (json['roles'] as List)
          .map((r) => r is Map && r['id'] != null ? r['id'] as int : null)
          .whereType<int>()
          .toList();
    }

    // Ambil nama departemen jika ada relasi "department"
    String? deptName;
    if (json['department'] != null) {
      if (json['department'] is Map && json['department']['name'] != null) {
        deptName = json['department']['name'];
      }
    }

    return User(
      id: json['id'],
      name: json['name'],
      roles: parsedRoles,
      email: json['email'],
      departmentId: json['department_id'],
      departmentName: deptName,
      roleIds: parsedRoleIds,
    );
  }

  // ✅ Getter baru agar tidak error saat diakses
  List<int> get rolesIds => _roleIds ?? [];
}


class Report {
  int id;
  String noReport;
  String? remark;
  String? location;
  int? departmentId;
  Map<String, dynamic>? department; // ambil object department
  int? statusId;
  Map<String, dynamic>? status; // ambil object status
  Map<String, dynamic>? raw;

  Report({
    required this.id,
    required this.noReport,
    this.remark,
    this.location,
    this.departmentId,
    this.department,
    this.status,
    this.raw,
  });

  factory Report.fromJson(Map<String, dynamic> json) => Report(
        id: json['id'],
        noReport: json['no_report'] ?? "-",
        remark: json['remark'],
        location: json['location'],
        departmentId: json['department_id'],
        department: json['department'],
        status: json['status'],
        raw: json,
      );

  // Getter untuk nama departemen
  String get departmentName => department?['name'] ?? '-';

  // Getter untuk nama status
  String get statusName => status?['name'] ?? '-';

  String get requestedByName => raw?['requested_by_name'] ?? '-';
  String get samplerName => raw?['sampler_name'] ?? '-';
  String get analystName => raw?['analyst_name'] ?? '-';
}




class TestDetail {
  int? id;
  int? reportId;
  String? result;
  String? description;

  TestDetail({this.id, this.reportId, this.result, this.description});

  factory TestDetail.fromJson(Map<String, dynamic> json) => TestDetail(
        id: json['id'],
        reportId: json['report_id'],
        result: json['result'],
        description: json['description'],
      );
}

// -------------------- Config --------------------
// const String BASE_URL = "http://127.0.0.1:8000/api";
const String BASE_URL = "http://10.0.2.2:8000/api";
// -------------------- Helper --------------------
Future<String> _getToken() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString("token") ?? "";
}

Future<Map<String, dynamic>> _apiFetchMap(String endpoint,
    {String method = "GET", Map<String, dynamic>? body}) async {
  final token = await _getToken();
  final headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    if (token.isNotEmpty) 'Authorization': 'Bearer $token',
  };

  final url = Uri.parse(endpoint.startsWith("/") ? "$BASE_URL$endpoint" : "$BASE_URL/$endpoint");

  late http.Response res;
  switch (method.toUpperCase()) {
    case "POST":
      res = await http.post(url, headers: headers, body: jsonEncode(body));
      break;
    case "PUT":
      res = await http.put(url, headers: headers, body: jsonEncode(body));
      break;
    case "DELETE":
      res = await http.delete(url, headers: headers);
      break;
    default:
      res = await http.get(url, headers: headers);
  }

  if (res.statusCode < 200 || res.statusCode >= 300) {
    throw Exception("Request gagal (${res.statusCode}): ${res.body}");
  }

  final decoded = jsonDecode(res.body);
  if (decoded is Map<String, dynamic>) return decoded;
  if (decoded is List) return {'data': decoded};
  throw Exception("Response bukan JSON valid: ${res.body}");
}

// -------------------- Normalize --------------------
List<T> fromJsonList<T>(dynamic payload, T Function(Map<String, dynamic>) fromJson) {
  if (payload == null) return [];
  if (payload is List) return payload.map((e) => fromJson(e as Map<String, dynamic>)).toList();
  if (payload is Map<String, dynamic>) {
    if (payload['data'] is List) return (payload['data'] as List).map((e) => fromJson(e as Map<String, dynamic>)).toList();
    if (payload['users'] is List) return (payload['users'] as List).map((e) => fromJson(e as Map<String, dynamic>)).toList();
    if (payload['reports'] is List) return (payload['reports'] as List).map((e) => fromJson(e as Map<String, dynamic>)).toList();
    return [fromJson(payload)];
  }
  return [];
}

// -------------------- Auth API --------------------
class AuthApi {
  Future<Map<String, dynamic>> login(String email, String password) async {
    return await _apiFetchMap("/login", method: "POST", body: {"email": email, "password": password});
  }

  Future<Map<String, dynamic>> me() async {
    return await _apiFetchMap("/me");
  }

  Future<void> logout() async {
    await _apiFetchMap("/logout", method: "POST");
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("token");
  }
}


// -------------------- USERS API --------------------
class UserApi {
  Future<List<User>> list() async {
    final data = await _apiFetchMap("/users");
    return fromJsonList(data, (json) => User.fromJson(json));
  }

  Future<User?> detail(int id) async {
    final data = await _apiFetchMap("/users/$id");
    final map = data['data'] ?? data;
    return User.fromJson(map as Map<String, dynamic>);
  }

  Future<void> delete(int id) async {
    await _apiFetchMap("/users/$id", method: "DELETE");
  }

  Future<void> create(Map<String, dynamic> body) async {
    // Kirim roles dalam bentuk list of int
    if (body["roles"] is List) {
      body["roles"] = (body["roles"] as List)
          .map((e) => e is int ? e : int.tryParse(e.toString()))
          .whereType<int>()
          .toList();
    }
    await _apiFetchMap("/users", method: "POST", body: body);
  }

  Future<void> update(int id, Map<String, dynamic> body) async {
    // Kirim roles dalam bentuk list of int
    if (body["roles"] is List) {
      body["roles"] = (body["roles"] as List)
          .map((e) => e is int ? e : int.tryParse(e.toString()))
          .whereType<int>()
          .toList();
    }

    // Hapus null biar nggak dikirim
    body.removeWhere((key, value) => value == null);

    await _apiFetchMap("/users/$id", method: "PUT", body: body);
  }
}


// -------------------- Reports API --------------------
class ReportApi {
  Future<List<Report>> list() async {
    final data = await _apiFetchMap("/laboratory/reports");
    return fromJsonList(data, (json) => Report.fromJson(json));
  }

  Future<Report?> detail(int id) async {
    final data = await _apiFetchMap("/laboratory/reports/$id");
    final map = data['report'] ?? data;
    return Report.fromJson(map);
  }

  // ✅ Tambahan baru
  Future<void> create(Map<String, dynamic> body) async {
    await _apiFetchMap("/laboratory/reports", method: "POST", body: body);
  }
}


// -------------------- Report Status API --------------------
class ReportStatusApi {
  Map<int, String> _statusMap = {};

  // Fetch semua status dari backend
  Future<void> fetchStatusMap() async {
    final token = await _getToken();
    final res = await http.get(
      Uri.parse('$BASE_URL/report-statuses'), // <-- sesuaikan endpoint backend
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (res.statusCode != 200) throw Exception('Gagal ambil status');
    final list = jsonDecode(res.body) as List;
    _statusMap = {for (var e in list) e['id']: e['name']};
  }

  // Ambil nama status berdasarkan ID
  String getStatusName(int? id) => _statusMap[id] ?? '-';

  // Opsional: ambil seluruh map
  Map<int, String> get allStatus => _statusMap;
}


// -------------------- Test API --------------------
class TestApi {
  Future<List<TestDetail>> getByReport(int reportId) async {
    final data = await _apiFetchMap("/laboratory/reports/$reportId/test-details");
    if (data['data'] is List) return (data['data'] as List).map((e) => TestDetail.fromJson(e)).toList();
    return [];
  }

  Future<TestDetail?> create(Map<String, dynamic> payload) async {
    final data = await _apiFetchMap("/test-details", method: "POST", body: payload);
    return TestDetail.fromJson(data);
  }

  Future<TestDetail?> update(int id, Map<String, dynamic> payload) async {
    final data = await _apiFetchMap("/test-details/$id", method: "PUT", body: payload);
    return TestDetail.fromJson(data);
  }
}

// ------------------ DEPARTMENT API ------------------
class DepartmentApi {
  Future<List<dynamic>> list() async {
    final token = await _getToken(); // ✅ perbaiki nama fungsi
    final res = await http.get(
      Uri.parse('$BASE_URL/departments'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    if (res.statusCode != 200) throw Exception('Gagal ambil departemen');
    return jsonDecode(res.body);
  }
}

// ------------------ ROLE API ------------------
class RoleApi {
  Future<List<dynamic>> list() async {
    final token = await _getToken(); // ✅ perbaiki nama fungsi
    final res = await http.get(
      Uri.parse('$BASE_URL/roles'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    if (res.statusCode != 200) throw Exception('Gagal ambil role');
    return jsonDecode(res.body);
  }
}



// -------------------- API Singleton --------------------
class API {
  static final auth = AuthApi();
  static final users = UserApi();
  static final reports = ReportApi();
  static final test = TestApi();
  static final departments = DepartmentApi();
  static final roles = RoleApi();
  static final reportStatus = ReportStatusApi(); // ✅ sudah masuk
}
