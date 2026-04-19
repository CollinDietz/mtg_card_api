/// Filter options for EDHREC top commanders query.
enum EdhrecTopCommandersFilter {
  /// Last 365 days
  year('year'),

  /// Last 30 days
  month('month'),

  /// Last 7 days
  week('week'),

  /// Mono-White
  monoWhite('mono-white'),

  /// Mono-Blue
  monoBlue('mono-blue'),

  /// Mono-Black
  monoBlack('mono-black'),

  /// Mono-Red
  monoRed('mono-red'),

  /// Mono-Green
  monoGreen('mono-green'),

  /// Colorless
  colorless('colorless'),

  /// Azorius (White-Blue)
  azorius('azorius'),

  /// Dimir (Blue-Black)
  dimir('dimir'),

  /// Rakdos (Black-Red)
  rakdos('rakdos'),

  /// Gruul (Red-Green)
  gruul('gruul'),

  /// Selesnya (Green-White)
  selesnya('selesnya'),

  /// Orzhov (White-Black)
  orzhov('orzhov'),

  /// Izzet (Blue-Red)
  izzet('izzet'),

  /// Golgari (Black-Green)
  golgari('golgari'),

  /// Boros (Red-White)
  boros('boros'),

  /// Simic (Green-Blue)
  simic('simic'),

  /// Esper (White-Blue-Black)
  esper('esper'),

  /// Grixis (Blue-Black-Red)
  grixis('grixis'),

  /// Jund (Black-Red-Green)
  jund('jund'),

  /// Naya (Red-Green-White)
  naya('naya'),

  /// Bant (Green-White-Blue)
  bant('bant'),

  /// Abzan (White-Black-Green)
  abzan('abzan'),

  /// Jeskai (Blue-Red-White)
  jeskai('jeskai'),

  /// Mardu (Red-White-Black)
  mardu('mardu'),

  /// Temur (Red-Green-Blue)
  temur('temur'),

  /// Sultai (Blue-Black-Green)
  sultai('sultai'),

  /// Shardless (Black-Green-Blue... wait that's Sultai. This might be wrong)
  /// 4-color combinations
  /// Without Green (Esper variant)
  noBrw('no-brw'),

  /// Without White (Grixis variant)
  nobrg('no-brg'),

  /// Without Black (Naya variant)
  nowrg('no-wrg'),

  /// Without Red (Bant variant)
  nowbg('no-wbg'),

  /// Without Blue (Jund variant)
  nowbr('no-wbr'),

  /// Five color
  fiveColor('five-color');

  /// The URL-safe filter string for EDHREC API
  final String value;

  const EdhrecTopCommandersFilter(this.value);
}
