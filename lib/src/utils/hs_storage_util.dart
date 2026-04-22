import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// 本地存储工具类（单例模式）
class HsStorageUtil {
  /// 私有构造函数，防止外部实例化
  HsStorageUtil._();

  /// 单例实例
  static final HsStorageUtil _instance = HsStorageUtil._();

  /// 工厂构造函数，返回单例实例
  factory HsStorageUtil() => _instance;

  SharedPreferences? _prefs;

  /// 初始化SharedPreferences
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// 确保SharedPreferences已初始化
  Future<SharedPreferences> _ensureInitialized() async {
    if (_prefs == null) {
      await init();
    }
    return _prefs!;
  }

  // ==================== 基础数据类型存储 ====================

  /// 存储字符串
  Future<bool> setString(String key, String value) async {
    final prefs = await _ensureInitialized();
    return await prefs.setString(key, value);
  }

  /// 获取字符串
  Future<String?> getString(String key, {String? defaultValue}) async {
    final prefs = await _ensureInitialized();
    return prefs.getString(key) ?? defaultValue;
  }

  /// 存储布尔值
  Future<bool> setBool(String key, bool value) async {
    final prefs = await _ensureInitialized();
    return await prefs.setBool(key, value);
  }

  /// 获取布尔值
  Future<bool?> getBool(String key, {bool? defaultValue}) async {
    final prefs = await _ensureInitialized();
    return prefs.getBool(key) ?? defaultValue;
  }

  /// 存储整数
  Future<bool> setInt(String key, int value) async {
    final prefs = await _ensureInitialized();
    return await prefs.setInt(key, value);
  }

  /// 获取整数
  Future<int?> getInt(String key, {int? defaultValue}) async {
    final prefs = await _ensureInitialized();
    return prefs.getInt(key) ?? defaultValue;
  }

  /// 存储双精度浮点数
  Future<bool> setDouble(String key, double value) async {
    final prefs = await _ensureInitialized();
    return await prefs.setDouble(key, value);
  }

  /// 获取双精度浮点数
  Future<double?> getDouble(String key, {double? defaultValue}) async {
    final prefs = await _ensureInitialized();
    return prefs.getDouble(key) ?? defaultValue;
  }

  // ==================== 列表存储 ====================

  /// 存储字符串列表
  Future<bool> setStringList(String key, List<String> value) async {
    final prefs = await _ensureInitialized();
    return await prefs.setStringList(key, value);
  }

  /// 获取字符串列表
  Future<List<String>?> getStringList(String key, {List<String>? defaultValue}) async {
    final prefs = await _ensureInitialized();
    return prefs.getStringList(key) ?? defaultValue;
  }

  /// 存储整数列表（通过JSON序列化）
  Future<bool> setIntList(String key, List<int> value) async {
    return await setString(key, jsonEncode(value));
  }

  /// 获取整数列表（通过JSON反序列化）
  Future<List<int>?> getIntList(String key, {List<int>? defaultValue}) async {
    final jsonString = await getString(key);
    if (jsonString == null) return defaultValue;

    try {
      final decoded = jsonDecode(jsonString);
      if (decoded is List) {
        return decoded.cast<int>().toList();
      }
      return defaultValue;
    } catch (e) {
      return defaultValue;
    }
  }

  /// 存储双精度浮点数列表（通过JSON序列化）
  Future<bool> setDoubleList(String key, List<double> value) async {
    return await setString(key, jsonEncode(value));
  }

  /// 获取双精度浮点数列表（通过JSON反序列化）
  Future<List<double>?> getDoubleList(String key, {List<double>? defaultValue}) async {
    final jsonString = await getString(key);
    if (jsonString == null) return defaultValue;

    try {
      final decoded = jsonDecode(jsonString);
      if (decoded is List) {
        return decoded.cast<double>().toList();
      }
      return defaultValue;
    } catch (e) {
      return defaultValue;
    }
  }

  // ==================== JSON数据存储 ====================

  /// 存储Map对象（JSON）
  Future<bool> setMap(String key, Map<String, dynamic> value) async {
    return await setString(key, jsonEncode(value));
  }

  /// 获取Map对象（JSON）
  Future<Map<String, dynamic>?> getMap(String key, {Map<String, dynamic>? defaultValue}) async {
    final jsonString = await getString(key);
    if (jsonString == null) return defaultValue;

    try {
      final decoded = jsonDecode(jsonString);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      return defaultValue;
    } catch (e) {
      return defaultValue;
    }
  }

  /// 存储对象（通过JSON序列化）
  Future<bool> setObject<T>(String key, T object, T Function(Map<String, dynamic>) fromJson) async {
    try {
      // 这里假设对象有toJson方法，实际使用时可能需要自定义序列化逻辑
      final jsonString = jsonEncode(object);
      return await setString(key, jsonString);
    } catch (e) {
      rethrow;
    }
  }

  /// 获取对象（通过JSON反序列化）
  Future<T?> getObject<T>(String key, T Function(Map<String, dynamic>) fromJson, {T? defaultValue}) async {
    final jsonString = await getString(key);
    if (jsonString == null) return defaultValue;

    try {
      final map = jsonDecode(jsonString) as Map<String, dynamic>;
      return fromJson(map);
    } catch (e) {
      return defaultValue;
    }
  }

  // ==================== 通用方法 ====================

  /// 检查键是否存在
  Future<bool> containsKey(String key) async {
    final prefs = await _ensureInitialized();
    return prefs.containsKey(key);
  }

  /// 获取所有键
  Future<Set<String>> getKeys() async {
    final prefs = await _ensureInitialized();
    return prefs.getKeys();
  }

  /// 删除指定键
  Future<bool> remove(String key) async {
    final prefs = await _ensureInitialized();
    return await prefs.remove(key);
  }

  /// 清空所有数据
  Future<bool> clear() async {
    final prefs = await _ensureInitialized();
    return await prefs.clear();
  }

  /// 重新加载数据（从磁盘重新加载）
  Future<void> reload() async {
    final prefs = await _ensureInitialized();
    await prefs.reload();
  }
}



// // 使用单例
// final storageUtil = HsStorageUtil();
// await storageUtil.init();
// await storageUtil.setString('key', 'value');
//
// // 或者直接使用
// final value = await HsStorageUtil().getString('key');
//
