import 'package:json_annotation/json_annotation.dart';

enum PromotionServiceType {
  @JsonValue('post')
  post,

  @JsonValue('event')
  event,

  @JsonValue('contest')
  contest,

  @JsonValue('product')
  product,

  @JsonValue('moment')
  moment,
  @JsonValue('quotation')
  quotation,

  @JsonValue('page')
  page,

  @JsonValue('groups')
  group,

  @JsonValue('donation')
  donation,

  @JsonValue('poll_and_voting')
  pollAndVote,
}
