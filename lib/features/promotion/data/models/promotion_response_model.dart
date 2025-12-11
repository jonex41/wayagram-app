import 'package:json_annotation/json_annotation.dart';

part 'promotion_response_model.g.dart';

@JsonSerializable()
class PromotionResponseBase {
    PromotionResponseBase({
        required this.message,
        required this.status,
        required this.statusCode,
        required this.data,
        required this.responseCode,
    });

    final String? message;
    final bool? status;
    final int? statusCode;
    final Data? data;
    final int? responseCode;

    PromotionResponseBase copyWith({
        String? message,
        bool? status,
        int? statusCode,
        Data? data,
        int? responseCode,
    }) {
        return PromotionResponseBase(
            message: message ?? this.message,
            status: status ?? this.status,
            statusCode: statusCode ?? this.statusCode,
            data: data ?? this.data,
            responseCode: responseCode ?? this.responseCode,
        );
    }

    factory PromotionResponseBase.fromJson(Map<String, dynamic> json) => _$PromotionResponseBaseFromJson(json);

    Map<String, dynamic> toJson() => _$PromotionResponseBaseToJson(this);

}

@JsonSerializable()
class Data {
    Data({
        required this.docs,
        required this.totalDocs,
        required this.limit,
        required this.page,
        required this.totalPages,
        required this.hasNextPage,
        required this.nextPage,
        required this.hasPrevPage,
        required this.prevPage,
        required this.pagingCounter,
        required this.metadata,
    });

    final List<PromotionResponse>? docs;
    final int? totalDocs;
    final int? limit;
    final int? page;
    final int? totalPages;
    final bool? hasNextPage;
    final dynamic nextPage;
    final bool? hasPrevPage;
    final dynamic prevPage;
    final int? pagingCounter;
    final DataMetadata? metadata;

    Data copyWith({
        List<PromotionResponse>? docs,
        int? totalDocs,
        int? limit,
        int? page,
        int? totalPages,
        bool? hasNextPage,
        dynamic? nextPage,
        bool? hasPrevPage,
        dynamic? prevPage,
        int? pagingCounter,
        DataMetadata? metadata,
    }) {
        return Data(
            docs: docs ?? this.docs,
            totalDocs: totalDocs ?? this.totalDocs,
            limit: limit ?? this.limit,
            page: page ?? this.page,
            totalPages: totalPages ?? this.totalPages,
            hasNextPage: hasNextPage ?? this.hasNextPage,
            nextPage: nextPage ?? this.nextPage,
            hasPrevPage: hasPrevPage ?? this.hasPrevPage,
            prevPage: prevPage ?? this.prevPage,
            pagingCounter: pagingCounter ?? this.pagingCounter,
            metadata: metadata ?? this.metadata,
        );
    }

    factory Data.fromJson(Map<String, dynamic> json) => _$DataFromJson(json);

    Map<String, dynamic> toJson() => _$DataToJson(this);

}

@JsonSerializable()
class PromotionResponse {
    PromotionResponse({
        required this.id,
        required this.userId,
        required this.planId,
        required this.contentId,
        required this.contentType,
        required this.name,
        required this.budget,
        required this.dailyBudget,
        required this.contentData,
        required this.startDate,
        required this.endDate,
        required this.status,
        required this.metadata,
        required this.createdAt,
        required this.updatedAt,
    });

    final String? id;
    final String? name;
    final String? userId;
    final String? planId;
    final String? contentId;
    final String? contentType;
    final String? budget;
    final dynamic dailyBudget;
    final DateTime? startDate;
    final DateTime? endDate;
    final String? status;
    final Map<String , dynamic>? metadata;
    final Map<String , dynamic>? contentData;
    final DateTime? createdAt;
    final DateTime? updatedAt;

    PromotionResponse copyWith({
        String? id,
        String? userId,
        String? planId,
        String? name,
        String? contentId,
        String? contentType,
        String? budget,
        dynamic dailyBudget,
        DateTime? startDate,
        DateTime? endDate,
        String? status,
        Map<String , dynamic>? metadata,
        Map<String , dynamic>? contentData,
        DateTime? createdAt,
        DateTime? updatedAt,
    }) {
        return PromotionResponse(
            id: id ?? this.id,
            userId: userId ?? this.userId,
            planId: planId ?? this.planId,
            contentId: contentId ?? this.contentId,
            name: name ?? this.name,
            contentType: contentType ?? this.contentType,
            budget: budget ?? this.budget,
            dailyBudget: dailyBudget ?? this.dailyBudget,
            contentData: contentData ?? this.contentData,
            startDate: startDate ?? this.startDate,
            endDate: endDate ?? this.endDate,
            status: status ?? this.status,
            metadata: metadata ?? this.metadata,
            createdAt: createdAt ?? this.createdAt,
            updatedAt: updatedAt ?? this.updatedAt,
        );
    }

    factory PromotionResponse.fromJson(Map<String, dynamic> json) => _$PromotionResponseFromJson(json);

    Map<String, dynamic> toJson() => _$PromotionResponseToJson(this);

}

@JsonSerializable()
class DocMetadata {
    DocMetadata({
        required this.transactionId,
    });

    final String? transactionId;

    DocMetadata copyWith({
        String? transactionId,
    }) {
        return DocMetadata(
            transactionId: transactionId ?? this.transactionId,
        );
    }

    factory DocMetadata.fromJson(Map<String, dynamic> json) => _$DocMetadataFromJson(json);

    Map<String, dynamic> toJson() => _$DocMetadataToJson(this);

}

@JsonSerializable()
class DataMetadata {
    DataMetadata({
        required this.offset,
        required this.searchApplied,
        required this.searchFields,
        required this.appliedFilters,
    });

    final int? offset;
    final bool? searchApplied;
    final List<dynamic>? searchFields;
    final AppliedFilters? appliedFilters;

    DataMetadata copyWith({
        int? offset,
        bool? searchApplied,
        List<dynamic>? searchFields,
        AppliedFilters? appliedFilters,
    }) {
        return DataMetadata(
            offset: offset ?? this.offset,
            searchApplied: searchApplied ?? this.searchApplied,
            searchFields: searchFields ?? this.searchFields,
            appliedFilters: appliedFilters ?? this.appliedFilters,
        );
    }

    factory DataMetadata.fromJson(Map<String, dynamic> json) => _$DataMetadataFromJson(json);

    Map<String, dynamic> toJson() => _$DataMetadataToJson(this);

}

@JsonSerializable()
class AppliedFilters {
    AppliedFilters({
        required this.userId,
    });

    final String? userId;

    AppliedFilters copyWith({
        String? userId,
    }) {
        return AppliedFilters(
            userId: userId ?? this.userId,
        );
    }

    factory AppliedFilters.fromJson(Map<String, dynamic> json) => _$AppliedFiltersFromJson(json);

    Map<String, dynamic> toJson() => _$AppliedFiltersToJson(this);

}
