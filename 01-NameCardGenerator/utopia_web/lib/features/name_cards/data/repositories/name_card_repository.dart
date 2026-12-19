// Maps name-card operations to API endpoints and converts returned JSON into models; widgets use this instead of calling HTTP.
import 'dart:typed_data';

import '../../../../core/network/api_client.dart';
import '../models/create_name_card_request.dart';
import '../models/name_card.dart';

class NameCardRepository {
  const NameCardRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<List<NameCard>> list() async {
    final response = await _apiClient.getList('/name-cards');
    return response
        .whereType<Map<String, dynamic>>()
        .map(NameCard.fromJson)
        .toList(growable: false);
  }

  Future<List<NameCard>> search(String query) async {
    final response = await _apiClient.getList(
      '/name-cards',
      queryParameters: {'q': query.trim()},
    );
    return response
        .whereType<Map<String, dynamic>>()
        .map(NameCard.fromJson)
        .toList(growable: false);
  }

  Future<String> uploadPhoto(Uint8List bytes, String filename) async {
    final response = await _apiClient.uploadPhoto(
      bytes: bytes,
      filename: filename,
    );
    final path = response['photo_path']?.toString();
    if (path == null || path.isEmpty) {
      throw const FormatException('The server did not return a photo path.');
    }
    return path;
  }

  Future<List<NameCard>> listArchive() async {
    final response = await _apiClient.getList('/name-cards/archive');
    return response
        .whereType<Map<String, dynamic>>()
        .map(NameCard.fromJson)
        .toList(growable: false);
  }

  Future<NameCard> getByProgramId(String programId) async {
    final response = await _apiClient.get(
      '/name-cards/${Uri.encodeComponent(programId)}',
    );
    return NameCard.fromJson(response);
  }

  Future<NameCard> create(CreateNameCardRequest request) async {
    final response = await _apiClient.post(
      '/name-cards',
      body: request.toJson(),
    );
    return NameCard.fromJson(response);
  }

  Future<NameCard> update(
    String programId,
    CreateNameCardRequest request,
  ) async {
    final response = await _apiClient.put(
      '/name-cards/${Uri.encodeComponent(programId)}',
      body: request.toJson(),
    );
    return NameCard.fromJson(response);
  }

  Future<NameCard> renew(String programId) async {
    final response = await _apiClient.post(
      '/name-cards/${Uri.encodeComponent(programId)}/renew',
    );
    return NameCard.fromJson(response);
  }

  Future<NameCard> archive(String programId) async {
    final response = await _apiClient.post(
      '/name-cards/${Uri.encodeComponent(programId)}/archive',
    );
    return NameCard.fromJson(response);
  }

  Future<NameCard> recover(String programId) async {
    final response = await _apiClient.post(
      '/name-cards/${Uri.encodeComponent(programId)}/recover',
    );
    return NameCard.fromJson(response);
  }

  String? photoUrl(NameCard card) {
    final path = card.photoPath.trim();
    final filename = path.isEmpty
        ? 'noFilter.webp'
        : path.replaceAll(r'\', '/').split('/').last;
    if (filename.isEmpty || filename == '.' || filename == '..') return null;

    return _apiClient.config
        .resolve('/storage/photos/${Uri.encodeComponent(filename)}')
        .toString();
  }
}
