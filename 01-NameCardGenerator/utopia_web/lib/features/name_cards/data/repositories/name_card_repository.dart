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

  Future<NameCard> recover(String programId) async {
    final response = await _apiClient.post(
      '/name-cards/${Uri.encodeComponent(programId)}/recover',
    );
    return NameCard.fromJson(response);
  }
}
