import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/errors/exceptions.dart';
import '../../core/network/dio_client.dart';
import '../models/user_model.dart';
import '../../core/constants/app_constants.dart';

class RemoteAuthDataSource {
  final DioClient dioClient;
  final SharedPreferences sharedPreferences;

  RemoteAuthDataSource(this.dioClient, this.sharedPreferences);

  Future<UserModel> login(String email, String password) async {
    try {
      final response = await dioClient.post(
        '/auth/authenticate',
        data: {'email': email, 'password': password},
      );

      final token = response.data['token'];
      final userId = response.data['userId']?.toString() ?? '1';
      final userEmail = response.data['email'] as String? ?? email;
      final firstName = response.data['firstName'] as String? ?? '';
      final lastName = response.data['lastName'] as String? ?? '';
      final phone = response.data['phone'] as String?;
      final address = response.data['address'] as String?;
      final role = response.data['role'] as String? ?? 'USER';
      final name = '$firstName $lastName'.trim();

      await sharedPreferences.setString(AppConstants.userTokenKey, token);
      await sharedPreferences.setString(AppConstants.userIdKey, userId);

      return UserModel(
        id: userId,
        email: userEmail,
        name: name.isNotEmpty ? name : 'User',
        phone: phone,
        address: address,
        token: token,
        role: role,
        createdAt: DateTime.now(),
      );
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Login failed');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  Future<UserModel> register(String name, String email, String password) async {
    try {
      // Split name into first and last name for backend
      final names = name.split(' ');
      final firstName = names.first;
      final lastName = names.length > 1 ? names.sublist(1).join(' ') : '';

      final response = await dioClient.post(
        '/auth/register',
        data: {
          'firstname': firstName,
          'lastname': lastName,
          'email': email,
          'password': password,
        },
      );

      final token = response.data['token'];
      final userId = response.data['userId']?.toString() ?? '1';

      await sharedPreferences.setString(AppConstants.userTokenKey, token);
      await sharedPreferences.setString(AppConstants.userIdKey, userId);

      return UserModel(
        id: userId,
        email: email,
        name: name,
        token: token,
        createdAt: DateTime.now(),
      );
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Registration failed');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  Future<void> logout() async {
    await sharedPreferences.remove(AppConstants.userTokenKey);
    await sharedPreferences.remove(AppConstants.userIdKey);
  }

  Future<UserModel?> getCurrentUser() async {
    final token = sharedPreferences.getString(AppConstants.userTokenKey);
    if (token == null || token.isEmpty) {
      return null;
    }

    try {
      final response = await dioClient.get('/user/profile');
      final data = response.data;

      final firstName = data['firstName'] as String? ?? '';
      final lastName = data['lastName'] as String? ?? '';
      final phone = data['phone'] as String?;
      final address = data['address'] as String?;
      final role = data['role'] as String? ?? 'USER';
      final name = '$firstName $lastName'.trim();

      return UserModel(
        id: data['id']?.toString() ?? '1',
        email: data['email'] as String? ?? '',
        name: name.isNotEmpty ? name : 'User',
        phone: phone,
        address: address,
        token: token,
        role: role,
        createdAt: DateTime.now(),
      );
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      if (statusCode == 401 || statusCode == 403) {
        await logout();
        throw ServerException('Unauthorized. Please login again.');
      }
      throw ServerException(e.message ?? 'Failed to fetch profile');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      await dioClient.post(
        '/auth/reset-password',
        data: {'email': email},
      );
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Failed to request password reset');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  Future<UserModel> updateProfile({String? name, String? photoUrl}) async {
    try {
      String? firstName;
      String? lastName;

      if (name != null) {
        final names = name.split(' ');
        firstName = names.first;
        lastName = names.length > 1 ? names.sublist(1).join(' ') : '';
      }

      final response = await dioClient.put(
        '/user/profile',
        data: {'firstName': firstName, 'lastName': lastName},
      );

      final data = response.data;
      final responseFirstName = data['firstName'] as String? ?? '';
      final responseLastName = data['lastName'] as String? ?? '';
      final phone = data['phone'] as String?;
      final address = data['address'] as String?;
      final fullName = '$responseFirstName $responseLastName'.trim();
      final token =
          sharedPreferences.getString(AppConstants.userTokenKey) ?? '';

      return UserModel(
        id: data['id']?.toString() ?? '1',
        email: data['email'] as String? ?? '',
        name: fullName.isNotEmpty ? fullName : 'User',
        phone: phone,
        address: address,
        photoUrl: photoUrl,
        token: token,
        createdAt: DateTime.now(),
      );
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Failed to update profile');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }
}
