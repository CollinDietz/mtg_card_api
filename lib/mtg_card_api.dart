/// A Dart library that extends scryfall_api with centralized rate limiting
/// and additional data sources like EDHREC.
library;

export 'package:scryfall_api/scryfall_api.dart';

export 'src/edhrec/edhrec_api_client.dart'
    show EdhrecApiClient, EdhrecException;
export 'src/edhrec/models/edhrec_card_data.dart';
export 'src/edhrec/models/edhrec_commander_data.dart';
export 'src/edhrec/models/edhrec_top_commanders_filter.dart';
export 'src/edhrec/models/edhrec_top_commanders_list.dart';
export 'src/models/mtg_card_result.dart';
export 'src/mtg_card_api_base.dart';
export 'src/rate_limiter.dart';
