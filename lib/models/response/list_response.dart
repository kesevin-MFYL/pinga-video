import 'package:pinga_video/models/response/base_entity.dart';
import 'package:pinga_video/models/response/base_response.dart';

class ListResponse<T extends BaseEntity> extends ApiResponse {
  @override
  int? code;
  @override
  String? msg;
  ListData<T>? data;

  ListResponse({this.code, this.msg});

  ListResponse.fromJson(dynamic json, T Function(dynamic) construction) {
    if (json is Map) {
      code = json['code'];
      msg = json['msg'];
      final dataMap = json['data'];
      if (isSuccess() && dataMap is Map<String, dynamic>) {
        data = ListData.fromJson(dataMap, construction);
      }
    }
  }
}

class ListData<T extends BaseEntity> extends BaseEntity {
  int? total;
  List<T> data = const [];

  ListData({
    this.total,
    this.data = const [],
  });

  ListData.fromJson(Map<String, dynamic> json, T Function(dynamic) construction) {
    total = json['total'];
    final elements = json['data'];
    if (elements is List) {
      data = elements.map((element) => construction(element)).toList();
    }
  }

  @override
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> params = <String, dynamic>{};
    params['total'] = total;
    params['data'] = data.map((element) => element.toJson()).toList();
    return params;
  }
}
