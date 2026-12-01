typedef StockDefinition = ({String company, int openPaise, int referencePaise});

enum StockSymbol {
  reliance('RELIANCE', 'Reliance Industries', 295470, 293230),
  tcs('TCS', 'Tata Consultancy Services', 392860, 394640),
  infy('INFY', 'Infosys', 158620, 157410),
  hdfcBank('HDFCBANK', 'HDFC Bank', 163490, 164120),
  iciciBank('ICICIBANK', 'ICICI Bank', 125240, 124370),
  sbin('SBIN', 'State Bank of India', 84030, 83545),
  itc('ITC', 'ITC', 45675, 45865),
  lt('LT', 'Larsen & Toubro', 361280, 358610),
  bhartiAirtel('BHARTIARTL', 'Bharti Airtel', 116520, 115580),
  axisBank('AXISBANK', 'Axis Bank', 109860, 110250);

  const StockSymbol(
    this.ticker,
    String company,
    int openPaise,
    int referencePaise,
  ) : definition = (
        company: company,
        openPaise: openPaise,
        referencePaise: referencePaise,
      );

  final String ticker;
  final StockDefinition definition;

  String get company => definition.company;
  int get openPaise => definition.openPaise;
  int get referencePaise => definition.referencePaise;

  static StockSymbol? parse(String? ticker) =>
      values.where((symbol) => symbol.ticker == ticker).firstOrNull;

  static StockSymbol stored(String ticker) =>
      parse(ticker) ?? (throw FormatException('Unknown stored symbol', ticker));
}
